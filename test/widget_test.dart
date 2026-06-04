import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'package:shapbill/core/constants/app_enums.dart';
import 'package:shapbill/core/services/background_removal_service.dart';
import 'package:shapbill/core/services/file_asset_service.dart';
import 'package:shapbill/core/utils/formatters.dart';
import 'package:shapbill/data/models/bill_document.dart';
import 'package:shapbill/data/models/bill_line_item.dart';
import 'package:shapbill/data/models/placed_element.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('formatCurrency uses naira symbol for NGN', () {
    expect(formatCurrency(3000, currencyCode: 'NGN'), contains('\u20A6'));
  });

  test('BillDocument grandTotal includes tax and shipping minus discount', () {
    final document = BillDocument(
      id: '1',
      type: DocumentType.invoice,
      documentNumber: 'INV-0001',
      issueDate: DateTime(2026, 5, 2),
      createdAt: DateTime(2026, 5, 2),
      updatedAt: DateTime(2026, 5, 2),
      items: const [
        BillLineItem(id: 'item-1', quantity: 2, unitPrice: 5000),
      ],
      additionalDiscount: 1000,
      additionalTax: 750,
      shippingFee: 250,
    );

    expect(document.subtotal, 10000);
    expect(document.grandTotal, 10000);
  });

  test('BillDocument preserves placed stamps through JSON', () {
    final document = BillDocument(
      id: '1',
      type: DocumentType.receipt,
      documentNumber: 'RCP-0001',
      issueDate: DateTime(2026, 5, 2),
      createdAt: DateTime(2026, 5, 2),
      updatedAt: DateTime(2026, 5, 2),
      elements: const [
        PlacedElement(id: 'stamp-1', label: 'PAID', x: 0.58, y: 0.58),
      ],
    );

    final restored = BillDocument.fromJson(document.toJson());

    expect(restored.elements, hasLength(1));
    expect(restored.elements.first.label, 'PAID');
    expect(restored.elements.first.x, 0.58);
  });

  test('Upload + Clean removes light background and preserves dark mark',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('shapbill_clean_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getApplicationDocumentsDirectory') {
        return tempDir.path;
      }
      return null;
    });

    try {
      final source = img.Image(width: 36, height: 36, numChannels: 4);
      img.fill(source, color: img.ColorRgba8(255, 255, 255, 255));
      for (var y = 14; y < 22; y++) {
        for (var x = 8; x < 28; x++) {
          source.setPixelRgba(x, y, 12, 12, 12, 255);
        }
      }

      final sourcePath = p.join(tempDir.path, 'signature.png');
      await File(sourcePath).writeAsBytes(img.encodePng(source));

      final cleanedPath =
          await const BackgroundRemovalService(FileAssetService())
              .processUpload(sourcePath, assetType: 'signature');
      final cleaned = img.decodePng(await File(cleanedPath).readAsBytes())!;

      var foundTransparentPixel = false;
      var foundOpaqueDarkPixel = false;
      for (var y = 0; y < cleaned.height; y++) {
        for (var x = 0; x < cleaned.width; x++) {
          final pixel = cleaned.getPixel(x, y);
          foundTransparentPixel |= pixel.a < 24;
          foundOpaqueDarkPixel |=
              pixel.a > 220 && pixel.r < 40 && pixel.g < 40 && pixel.b < 40;
        }
      }

      expect(foundTransparentPixel, isTrue);
      expect(foundOpaqueDarkPixel, isTrue);
    } finally {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await tempDir.delete(recursive: true);
    }
  });
}
