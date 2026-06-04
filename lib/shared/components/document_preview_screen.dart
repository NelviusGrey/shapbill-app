import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/email_service.dart';
import '../../data/models/bill_document.dart';
import '../../shared/widgets/document_preview_card.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/primary_button.dart';
import '../../features/app/app_providers.dart';

class DocumentPreviewScreen extends ConsumerStatefulWidget {
  const DocumentPreviewScreen({
    super.key,
    required this.document,
  });

  final BillDocument document;

  @override
  ConsumerState<DocumentPreviewScreen> createState() =>
      _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends ConsumerState<DocumentPreviewScreen> {
  final _screenshotController = ScreenshotController();
  bool _hideWatermark = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final templates = ref.watch(availableTemplatesProvider);
    final template = templates.firstWhere(
      (item) => item.id == widget.document.templateId,
      orElse: () => templates.first,
    );

    final showWatermark =
        !_hideWatermark && settings.activePreset.showWatermark;

    return GradientScaffold(
      appBar: AppBar(
        title: Text('${widget.document.type.label} Preview'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _hideWatermark = !_hideWatermark);
            },
            icon: Icon(showWatermark
                ? Icons.layers_clear_rounded
                : Icons.layers_rounded),
            tooltip: 'Toggle watermark',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Screenshot(
              controller: _screenshotController,
              child: DocumentPreviewCard(
                document: widget.document,
                template: template,
                preset: settings.activePreset,
                profile: profile,
                showWatermark: showWatermark,
              ),
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Share or save',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    'Export your document as PDF or image, resend it by email, or save a copy to your device.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: _busy ? 'Preparing PDF...' : 'Share as PDF',
                    icon: Icons.ios_share_rounded,
                    onPressed: _busy
                        ? null
                        : () => _sharePdf(showWatermark: showWatermark),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save PDF',
                          icon: Icons.picture_as_pdf_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy
                              ? null
                              : () => _savePdf(showWatermark: showWatermark),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save Image',
                          icon: Icons.image_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy ? null : _saveImage,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: _busy ? 'Preparing image...' : 'Share Image',
                          style: PrimaryButtonStyle.ghost,
                          onPressed: _busy ? null : _shareImage,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Email customer',
                          icon: Icons.mark_email_read_rounded,
                          style: PrimaryButtonStyle.ghost,
                          onPressed: _busy
                              ? null
                              : () =>
                                  _emailDocument(showWatermark: showWatermark),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sharePdf({required bool showWatermark}) async {
    setState(() => _busy = true);
    try {
      final profile = ref.read(profileControllerProvider);
      final settings = ref.read(settingsControllerProvider);
      final template = ref.read(availableTemplatesProvider).firstWhere(
            (item) => item.id == widget.document.templateId,
            orElse: () => ref.read(availableTemplatesProvider).first,
          );
      final exportService = ref.read(documentExportServiceProvider);
      final bytes = await exportService.generatePdf(
        document: widget.document,
        template: template,
        preset: settings.activePreset,
        profile: profile,
        showWatermark: showWatermark,
      );
      await exportService.sharePdf(
        pdfBytes: bytes,
        fileName: '${widget.document.documentNumber}.pdf',
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _savePdf({required bool showWatermark}) async {
    setState(() => _busy = true);
    try {
      final profile = ref.read(profileControllerProvider);
      final settings = ref.read(settingsControllerProvider);
      final template = ref.read(availableTemplatesProvider).firstWhere(
            (item) => item.id == widget.document.templateId,
            orElse: () => ref.read(availableTemplatesProvider).first,
          );
      final exportService = ref.read(documentExportServiceProvider);
      final bytes = await exportService.generatePdf(
        document: widget.document,
        template: template,
        preset: settings.activePreset,
        profile: profile,
        showWatermark: showWatermark,
      );
      final filePath = await exportService.savePdfToDevice(
        pdfBytes: bytes,
        fileName: '${widget.document.documentNumber}.pdf',
      );
      _showSnackBar('PDF saved to $filePath');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _shareImage() async {
    setState(() => _busy = true);
    try {
      final pngPath = await _capturePreviewToFile();
      await Share.shareXFiles([XFile(pngPath)],
          text: widget.document.documentNumber);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveImage() async {
    setState(() => _busy = true);
    try {
      final pngPath = await _capturePreviewToFile();
      _showSnackBar('Image saved to $pngPath');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _emailDocument({required bool showWatermark}) async {
    final recipient = await _resolveCustomerEmail();
    if (recipient == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    try {
      final profile = ref.read(profileControllerProvider);
      final settings = ref.read(settingsControllerProvider);
      final template = ref.read(availableTemplatesProvider).firstWhere(
            (item) => item.id == widget.document.templateId,
            orElse: () => ref.read(availableTemplatesProvider).first,
          );
      final exportService = ref.read(documentExportServiceProvider);
      final bytes = await exportService.generatePdf(
        document: widget.document,
        template: template,
        preset: settings.activePreset,
        profile: profile,
        showWatermark: showWatermark,
      );
      final pdfPath = await exportService.savePdfToDevice(
        pdfBytes: bytes,
        fileName: '${widget.document.documentNumber}.pdf',
      );
      final emailService = ref.read(emailServiceProvider);
      final message = await emailService.sendDocument(
        EmailPayload(
          recipient: recipient,
          subject:
              '${widget.document.type.label} ${widget.document.documentNumber}',
          attachmentPath: pdfPath,
        ),
      );
      _showSnackBar(message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<String?> _resolveCustomerEmail() async {
    final controller =
        TextEditingController(text: widget.document.clientEmail.trim());
    String? errorText;

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Email customer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter the customer email. ShapBill will prepare the PDF, then you can choose Gmail or another email app to send it.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: controller.text.isEmpty,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Customer email',
                  hintText: 'customer@example.com',
                  errorText: errorText,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = controller.text.trim();
                if (!_looksLikeEmail(value)) {
                  setDialogState(
                      () => errorText = 'Enter a valid email address.');
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('Prepare email'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();
    return email;
  }

  bool _looksLikeEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  Future<String> _capturePreviewToFile() async {
    final bytes = await _screenshotController.capture(pixelRatio: 2.2);
    if (bytes == null) {
      throw Exception('Unable to capture preview');
    }
    final directory = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(directory.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final filePath =
        p.join(exportDir.path, '${widget.document.documentNumber}.png');
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return filePath;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
