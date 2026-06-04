import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'file_asset_service.dart';

class BackgroundRemovalService {
  const BackgroundRemovalService(this._fileAssetService);

  final FileAssetService _fileAssetService;

  Future<String> processUpload(String sourcePath,
      {required String assetType}) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return sourcePath;
    }

    final bytes = await sourceFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return _fileAssetService.persistFile(
        sourcePath,
        folderName: '${assetType}_uploads',
      );
    }

    final oriented = img.bakeOrientation(decoded);
    final processed = _trimTransparentPadding(
      _removeBackground(oriented, aggressive: assetType == 'signature'),
    );
    final encoded = Uint8List.fromList(img.encodePng(processed));

    return _fileAssetService.persistBytes(
      encoded,
      folderName: '${assetType}_uploads',
      baseName: '${p.basenameWithoutExtension(sourcePath)}_clean',
    );
  }

  img.Image _removeBackground(img.Image image, {required bool aggressive}) {
    final output = img.Image.from(image);
    final background = _estimateBackgroundColor(image);
    final backgroundMask = _edgeConnectedBackgroundMask(output, background,
        aggressive: aggressive);

    for (var y = 0; y < output.height; y++) {
      for (var x = 0; x < output.width; x++) {
        final index = y * output.width + x;
        final pixel = output.getPixel(x, y);

        if (backgroundMask[index] == 1) {
          pixel.a = 0;
          continue;
        }

        if (_touchesTransparentPixel(
                backgroundMask, output.width, output.height, x, y) &&
            _isSoftBackgroundCandidate(pixel, background,
                aggressive: aggressive)) {
          final fade =
              _edgeFadeAlpha(pixel, background, aggressive: aggressive);
          pixel.a = math.min(pixel.a.toInt(), fade);
          continue;
        }

        if (aggressive && _isLightPaperPixel(pixel, background)) {
          final fade = _signaturePaperAlpha(pixel, background);
          pixel.a = math.min(pixel.a.toInt(), fade);
        }
      }
    }

    return output;
  }

  Uint8List _edgeConnectedBackgroundMask(
    img.Image image,
    _RgbSample background, {
    required bool aggressive,
  }) {
    final width = image.width;
    final height = image.height;
    final visited = Uint8List(width * height);
    final queue = <int>[];
    var head = 0;

    void enqueue(int x, int y) {
      if (x < 0 || y < 0 || x >= width || y >= height) {
        return;
      }
      final index = y * width + x;
      if (visited[index] == 1) {
        return;
      }
      final pixel = image.getPixel(x, y);
      if (!_isBackgroundCandidate(pixel, background, aggressive: aggressive)) {
        return;
      }
      visited[index] = 1;
      queue.add(index);
    }

    for (var x = 0; x < width; x++) {
      enqueue(x, 0);
      enqueue(x, height - 1);
    }
    for (var y = 0; y < height; y++) {
      enqueue(0, y);
      enqueue(width - 1, y);
    }

    while (head < queue.length) {
      final index = queue[head++];
      final x = index % width;
      final y = index ~/ width;
      enqueue(x + 1, y);
      enqueue(x - 1, y);
      enqueue(x, y + 1);
      enqueue(x, y - 1);
    }

    return visited;
  }

  _RgbSample _estimateBackgroundColor(img.Image image) {
    final samples = <_RgbSample>[];
    final width = image.width;
    final height = image.height;
    final step = math.max(1, math.min(width, height) ~/ 28);

    void sample(int x, int y) {
      final pixel = image.getPixel(
        x.clamp(0, width - 1).toInt(),
        y.clamp(0, height - 1).toInt(),
      );
      if (pixel.a > 12) {
        samples.add(_RgbSample(
            pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()));
      }
    }

    for (var x = 0; x < width; x += step) {
      sample(x, 0);
      sample(x, height - 1);
    }
    for (var y = 0; y < height; y += step) {
      sample(0, y);
      sample(width - 1, y);
    }

    if (samples.isEmpty) {
      return const _RgbSample(255, 255, 255);
    }

    double median(List<double> values) {
      values.sort();
      return values[values.length ~/ 2];
    }

    return _RgbSample(
      median(samples.map((sample) => sample.red).toList()),
      median(samples.map((sample) => sample.green).toList()),
      median(samples.map((sample) => sample.blue).toList()),
    );
  }

  bool _isBackgroundCandidate(
    img.Pixel pixel,
    _RgbSample background, {
    required bool aggressive,
  }) {
    if (pixel.a < 24) {
      return true;
    }

    final distance = _colorDistance(pixel, background);
    final threshold = aggressive ? 82.0 : 62.0;
    if (distance <= threshold) {
      return true;
    }

    return _isLightPaperPixel(pixel, background);
  }

  bool _isSoftBackgroundCandidate(
    img.Pixel pixel,
    _RgbSample background, {
    required bool aggressive,
  }) {
    final distance = _colorDistance(pixel, background);
    return distance <= (aggressive ? 128 : 92) ||
        _isLightPaperPixel(pixel, background);
  }

  bool _isLightPaperPixel(img.Pixel pixel, _RgbSample background) {
    if (background.luminance < 185) {
      return false;
    }
    return _luminance(pixel) > 178 && _saturation(pixel) < 58;
  }

  bool _touchesTransparentPixel(
      Uint8List mask, int width, int height, int x, int y) {
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) {
          continue;
        }
        final nx = x + dx;
        final ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= width || ny >= height) {
          continue;
        }
        if (mask[ny * width + nx] == 1) {
          return true;
        }
      }
    }
    return false;
  }

  int _edgeFadeAlpha(img.Pixel pixel, _RgbSample background,
      {required bool aggressive}) {
    final distance = _colorDistance(pixel, background);
    final start = aggressive ? 52.0 : 38.0;
    final end = aggressive ? 132.0 : 98.0;
    final normalized = ((distance - start) / (end - start)).clamp(0.0, 1.0);
    return (255 * normalized).round().clamp(0, 255);
  }

  int _signaturePaperAlpha(img.Pixel pixel, _RgbSample background) {
    final darkness = (255 - _luminance(pixel)).clamp(0.0, 255.0);
    final distance = _colorDistance(pixel, background);
    final strength = math.max(darkness / 96, distance / 110).clamp(0.0, 1.0);
    return (255 * strength).round().clamp(0, 255);
  }

  double _luminance(img.Pixel pixel) {
    return (pixel.r.toDouble() * 0.299) +
        (pixel.g.toDouble() * 0.587) +
        (pixel.b.toDouble() * 0.114);
  }

  double _saturation(img.Pixel pixel) {
    final maxChannel = math.max(pixel.r, math.max(pixel.g, pixel.b)).toDouble();
    final minChannel = math.min(pixel.r, math.min(pixel.g, pixel.b)).toDouble();
    return maxChannel - minChannel;
  }

  img.Image _trimTransparentPadding(img.Image image) {
    var minX = image.width;
    var minY = image.height;
    var maxX = -1;
    var maxY = -1;

    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (image.getPixel(x, y).a > 18) {
          minX = math.min(minX, x);
          minY = math.min(minY, y);
          maxX = math.max(maxX, x);
          maxY = math.max(maxY, y);
        }
      }
    }

    if (maxX < minX || maxY < minY) {
      return image;
    }

    final padding = math.max(6, math.min(image.width, image.height) ~/ 60);
    final x = math.max(0, minX - padding);
    final y = math.max(0, minY - padding);
    final right = math.min(image.width - 1, maxX + padding);
    final bottom = math.min(image.height - 1, maxY + padding);
    return img.copyCrop(
      image,
      x: x,
      y: y,
      width: right - x + 1,
      height: bottom - y + 1,
    );
  }

  double _colorDistance(img.Pixel pixel, _RgbSample background) {
    final red = pixel.r.toDouble() - background.red;
    final green = pixel.g.toDouble() - background.green;
    final blue = pixel.b.toDouble() - background.blue;
    return math.sqrt((red * red + green * green + blue * blue) / 3.0);
  }
}

class _RgbSample {
  const _RgbSample(this.red, this.green, this.blue);

  final double red;
  final double green;
  final double blue;

  double get luminance => (red * 0.299) + (green * 0.587) + (blue * 0.114);
}
