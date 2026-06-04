import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_enums.dart';
import '../../core/services/openai_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/bill_document.dart';
import '../../data/models/bill_line_item.dart';
import '../../data/models/ai_document_draft.dart';
import '../../data/models/custom_field.dart';
import '../../data/models/editor_preset.dart';
import '../../data/models/placed_element.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/document_preview_card.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_expandable_section.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/primary_button.dart';
import '../../features/app/app_providers.dart';
import 'document_preview_screen.dart';

class DocumentEditorScreen extends ConsumerStatefulWidget {
  const DocumentEditorScreen({
    super.key,
    required this.type,
    this.initialDocument,
    this.embedded = false,
  });

  final DocumentType type;
  final BillDocument? initialDocument;
  final bool embedded;

  @override
  ConsumerState<DocumentEditorScreen> createState() =>
      _DocumentEditorScreenState();
}

class _DocumentEditorScreenState extends ConsumerState<DocumentEditorScreen> {
  static const _uuid = Uuid();
  static const _stampLabels = [
    'PAID',
    'PENDING',
    'RECEIVED',
    'APPROVED',
    'OVERDUE',
    'DRAFT',
    'CANCELLED',
    'THANK YOU',
  ];

  final _formKey = GlobalKey<FormState>();
  final _screenshotController = ScreenshotController();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _numberController;
  late final TextEditingController _paymentMethodController;
  late final TextEditingController _bankDetailsController;
  late final TextEditingController _paymentLinkController;
  late final TextEditingController _notesController;
  late final TextEditingController _termsController;
  late final TextEditingController _discountController;
  late final TextEditingController _taxController;
  late final TextEditingController _shippingController;
  late final TextEditingController _amountPaidController;
  late final TextEditingController _balanceController;
  late final TextEditingController _issueDateController;
  late final TextEditingController _dueDateController;

