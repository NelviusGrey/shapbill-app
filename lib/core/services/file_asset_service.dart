import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileAssetService {
  const FileAssetService();

  Future<String> persistFile(String sourcePath, {required String folderName}) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return sourcePath;
    }

    final directory = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(directory.path, folderName));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = p.extension(sourcePath);
    final fileName = '${p.basenameWithoutExtension(sourcePath)}_$timestamp$extension';
    final targetPath = p.join(targetDir.path, fileName);
    await sourceFile.copy(targetPath);
    return targetPath;
  }

  Future<String> persistBytes(
    Uint8List bytes, {
    required String folderName,
    required String baseName,
    String extension = '.png',
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(directory.path, folderName));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedBaseName = baseName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final fileName = '${sanitizedBaseName}_$timestamp$extension';
    final targetPath = p.join(targetDir.path, fileName);
    await File(targetPath).writeAsBytes(bytes, flush: true);
    return targetPath;
  }
}
