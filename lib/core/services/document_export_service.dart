import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bill_document.dart';
import '../../data/models/document_template.dart';
import '../../data/models/editor_preset.dart';
import '../../data/models/placed_element.dart';
import '../../data/models/user_profile.dart';

class DocumentExportService {
  const DocumentExportService();

  Future<Uint8List> generatePdf({
    required BillDocument document,
    required DocumentTemplate template,
    required EditorPreset preset,
    required UserProfile profile,
    required bool showWatermark,
  }) async {
    final pdf = pw.Document();
    final accent =
        PdfColor.fromInt(colorFromHex(template.accentHex).toARGB32());
    final secondary =
        PdfColor.fromInt(colorFromHex(template.secondaryHex).toARGB32());
    final logoBytes = await _loadFile(profile.businessLogoPath);
    final signatureBytes = await _loadFile(profile.signaturePath);
    final watermarkBytes = showWatermark
        ? await _loadWatermarkBytes(profile, preset, logoBytes)
        : null;

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          buildBackground: (context) {
            if (watermarkBytes == null) {
              return pw.SizedBox();
            }
            return _buildWatermarkLayer(watermarkBytes, preset);
          },
          buildForeground: document.elements.isEmpty
              ? null
              : (context) => _buildElementLayer(document.elements),
        ),
        build: (context) => [
          _buildHeader(document, profile, accent, secondary, logoBytes),
          pw.SizedBox(height: 20),
          _buildMeta(document, accent),
          pw.SizedBox(height: 18),
          _buildClientSection(document),
          pw.SizedBox(height: 18),
          _buildItemsTable(document, accent, secondary),
          pw.SizedBox(height: 18),
          _buildTotals(document, accent),
          if (preset.showBankDetails || preset.showNotes || preset.showTerms)
            pw.SizedBox(height: 18),
          if (preset.showBankDetails || preset.showNotes || preset.showTerms)
            _buildNotesAndPayment(document, preset, profile),
          if (preset.showSignature && signatureBytes != null)
            pw.SizedBox(height: 24),
          if (preset.showSignature && signatureBytes != null)
            pw.Align(
              alignment: switch (preset.signaturePlacement) {
                'Bottom Left' => pw.Alignment.centerLeft,
                'Centered' => pw.Alignment.center,
                _ => pw.Alignment.centerRight,
              },
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    height: 46,
                    width: 140,
                    child: pw.Image(pw.MemoryImage(signatureBytes)),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text('Authorized Signature',
                      style: const pw.TextStyle(fontSize: 9)),
                ],
              ),
            ),
          pw.SizedBox(height: 24),
          _buildFooter(profile, accent),
        ],
      ),
    );

    return pdf.save();
  }

  Future<String> savePdfToDevice({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(directory.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final file = File(p.join(exportDir.path, fileName));
    await file.writeAsBytes(pdfBytes);
    return file.path;
  }

  Future<void> sharePdf({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
  }

  Future<Uint8List?> _loadFile(String path) async {
    if (path.isEmpty) {
      return null;
    }
    final file = File(path);
    if (!await file.exists()) {
      return null;
    }
    return file.readAsBytes();
  }

  Future<Uint8List?> _loadAsset(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _loadWatermarkBytes(
    UserProfile profile,
    EditorPreset preset,
    Uint8List? logoBytes,
  ) async {
    if (preset.useUploadedLogoWatermark &&
        logoBytes != null &&
        profile.businessLogoPath.isNotEmpty) {
      return logoBytes;
    }
    return _loadAsset(AppAssets.watermark);
  }

  pw.Widget _buildHeader(
    BillDocument document,
    UserProfile profile,
    PdfColor accent,
    PdfColor secondary,
    Uint8List? logoBytes,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: secondary,
        borderRadius: pw.BorderRadius.circular(18),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              if (logoBytes != null)
                pw.Container(
                  width: 54,
                  height: 54,
                  margin: const pw.EdgeInsets.only(right: 12),
                  child: pw.Image(pw.MemoryImage(logoBytes)),
                ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    profile.businessName,
                    style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: accent),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(profile.address,
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(profile.phoneNumber,
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
          pw.Container(
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: pw.BoxDecoration(
              color: accent,
              borderRadius: pw.BorderRadius.circular(16),
            ),
            child: pw.Text(
              document.type.label.toUpperCase(),
              style: pw.TextStyle(
                  color: PdfColors.white, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildWatermarkLayer(Uint8List bytes, EditorPreset preset) {
    final opacity = preset.watermarkOpacity.clamp(0.06, 0.35);
    final watermarkImage = pw.MemoryImage(bytes);

    return pw.Opacity(
      opacity: opacity,
      child: switch (preset.watermarkLayout) {
        WatermarkLayout.single => pw.Align(
            alignment: switch (preset.watermarkPlacement) {
              WatermarkPlacement.center => pw.Alignment.center,
              WatermarkPlacement.bottomCenter => pw.Alignment.bottomCenter,
              WatermarkPlacement.bottomRight => pw.Alignment.bottomRight,
            },
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(26),
              child: pw.SizedBox(
                width: 140 * (preset.watermarkScale / 0.26),
                child: pw.Image(watermarkImage),
              ),
            ),
          ),
        WatermarkLayout.wallpaper => pw.Center(
            child: pw.SizedBox(
              width: 280,
              child: pw.Image(watermarkImage),
            ),
          ),
        WatermarkLayout.tiled || WatermarkLayout.repeated => pw.LayoutBuilder(
            builder: (context, constraints) {
              final isTiled = preset.watermarkLayout == WatermarkLayout.tiled;
              final availableWidth =
                  constraints != null && constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : 540.0;
              final availableHeight =
                  constraints != null && constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : 760.0;
              final tileWidth = isTiled ? 70.0 : 92.0;
              final tileGap = isTiled ? 1.34 : 1.52;
              final columns =
                  math.max(4, (availableWidth / (tileWidth * tileGap)).ceil());
              final rows =
                  math.max(6, (availableHeight / (tileWidth * tileGap)).ceil());

              pw.Widget mark() => pw.Transform.rotate(
                    angle: isTiled ? -0.16 : -0.1,
                    child: pw.SizedBox(
                      width: tileWidth,
                      child: pw.Image(watermarkImage),
                    ),
                  );

              return pw.Padding(
                padding: const pw.EdgeInsets.all(22),
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    rows,
                    (_) => pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: List.generate(columns, (_) => mark()),
                    ),
                  ),
                ),
              );
            },
          ),
      },
    );
  }

  pw.Widget _buildElementLayer(List<PlacedElement> elements) {
    return pw.FullPage(
      ignoreMargins: false,
      child: pw.LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth =
              constraints != null && constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 540.0;
          final availableHeight =
              constraints != null && constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : 760.0;

          return pw.Stack(
            fit: pw.StackFit.expand,
            children: [
              for (final element in elements)
                pw.Positioned(
                  left: _overlayPosition(element.x, availableWidth, 140),
                  top: _overlayPosition(element.y, availableHeight, 52),
                  child: _buildPdfStamp(element),
                ),
            ],
          );
        },
      ),
    );
  }

  pw.Widget _buildPdfStamp(PlacedElement element) {
    final style = _pdfStampStyle(element.label);
    final scale = element.scale.clamp(0.75, 1.35).toDouble();
    return pw.Transform.rotate(
      angle: -0.14,
      child: pw.Opacity(
        opacity: style.opacity,
        child: pw.Container(
          padding: pw.EdgeInsets.symmetric(
            horizontal: 14 * scale,
            vertical: 6 * scale,
          ),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: style.border, width: 2.2),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            element.label.toUpperCase(),
            style: pw.TextStyle(
              color: style.text,
              fontSize: 18 * scale,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  double _overlayPosition(double value, double max, double guard) {
    final raw = value >= 0 && value <= 1 ? value * max : value;
    return raw.clamp(8.0, math.max(8.0, max - guard)).toDouble();
  }

  ({PdfColor text, PdfColor border, double opacity}) _pdfStampStyle(
      String label) {
    final normalized = label.toUpperCase();
    if (normalized.contains('PAID') ||
        normalized.contains('RECEIVED') ||
        normalized.contains('APPROVED') ||
        normalized.contains('THANK')) {
      return (
        text: const PdfColor.fromInt(0xFF067647),
        border: const PdfColor.fromInt(0xFF079455),
        opacity: 0.86,
      );
    }
    if (normalized.contains('PENDING') || normalized.contains('DRAFT')) {
      return (
        text: const PdfColor.fromInt(0xFF9A5B00),
        border: const PdfColor.fromInt(0xFFD97706),
        opacity: 0.86,
      );
    }
    if (normalized.contains('OVERDUE') || normalized.contains('CANCEL')) {
      return (
        text: const PdfColor.fromInt(0xFFB42318),
        border: const PdfColor.fromInt(0xFFE11D48),
        opacity: 0.88,
      );
    }
    return (
      text: const PdfColor.fromInt(0xFF043B2E),
      border: const PdfColor.fromInt(0xFF0F9B6F),
      opacity: 0.84,
    );
  }

  pw.Widget _buildMeta(BillDocument document, PdfColor accent) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(document.documentNumber,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: accent)),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Issued: ${formatDate(document.issueDate)}'),
            if (document.type == DocumentType.invoice &&
                document.dueDate != null)
              pw.Text('Due: ${formatDate(document.dueDate!)}'),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildClientSection(BillDocument document) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Bill To',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Text(document.clientName),
          if (document.clientEmail.isNotEmpty) pw.Text(document.clientEmail),
          if (document.clientPhone.isNotEmpty) pw.Text(document.clientPhone),
          if (document.clientAddress.isNotEmpty)
            pw.Text(document.clientAddress),
        ],
      ),
    );
  }

  pw.Widget _buildItemsTable(
      BillDocument document, PdfColor accent, PdfColor secondary) {
    return pw.TableHelper.fromTextArray(
      headerDecoration: pw.BoxDecoration(
        color: accent,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
      ),
      headerStyle: pw.TextStyle(
          color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 10),
      rowDecoration: pw.BoxDecoration(
        color: secondary.shade(0.35),
      ),
      cellAlignment: pw.Alignment.centerLeft,
      headers: const ['Item', 'Qty', 'Unit', 'Disc', 'Tax', 'Total'],
      data: document.items
          .map(
            (item) => [
              item.name,
              item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1),
              formatCurrency(item.unitPrice,
                  currencyCode: document.currencyCode),
              formatCurrency(item.discount,
                  currencyCode: document.currencyCode),
              formatCurrency(item.tax, currencyCode: document.currencyCode),
              formatCurrency(item.total, currencyCode: document.currencyCode),
            ],
          )
          .toList(),
    );
  }

  pw.Widget _buildTotals(BillDocument document, PdfColor accent) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 220,
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(18),
          border: pw.Border.all(color: PdfColors.grey300),
        ),
        child: pw.Column(
          children: [
            _totalRow(
                'Subtotal',
                formatCurrency(document.subtotal,
                    currencyCode: document.currencyCode)),
            _totalRow(
                'Discount',
                formatCurrency(document.additionalDiscount,
                    currencyCode: document.currencyCode)),
            _totalRow(
                'Tax/VAT',
                formatCurrency(document.additionalTax,
                    currencyCode: document.currencyCode)),
            _totalRow(
                'Shipping',
                formatCurrency(document.shippingFee,
                    currencyCode: document.currencyCode)),
            pw.Divider(color: PdfColors.grey300),
            _totalRow(
              'Grand Total',
              formatCurrency(document.grandTotal,
                  currencyCode: document.currencyCode),
              isStrong: true,
              accent: accent,
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildNotesAndPayment(
    BillDocument document,
    EditorPreset preset,
    UserProfile profile,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (preset.showNotes && document.notes.isNotEmpty)
                pw.Text('Notes',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              if (preset.showNotes && document.notes.isNotEmpty)
                pw.SizedBox(height: 6),
              if (preset.showNotes && document.notes.isNotEmpty)
                pw.Text(document.notes),
              if (preset.showTerms && document.termsAndConditions.isNotEmpty)
                pw.SizedBox(height: 14),
              if (preset.showTerms && document.termsAndConditions.isNotEmpty)
                pw.Text('Terms & Conditions',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              if (preset.showTerms && document.termsAndConditions.isNotEmpty)
                pw.SizedBox(height: 6),
              if (preset.showTerms && document.termsAndConditions.isNotEmpty)
                pw.Text(document.termsAndConditions),
            ],
          ),
        ),
        pw.SizedBox(width: 18),
        if (preset.showBankDetails)
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(16),
                color: PdfColors.grey100,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Payment Details',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 8),
                  pw.Text(document.paymentMethod),
                  pw.SizedBox(height: 4),
                  pw.Text(document.bankDetails.isNotEmpty
                      ? document.bankDetails
                      : profile.bankDetails),
                  if (document.paymentLink.isNotEmpty) pw.SizedBox(height: 8),
                  if (document.paymentLink.isNotEmpty)
                    pw.UrlLink(
                      destination: document.paymentLink,
                      child: pw.Text(
                        'Pay online',
                        style: pw.TextStyle(
                          color: PdfColors.blue700,
                          decoration: pw.TextDecoration.underline,
                        ),
                      ),
                    ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                      'Status: ${document.paymentStatus.name.toUpperCase()}'),
                ],
              ),
            ),
          ),
      ],
    );
  }

  pw.Widget _buildFooter(UserProfile profile, PdfColor accent) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Generated with ShapBill',
              style: pw.TextStyle(color: accent)),
          pw.Text(profile.email),
        ],
      ),
    );
  }

  pw.Widget _totalRow(
    String label,
    String value, {
    bool isStrong = false,
    PdfColor? accent,
  }) {
    final style = pw.TextStyle(
      fontWeight: isStrong ? pw.FontWeight.bold : pw.FontWeight.normal,
      color: accent,
      fontSize: isStrong ? 13 : 10,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }
}