  late DateTime _issueDate;
  DateTime? _dueDate;
  late String _currencyCode;
  late PaymentStatus _paymentStatus;
  late List<BillLineItem> _items;
  late List<CustomField> _customFields;
  late List<PlacedElement> _elements;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider);
    final existing = widget.initialDocument;
    final prefix = widget.type == DocumentType.invoice
        ? profile.invoicePrefix
        : profile.receiptPrefix;
    final existingCount = ref
        .read(documentsControllerProvider)
        .where((doc) => doc.type == widget.type)
        .length;

    _nameController = TextEditingController(text: existing?.clientName ?? '');
    _emailController = TextEditingController(text: existing?.clientEmail ?? '');
    _phoneController = TextEditingController(text: existing?.clientPhone ?? '');
    _addressController =
        TextEditingController(text: existing?.clientAddress ?? '');
    _numberController = TextEditingController(
      text: existing?.documentNumber ??
          '$prefix-${(existingCount + 1).toString().padLeft(4, '0')}',
    );
    _paymentMethodController =
        TextEditingController(text: existing?.paymentMethod ?? 'Bank Transfer');
    _bankDetailsController = TextEditingController(
        text: existing?.bankDetails ?? profile.bankDetails);
    _paymentLinkController =
        TextEditingController(text: existing?.paymentLink ?? '');
    _notesController = TextEditingController(
        text: existing?.notes ?? 'Thank you for your business.');
    _termsController = TextEditingController(
      text: existing?.termsAndConditions ??
          'Please keep this document for your records. Payment confirms acceptance of the work delivered.',
    );
    _discountController =
        TextEditingController(text: '${existing?.additionalDiscount ?? 0}');
    _shippingController =
        TextEditingController(text: '${existing?.shippingFee ?? 0}');
    _amountPaidController =
        TextEditingController(text: '${existing?.amountPaid ?? 0}');
    _balanceController =
        TextEditingController(text: '${existing?.balanceDue ?? 0}');

    _issueDate = existing?.issueDate ?? DateTime.now();
    _dueDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _issueDateController = TextEditingController(text: _formatDate(_issueDate));
    _dueDateController =
        TextEditingController(text: _formatDate(_dueDate ?? _issueDate));
    _currencyCode = existing?.currencyCode ?? profile.defaultCurrency;
    _paymentStatus = existing?.paymentStatus ?? PaymentStatus.unpaid;
    _items = existing?.items.isNotEmpty == true
        ? [...existing!.items]
        : [
            BillLineItem(
              id: _uuid.v4(),
              name: widget.type == DocumentType.invoice
                  ? 'Logo design'
                  : 'Payment received',
              description: widget.type == DocumentType.invoice
                  ? 'Brand identity project'
                  : 'Service payment',
              quantity: 1,
              unitPrice: widget.type == DocumentType.invoice ? 150000 : 50000,
            ),
          ];
    _taxController = TextEditingController(
      text: _formatAmountField(
          existing?.additionalTax ?? _defaultTaxAmount(profile.defaultTaxRate)),
    );
    _customFields = [...?existing?.customFields];
    _elements = [...?existing?.elements];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _numberController.dispose();
    _paymentMethodController.dispose();
    _bankDetailsController.dispose();
    _paymentLinkController.dispose();
    _notesController.dispose();
    _termsController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    _shippingController.dispose();
    _amountPaidController.dispose();
    _balanceController.dispose();
    _issueDateController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final templates = ref.watch(availableTemplatesProvider);
    final template = templates.firstWhere(
      (item) => item.id == settings.selectedTemplateId,
      orElse: () => templates.first,
    );
    final preset = settings.activePreset;
    const themeOptions = [
      {'name': 'Emerald Glass', 'accent': '#0F9B6F', 'background': '#F9FBFA'},
      {'name': 'Noir Mint', 'accent': '#062F24', 'background': '#F1FFF8'},
      {'name': 'Royal Indigo', 'accent': '#4338CA', 'background': '#F1F2FF'},
      {'name': 'Solar Gold', 'accent': '#B7791F', 'background': '#FFF7E6'},
      {'name': 'Lagos Neon', 'accent': '#00A86B', 'background': '#E8FFF4'},
      {'name': 'Coral Glass', 'accent': '#E11D48', 'background': '#FFF1F4'},
      {'name': 'Tech Slate', 'accent': '#334155', 'background': '#F3F7FA'},
      {'name': 'Paper Luxe', 'accent': '#5B4636', 'background': '#FFFDF7'},
      {'name': 'Midnight Mint', 'accent': '#115E59', 'background': '#EAF7F5'},
    ];

    final currentDocument =
        _buildDocument(isDraft: true, templateId: template.id);
    final showWatermark = settings.activePreset.showWatermark;

    final content = LoadingOverlay(
      isLoading: _busy,
      message: 'Preparing your ${widget.type.label.toLowerCase()}...',
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GlassCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppColors.deepEmerald.withValues(alpha: 0.12),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.deepEmerald),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Start from an AI brief',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Paste a plain-English instruction and let ShapBill draft the ${widget.type.label.toLowerCase()} fields for you.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    PrimaryButton(
                      label: 'Generate',
                      icon: Icons.auto_fix_high_rounded,
                      expand: false,
                      onPressed: _busy ? null : _openAiDraftDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: widget.type == DocumentType.invoice
                    ? 'Client details'
                    : 'Customer details',
                subtitle:
                    'Everything needed for a polished, professional document.',
                children: [
                  AppTextField(
                    label: widget.type == DocumentType.invoice
                        ? 'Client name'
                        : 'Customer name',
                    controller: _nameController,
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: widget.type == DocumentType.invoice
                        ? 'Client email'
                        : 'Customer email',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: widget.type == DocumentType.invoice
                        ? 'Client phone'
                        : 'Customer phone',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: widget.type == DocumentType.invoice
                        ? 'Client address'
                        : 'Customer address',
                    controller: _addressController,
                    maxLines: 2,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Document setup',
                subtitle: 'Set numbering, dates, currency, and payment flow.',
                children: [
                  AppTextField(
                      label: '${widget.type.label} number',
                      controller: _numberController,
                      validator: _required),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Issue date',
                          readOnly: true,
                          controller: _issueDateController,
                          onTap: () => _pickDate(
                            initial: _issueDate,
                            onSelected: (date) => setState(() {
                              _issueDate = date;
                              _issueDateController.text = _formatDate(date);
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: widget.type == DocumentType.invoice
                              ? 'Due date'
                              : 'Date paid',
                          readOnly: true,
                          controller: _dueDateController,
                          onTap: () => _pickDate(
                            initial: _dueDate ?? _issueDate,
                            onSelected: (date) => setState(() {
                              _dueDate = date;
                              _dueDateController.text = _formatDate(date);
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _currencyCode,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: const ['NGN', 'USD', 'EUR', 'GBP']
                        .map((value) =>
                            DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _currencyCode = value ?? 'NGN'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentStatus>(
                    value: _paymentStatus,
                    decoration:
                        const InputDecoration(labelText: 'Payment status'),
                    items: PaymentStatus.values
                        .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.name.toUpperCase())))
                        .toList(),
                    onChanged: (value) => setState(
                        () => _paymentStatus = value ?? PaymentStatus.unpaid),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                      label: 'Payment method',
                      controller: _paymentMethodController),
                  const SizedBox(height: 12),
                  AppTextField(
                      label: 'Bank details',
                      controller: _bankDetailsController,
                      maxLines: 2),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'Payment link',
                    hint: 'https://paystack.com/pay/your-link',
                    controller: _paymentLinkController,
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Branding, theme & watermark',
                subtitle:
                    'Upload logo and signature, choose placements, and style the document without leaving this screen.',
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: AppColors.deepEmerald.withValues(alpha: 0.08),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.visibility_off_rounded,
                            color: AppColors.deepEmerald),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Zero ads. All focus. Everything here is designed to keep creation smooth and distraction-free.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.deepEmerald),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _BrandAssetTile(
                        title: 'Business logo',
                        filePath: profile.businessLogoPath,
                        onUpload: () => _pickAndStoreBrandAsset(
                            assetType: 'logo', removeBackground: false),
                        onUploadClean: () => _pickAndStoreBrandAsset(
                            assetType: 'logo', removeBackground: true),
                      ),
                      _BrandAssetTile(
                        title: 'Signature',
                        filePath: profile.signaturePath,
                        onUpload: () => _pickAndStoreBrandAsset(
                            assetType: 'signature', removeBackground: false),
                        onUploadClean: () => _pickAndStoreBrandAsset(
                            assetType: 'signature', removeBackground: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Theme palette',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: themeOptions.map((option) {
                      final selected =
                          preset.accentColorHex == option['accent'];
                      return _ThemePaletteCard(
                        label: option['name']!,
                        accentHex: option['accent']!,
                        backgroundHex: option['background']!,
                        selected: selected,
                        onTap: () => _updatePreset(
                          preset.copyWith(
                            accentColorHex: option['accent'],
                            backgroundColorHex: option['background'],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: preset.logoPlacement,
                          decoration: const InputDecoration(
                              labelText: 'Logo placement'),
                          items: const ['Top Left', 'Top Right', 'Centered']
                              .map((value) => DropdownMenuItem(
                                  value: value, child: Text(value)))
                              .toList(),
                          onChanged: (value) => _updatePreset(
                              preset.copyWith(logoPlacement: value)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: preset.signaturePlacement,
                          decoration: const InputDecoration(
                              labelText: 'Signature placement'),
                          items: const [
                            'Bottom Right',
                            'Bottom Left',
                            'Centered'
                          ]
                              .map((value) => DropdownMenuItem(
                                  value: value, child: Text(value)))
                              .toList(),
                          onChanged: (value) => _updatePreset(
                              preset.copyWith(signaturePlacement: value)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: preset.useUploadedLogoWatermark,
                    title: const Text('Use uploaded logo as watermark'),
                    subtitle: const Text(
                        'Fallbacks to ShapBill watermark if no logo has been uploaded.'),
                    onChanged: (value) => _updatePreset(
                        preset.copyWith(useUploadedLogoWatermark: value)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: preset.showWatermark,
                    title: const Text('Show watermark'),
                    subtitle:
                        const Text('Turn the document watermark on or off.'),
                    onChanged: (value) =>
                        _updatePreset(preset.copyWith(showWatermark: value)),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<WatermarkPlacement>(
                    value: preset.watermarkPlacement,
                    decoration:
                        const InputDecoration(labelText: 'Watermark placement'),
                    items: WatermarkPlacement.values
                        .map((value) => DropdownMenuItem(
                            value: value, child: Text(value.label)))
                        .toList(),
                    onChanged: (value) => _updatePreset(
                        preset.copyWith(watermarkPlacement: value)),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<WatermarkLayout>(
                    value: preset.watermarkLayout,
                    decoration:
                        const InputDecoration(labelText: 'Watermark style'),
                    items: WatermarkLayout.values
                        .map((value) => DropdownMenuItem(
                            value: value, child: Text(value.label)))
                        .toList(),
                    onChanged: (value) =>
                        _updatePreset(preset.copyWith(watermarkLayout: value)),
                  ),
                  const SizedBox(height: 12),
                  Text('Watermark opacity',
                      style: Theme.of(context).textTheme.titleMedium),
                  Slider(
                    value: preset.watermarkOpacity,
                    min: 0.06,
                    max: 0.35,
                    divisions: 29,
                    label: '${(preset.watermarkOpacity * 100).round()}%',
                    onChanged: (value) =>
                        _updatePreset(preset.copyWith(watermarkOpacity: value)),
                  ),
                  Text('Watermark size',
                      style: Theme.of(context).textTheme.titleMedium),
                  Slider(
                    value: preset.watermarkScale,
                    min: 0.14,
                    max: 0.52,
                    divisions: 19,
                    label: '${(preset.watermarkScale * 100).round()}%',
                    onChanged: (value) =>
                        _updatePreset(preset.copyWith(watermarkScale: value)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Stamps & overlays',
                subtitle:
                    'Add status marks for receipts, invoices, and drafts.',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in _stampLabels)
                        ActionChip(
                          avatar: const Icon(Icons.approval_rounded, size: 18),
                          label: Text(label),
                          onPressed: () => _addStamp(label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_elements.isEmpty)
                    Text(
                      'No stamps added yet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final element in _elements)
                          InputChip(
                            avatar: const Icon(Icons.layers_rounded, size: 18),
                            label: Text(element.label),
                            onDeleted: () => _removeStamp(element),
                          ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Items & services',
                subtitle:
                    'Add, remove, and reorder line items with live totals.',
                action: TextButton.icon(
                  onPressed: () =>
                      setState(() => _items.add(BillLineItem(id: _uuid.v4()))),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add row'),
                ),
                children: [
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _items.length,
                    onReorder: _reorderItems,
                    buildDefaultDragHandles: false,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return LineItemEditorCard(
                        key: ValueKey(item.id),
                        item: item,
                        currencyCode: _currencyCode,
                        onChanged: (updated) {
                          setState(() => _items[index] = updated);
                        },
                        onRemove: () {
                          if (_items.length == 1) {
                            return;
                          }
                          setState(() => _items.removeAt(index));
                        },
                        dragHandle: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(Icons.drag_indicator_rounded,
                              color: AppColors.muted),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Totals & notes',
                subtitle:
                    'Fine tune totals, notes, and receipt/invoice extras.',
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: AppTextField(
                              label: 'Discount',
                              controller: _discountController,
                              keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: AppTextField(
                              label: 'Tax / VAT',
                              controller: _taxController,
                              keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: AppTextField(
                              label: 'Delivery / shipping fee',
                              controller: _shippingController,
                              keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: AppTextField(
                              label: 'Amount paid',
                              controller: _amountPaidController,
                              keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                      label: 'Balance if any',
                      controller: _balanceController,
                      keyboardType: TextInputType.number),
                  const SizedBox(height: 12),
                  AppTextField(
                      label: 'Notes',
                      controller: _notesController,
                      maxLines: 3),
                  const SizedBox(height: 12),
                  AppTextField(
                      label: 'Terms and conditions',
                      controller: _termsController,
                      maxLines: 3),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final field in _customFields)
                        InputChip(
                          label: Text('${field.label}: ${field.value}'),
                          onPressed: () =>
                              _showCustomFieldDialog(existing: field),
                          onDeleted: () =>
                              setState(() => _customFields.remove(field)),
                        ),
                      ActionChip(
                        label: const Text('Add custom field'),
                        avatar: const Icon(Icons.add_rounded, size: 18),
                        onPressed: () => _showCustomFieldDialog(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassExpandableSection(
                title: 'Live preview',
                subtitle: 'Exactly how your document will feel when shared.',
                children: [
                  Screenshot(
                    controller: _screenshotController,
                    child: DocumentPreviewCard(
                      document: currentDocument,
                      template: template,
                      preset: settings.activePreset,
                      profile: profile,
                      showWatermark: showWatermark,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Share PDF',
                          icon: Icons.ios_share_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy
                              ? null
                              : () => _sharePdf(currentDocument, showWatermark),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save PDF',
                          icon: Icons.picture_as_pdf_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy
                              ? null
                              : () => _savePdfToDevice(
                                  currentDocument, showWatermark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Share image',
                          icon: Icons.ios_share_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy ? null : _shareImage,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save image',
                          icon: Icons.image_rounded,
                          style: PrimaryButtonStyle.secondary,
                          onPressed: _busy ? null : _saveImage,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Save draft',
                      style: PrimaryButtonStyle.secondary,
                      isLoading: _busy,
                      onPressed: _busy
                          ? null
                          : () =>
                              _saveDocument(isDraft: true, openPreview: false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Generate ${widget.type.label}',
                      icon: Icons.rocket_launch_rounded,
                      isLoading: _busy,
                      onPressed: _busy
                          ? null
                          : () =>
                              _saveDocument(isDraft: false, openPreview: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) {
      return content;
    }

    return GradientScaffold(
      appBar: AppBar(
        title: Text(widget.initialDocument == null
            ? 'Create ${widget.type.label}'
            : 'Edit ${widget.type.label}'),
      ),
      body: content,
    );
  }

  Future<void> _saveDocument({
    required bool isDraft,
    required bool openPreview,
  }) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _busy = true);
    final settings = ref.read(settingsControllerProvider);
    final document = _buildDocument(
        isDraft: isDraft, templateId: settings.selectedTemplateId);
    await ref.read(documentsControllerProvider.notifier).upsert(document);
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(isDraft
              ? '${widget.type.label} saved as draft.'
              : '${widget.type.label} generated.')),
    );
    if (openPreview) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => DocumentPreviewScreen(document: document)),
      );
    }
  }

  Future<void> _sharePdf(BillDocument document, bool showWatermark) async {
    setState(() => _busy = true);
    try {
      final settings = ref.read(settingsControllerProvider);
      final profile = ref.read(profileControllerProvider);
      final template = ref.read(availableTemplatesProvider).firstWhere(
            (item) => item.id == document.templateId,
            orElse: () => ref.read(availableTemplatesProvider).first,
          );
      final exportService = ref.read(documentExportServiceProvider);
      final bytes = await exportService.generatePdf(
        document: document,
        template: template,
        preset: settings.activePreset,
        profile: profile,
        showWatermark: showWatermark,
      );
      await exportService.sharePdf(
        pdfBytes: bytes,
        fileName: '${document.documentNumber}.pdf',
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _savePdfToDevice(
      BillDocument document, bool showWatermark) async {
    setState(() => _busy = true);
    try {
      final settings = ref.read(settingsControllerProvider);
      final profile = ref.read(profileControllerProvider);
      final template = ref.read(availableTemplatesProvider).firstWhere(
            (item) => item.id == document.templateId,
            orElse: () => ref.read(availableTemplatesProvider).first,
          );
      final exportService = ref.read(documentExportServiceProvider);
      final bytes = await exportService.generatePdf(
        document: document,
        template: template,
        preset: settings.activePreset,
        profile: profile,
        showWatermark: showWatermark,
      );
      final filePath = await exportService.savePdfToDevice(
        pdfBytes: bytes,
        fileName: '${document.documentNumber}.pdf',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF saved to $filePath')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _shareImage() async {
    setState(() => _busy = true);
    try {
      final path = await _capturePreviewToFile();
      await Share.shareXFiles([XFile(path)]);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveImage() async {
    setState(() => _busy = true);
    try {
      final path = await _capturePreviewToFile();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image saved to $path')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<String> _capturePreviewToFile() async {
    final bytes = await _screenshotController.capture(pixelRatio: 2.2);
    if (bytes == null) {
      throw Exception('Preview capture failed');
    }
    final directory = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(directory.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final path = p.join(exportDir.path, '${_numberController.text}.png');
    final file = File(path);
    await file.writeAsBytes(bytes);
    return path;
  }

  BillDocument _buildDocument({
    required bool isDraft,
    required String templateId,
  }) {
    final now = DateTime.now();
    return BillDocument(
      id: widget.initialDocument?.id ?? _uuid.v4(),
      type: widget.type,
      documentNumber: _numberController.text.trim(),
      clientName: _nameController.text.trim(),
      clientEmail: _emailController.text.trim(),
      clientPhone: _phoneController.text.trim(),
      clientAddress: _addressController.text.trim(),
      issueDate: _issueDate,
      dueDate: _dueDate,
      currencyCode: _currencyCode,
      items: _items,
      additionalDiscount: _parseDouble(_discountController.text),
      additionalTax: _parseDouble(_taxController.text),
      shippingFee: _parseDouble(_shippingController.text),
      paymentStatus: _paymentStatus,
      paymentMethod: _paymentMethodController.text.trim(),
      bankDetails: _bankDetailsController.text.trim(),
      paymentLink: _paymentLinkController.text.trim(),
      notes: _notesController.text.trim(),
      termsAndConditions: _termsController.text.trim(),
      customFields: _customFields,
      elements: _elements,
      amountPaid: _parseDouble(_amountPaidController.text),
      balanceDue: _parseDouble(_balanceController.text),
      isDraft: isDraft,
      templateId: templateId,
      createdAt: widget.initialDocument?.createdAt ?? now,
      updatedAt: now,
    );
  }

  void _reorderItems(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2022),
      lastDate: DateTime(2035),
    );
    if (selected != null) {
      onSelected(selected);
    }
  }

  Future<void> _updatePreset(EditorPreset preset) async {
    await ref.read(settingsControllerProvider.notifier).setActivePreset(preset);
  }

  void _addStamp(String label) {
    final normalized = label.toUpperCase();
    final defaults = switch (normalized) {
      'PAID' => (x: 0.58, y: 0.58, scale: 1.12),
      'PENDING' => (x: 0.56, y: 0.52, scale: 1.04),
      'RECEIVED' => (x: 0.52, y: 0.62, scale: 1.0),
      'APPROVED' => (x: 0.56, y: 0.58, scale: 1.0),
      'OVERDUE' => (x: 0.54, y: 0.5, scale: 1.04),
      'DRAFT' => (x: 0.58, y: 0.2, scale: 0.92),
      'CANCELLED' => (x: 0.5, y: 0.5, scale: 1.0),
      'THANK YOU' => (x: 0.57, y: 0.74, scale: 0.92),
      _ => (x: 0.55, y: 0.58, scale: 1.0),
    };
    setState(() {
      _elements.add(
        PlacedElement(
          id: _uuid.v4(),
          label: label,
          x: defaults.x,
          y: defaults.y,
          scale: defaults.scale,
        ),
      );
    });
  }

  void _removeStamp(PlacedElement element) {
    setState(() => _elements.removeWhere((item) => item.id == element.id));
  }

  Future<void> _pickAndStoreBrandAsset({
    required String assetType,
    required bool removeBackground,
  }) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }

    setState(() => _busy = true);
    try {
      final path = removeBackground
          ? await ref.read(backgroundRemovalServiceProvider).processUpload(
                picked.path,
                assetType: assetType,
              )
          : await ref.read(fileAssetServiceProvider).persistFile(
                picked.path,
                folderName: '${assetType}_uploads',
              );

      final current = ref.read(profileControllerProvider);
      final updated = assetType == 'logo'
          ? current.copyWith(businessLogoPath: path)
          : current.copyWith(signaturePath: path);
      await ref.read(profileControllerProvider.notifier).update(updated);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            removeBackground
                ? '${assetType[0].toUpperCase()}${assetType.substring(1)} cleaned and uploaded. Best results come from light, plain backgrounds.'
                : '${assetType[0].toUpperCase()}${assetType.substring(1)} uploaded.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _showCustomFieldDialog({CustomField? existing}) async {
    final labelController = TextEditingController(text: existing?.label ?? '');
    final valueController = TextEditingController(text: existing?.value ?? '');

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(existing == null ? 'Add custom field' : 'Edit custom field'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Label', controller: labelController),
            const SizedBox(height: 12),
            AppTextField(label: 'Value', controller: valueController),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final updated = CustomField(
                label: labelController.text.trim(),
                value: valueController.text.trim(),
              );
              setState(() {
                if (existing == null) {
                  _customFields.add(updated);
                } else {
                  final index = _customFields.indexOf(existing);
                  _customFields[index] = updated;
                }
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _openAiDraftDialog() async {
    final controller = TextEditingController(
      text: widget.type == DocumentType.invoice
          ? 'Create an invoice for logo design, NGN 150000, client is Emeka, due next Friday.'
          : 'Create a receipt for NGN 25000 received from Kemi for POS settlement today.',
    );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Generate ${widget.type.label} from AI'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Describe the job, amount, client, due date, and any notes you already know. ShapBill will draft the form for you.',
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Brief',
                controller: controller,
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prompt = controller.text.trim();
              if (prompt.isEmpty) {
                return;
              }
              Navigator.of(context).pop();
              await _generateFromAi(prompt);
            },
            child: const Text('Generate Draft'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateFromAi(String prompt) async {
    setState(() => _busy = true);
    try {
      final draft = await ref.read(openAIServiceProvider).parseDocumentDraft(
            prompt: prompt,
            type: widget.type,
            currencyCode: _currencyCode,
            defaultTaxRate: double.tryParse(_taxController.text.trim()) ?? 0,
            paymentMethod: _paymentMethodController.text.trim().isEmpty
                ? 'Bank Transfer'
                : _paymentMethodController.text.trim(),
            bankDetails: _bankDetailsController.text.trim(),
          );
      if (!mounted) {
        return;
      }
      _applyAiDraft(draft);
      final missing = draft.missingFields.isEmpty
          ? 'AI draft applied.'
          : 'AI draft applied. Still missing: ${draft.missingFields.join(', ')}.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(missing)));
    } on OpenAIServiceException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Something went wrong while generating the AI draft.')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _applyAiDraft(AiDocumentDraft draft) {
    setState(() {
      _nameController.text = draft.clientName;
      _emailController.text = draft.clientEmail;
      _phoneController.text = draft.clientPhone;
      _addressController.text = draft.clientAddress;
      _currencyCode = draft.currencyCode;
      _issueDate = draft.issueDate;
      _issueDateController.text = _formatDate(draft.issueDate);
      _dueDate = draft.dueDate;
      _dueDateController.text = _formatDate(draft.dueDate ?? draft.issueDate);
      _paymentStatus = draft.paymentStatus;
      _paymentMethodController.text = draft.paymentMethod;
      _bankDetailsController.text = draft.bankDetails;
      _notesController.text = draft.notes;
      _termsController.text = draft.termsAndConditions;
      _discountController.text = _formatAmountField(draft.additionalDiscount);
      _taxController.text = _formatAmountField(draft.additionalTax);
      _shippingController.text = _formatAmountField(draft.shippingFee);
      _amountPaidController.text = _formatAmountField(draft.amountPaid);
      _balanceController.text = _formatAmountField(draft.balanceDue);
      _items = draft.items.isEmpty
          ? [
              BillLineItem(
                  id: _uuid.v4(),
                  name: widget.type == DocumentType.invoice
                      ? 'Service item'
                      : 'Payment received')
            ]
          : draft.items
              .map((item) =>
                  item.id.isEmpty ? item.copyWith(id: _uuid.v4()) : item)
              .toList();
    });
  }

  String _formatAmountField(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(2);
  }

  String? _required(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  double _parseDouble(String value) => double.tryParse(value.trim()) ?? 0;

  double _defaultTaxAmount(double ratePercent) {
    if (ratePercent <= 0) {
      return 0;
    }
    final taxableSubtotal = _items.fold<double>(
      0,
      (sum, item) => sum + (item.quantity * item.unitPrice) - item.discount,
    );
    return taxableSubtotal * (ratePercent / 100);
  }

  String _formatDate(DateTime value) {
    final month = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][value.month - 1];
    return '${value.day} $month ${value.year}';
  }
}

class _BrandAssetTile extends StatelessWidget {
  const _BrandAssetTile({
    required this.title,
    required this.filePath,
    required this.onUpload,
    required this.onUploadClean,
  });

  final String title;
  final String filePath;
  final VoidCallback onUpload;
  final VoidCallback onUploadClean;

  @override
  Widget build(BuildContext context) {
    final exists = filePath.isNotEmpty && File(filePath).existsSync();
    return Container(
      width: 230,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: exists
                ? Image.file(
                    File(filePath),
                    height: 82,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 82,
                    color: AppColors.softGray,
                    child: const Center(child: Icon(Icons.image_outlined)),
                  ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.upload_rounded, size: 18),
                label: const Text('Upload'),
                onPressed: onUpload,
              ),
              ActionChip(
                avatar: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('Upload + Clean'),
                onPressed: onUploadClean,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemePaletteCard extends StatelessWidget {
  const _ThemePaletteCard({
    required this.label,
    required this.accentHex,
    required this.backgroundHex,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String accentHex;
  final String backgroundHex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color parse(String hex) {
      final cleaned = hex.replaceAll('#', '');
      return Color(int.parse('FF$cleaned', radix: 16));
    }

    final accent = parse(accentHex);
    final background = parse(backgroundHex);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 138,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : Colors.white.withValues(alpha: 0.3),
            width: selected ? 2 : 1,
          ),
          color: Colors.white.withValues(alpha: 0.3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: [accent, background]),
              ),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class LineItemEditorCard extends StatefulWidget {
  const LineItemEditorCard({
    super.key,
    required this.item,
    required this.currencyCode,
    required this.onChanged,
    required this.onRemove,
    required this.dragHandle,
  });

  final BillLineItem item;
  final String currencyCode;
  final ValueChanged<BillLineItem> onChanged;
  final VoidCallback onRemove;
  final Widget dragHandle;

  @override
  State<LineItemEditorCard> createState() => _LineItemEditorCardState();
}

class _LineItemEditorCardState extends State<LineItemEditorCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _discountController;
  late final TextEditingController _taxController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _descriptionController =
        TextEditingController(text: widget.item.description);
    _quantityController =
        TextEditingController(text: '${widget.item.quantity}');
    _unitPriceController =
        TextEditingController(text: '${widget.item.unitPrice}');
    _discountController =
        TextEditingController(text: '${widget.item.discount}');
    _taxController = TextEditingController(text: '${widget.item.tax}');
  }

  @override
  void didUpdateWidget(covariant LineItemEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) {
      _nameController.text = widget.item.name;
      _descriptionController.text = widget.item.description;
      _quantityController.text = '${widget.item.quantity}';
      _unitPriceController.text = '${widget.item.unitPrice}';
      _discountController.text = '${widget.item.discount}';
      _taxController.text = '${widget.item.tax}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        borderRadius: 22,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _nameController.text.isEmpty
                        ? 'Line item'
                        : _nameController.text,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                widget.dragHandle,
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.danger),
                ),
              ],
            ),
            AppTextField(
                label: 'Item name',
                controller: _nameController,
                onChanged: (_) => _emit()),
            const SizedBox(height: 10),
            AppTextField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 2,
                onChanged: (_) => _emit()),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: AppTextField(
                        label: 'Quantity',
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _emit())),
                const SizedBox(width: 10),
                Expanded(
                    child: AppTextField(
                        label: 'Unit price',
                        controller: _unitPriceController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _emit())),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: AppTextField(
                        label: 'Discount',
                        controller: _discountController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _emit())),
                const SizedBox(width: 10),
                Expanded(
                    child: AppTextField(
                        label: 'Tax',
                        controller: _taxController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _emit())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _emit() {
    widget.onChanged(
      widget.item.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        quantity: double.tryParse(_quantityController.text.trim()) ?? 1,
        unitPrice: double.tryParse(_unitPriceController.text.trim()) ?? 0,
        discount: double.tryParse(_discountController.text.trim()) ?? 0,
        tax: double.tryParse(_taxController.text.trim()) ?? 0,
      ),
    );
    setState(() {});
  }
}
