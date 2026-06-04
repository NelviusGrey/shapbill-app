import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bill_document.dart';
import '../../data/models/document_template.dart';
import '../../data/models/editor_preset.dart';
import '../../data/models/placed_element.dart';
import '../../data/models/user_profile.dart';
import 'glass_card.dart';

class DocumentPreviewCard extends StatelessWidget {
  const DocumentPreviewCard({
    super.key,
    required this.document,
    required this.template,
    required this.preset,
    required this.profile,
    required this.showWatermark,
    this.compact = false,
  });

  final BillDocument document;
  final DocumentTemplate template;
  final EditorPreset preset;
  final UserProfile profile;
  final bool showWatermark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = colorFromHex(template.accentHex);
    final secondary = colorFromHex(template.secondaryHex);
    final background = colorFromHex(preset.backgroundColorHex);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: preset.borderRadius,
      child: AspectRatio(
        aspectRatio: compact ? 0.86 : 0.72,
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: compact ? 700 : 820,
            height: compact ? 940 : 1140,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(preset.borderRadius),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: background,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            secondary.withValues(alpha: 0.26),
                            background,
                            accent.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (showWatermark)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: _WatermarkLayer(
                          preset: preset,
                          profile: profile,
                          compact: compact,
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.all(compact ? 14 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Header(
                          document: document,
                          accent: accent,
                          secondary: secondary,
                          profile: profile,
                          preset: preset,
                          compact: compact,
                        ),
                        SizedBox(height: compact ? 10 : 16),
                        _Meta(
                            document: document,
                            accent: accent,
                            compact: compact),
                        SizedBox(height: compact ? 10 : 16),
                        _BillTo(document: document, compact: compact),
                        SizedBox(height: compact ? 12 : 18),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ItemsTable(
                                    document: document,
                                    accent: accent,
                                    compact: compact),
                                SizedBox(height: compact ? 12 : 18),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: _Totals(
                                      document: document,
                                      accent: accent,
                                      compact: compact),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!compact &&
                            (preset.showNotes ||
                                preset.showTerms ||
                                preset.showBankDetails))
                          const Spacer(),
                        if (!compact)
                          _Footer(
                            document: document,
                            preset: preset,
                            profile: profile,
                            accent: accent,
                          ),
                      ],
                    ),
                  ),
                  if (document.elements.isNotEmpty)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: _ElementLayer(
                          elements: document.elements,
                          pageWidth: compact ? 700 : 820,
                          pageHeight: compact ? 940 : 1140,
                          compact: compact,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ElementLayer extends StatelessWidget {
  const _ElementLayer({
    required this.elements,
    required this.pageWidth,
    required this.pageHeight,
    required this.compact,
  });

  final List<PlacedElement> elements;
  final double pageWidth;
  final double pageHeight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final element in elements)
          Positioned(
            left: _position(element.x, pageWidth, compact ? 150 : 190),
            top: _position(element.y, pageHeight, compact ? 56 : 70),
            child: _DocumentStamp(
              label: element.label,
              scale: element.scale,
              compact: compact,
            ),
          ),
      ],
    );
  }

  double _position(double value, double max, double guard) {
    final raw = value >= 0 && value <= 1 ? value * max : value;
    return raw.clamp(12.0, max - guard).toDouble();
  }
}

class _DocumentStamp extends StatelessWidget {
  const _DocumentStamp({
    required this.label,
    required this.scale,
    required this.compact,
  });

  final String label;
  final double scale;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(label);
    final boundedScale = scale.clamp(0.75, 1.35).toDouble();
    final fontSize = (compact ? 18.0 : 24.0) * boundedScale;
    return Transform.rotate(
      angle: -0.14,
      child: Opacity(
        opacity: 0.86,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: (compact ? 16 : 22) * boundedScale,
            vertical: (compact ? 7 : 10) * boundedScale,
          ),
          decoration: BoxDecoration(
            color: style.background,
            border: Border.all(color: style.border, width: compact ? 2 : 3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: style.text,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
          ),
        ),
      ),
    );
  }

  _StampColors _styleFor(String label) {
    final normalized = label.toUpperCase();
    if (normalized.contains('PAID') ||
        normalized.contains('RECEIVED') ||
        normalized.contains('APPROVED') ||
        normalized.contains('THANK')) {
      return _StampColors(
        text: const Color(0xFF067647),
        border: const Color(0xFF079455),
        background: const Color(0xFFE8FFF4).withValues(alpha: 0.72),
      );
    }
    if (normalized.contains('PENDING') || normalized.contains('DRAFT')) {
      return _StampColors(
        text: const Color(0xFF9A5B00),
        border: const Color(0xFFD97706),
        background: const Color(0xFFFFF6DB).withValues(alpha: 0.78),
      );
    }
    if (normalized.contains('OVERDUE') || normalized.contains('CANCEL')) {
      return _StampColors(
        text: const Color(0xFFB42318),
        border: const Color(0xFFE11D48),
        background: const Color(0xFFFFE9EE).withValues(alpha: 0.78),
      );
    }
    return _StampColors(
      text: AppColors.deepEmerald,
      border: AppColors.emerald,
      background: Colors.white.withValues(alpha: 0.76),
    );
  }
}

class _StampColors {
  const _StampColors({
    required this.text,
    required this.border,
    required this.background,
  });

  final Color text;
  final Color border;
  final Color background;
}

class _WatermarkLayer extends StatelessWidget {
  const _WatermarkLayer({
    required this.preset,
    required this.profile,
    required this.compact,
  });

  final EditorPreset preset;
  final UserProfile profile;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final imageProvider = _resolveWatermarkProvider();
    final singleSize = compact
        ? 180.0 * (preset.watermarkScale / 0.26)
        : 240.0 * (preset.watermarkScale / 0.26);

    Widget image(double size) => Image(
          image: imageProvider,
          width: size,
          fit: BoxFit.contain,
          opacity: AlwaysStoppedAnimation(preset.watermarkOpacity),
        );

    return switch (preset.watermarkLayout) {
      WatermarkLayout.single => Align(
          alignment: _alignmentForPlacement(preset.watermarkPlacement),
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: image(singleSize),
          ),
        ),
      WatermarkLayout.wallpaper => Center(
          child: Image(
            image: imageProvider,
            width: compact ? 310 : 420,
            fit: BoxFit.contain,
            opacity: AlwaysStoppedAnimation(
              (preset.watermarkOpacity + 0.02).clamp(0.06, 0.35),
            ),
          ),
        ),
      WatermarkLayout.tiled || WatermarkLayout.repeated => LayoutBuilder(
          builder: (context, constraints) {
            final isTiled = preset.watermarkLayout == WatermarkLayout.tiled;
            final availableWidth =
                constraints.hasBoundedWidth ? constraints.maxWidth : 820.0;
            final availableHeight =
                constraints.hasBoundedHeight ? constraints.maxHeight : 1140.0;
            final tileSize =
                isTiled ? (compact ? 72.0 : 92.0) : (compact ? 96.0 : 122.0);
            final tileGap = isTiled ? 1.34 : 1.52;
            final columns =
                math.max(3, (availableWidth / (tileSize * tileGap)).ceil());
            final rows =
                math.max(4, (availableHeight / (tileSize * tileGap)).ceil());

            return Padding(
              padding: EdgeInsets.all(compact ? 16 : 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  rows,
                  (_) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      columns,
                      (_) => Transform.rotate(
                        angle: isTiled ? -0.16 : -0.1,
                        child: image(tileSize),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
    };
  }

  ImageProvider _resolveWatermarkProvider() {
    if (preset.useUploadedLogoWatermark &&
        profile.businessLogoPath.isNotEmpty &&
        File(profile.businessLogoPath).existsSync()) {
      return FileImage(File(profile.businessLogoPath));
    }
    return const AssetImage(AppAssets.watermark);
  }

  Alignment _alignmentForPlacement(WatermarkPlacement placement) {
    return switch (placement) {
      WatermarkPlacement.center => Alignment.center,
      WatermarkPlacement.bottomCenter => Alignment.bottomCenter,
      WatermarkPlacement.bottomRight => Alignment.bottomRight,
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.document,
    required this.accent,
    required this.secondary,
    required this.profile,
    required this.preset,
    required this.compact,
  });

  final BillDocument document;
  final Color accent;
  final Color secondary;
  final UserProfile profile;
  final EditorPreset preset;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hasLogo = profile.businessLogoPath.isNotEmpty &&
        File(profile.businessLogoPath).existsSync();
    final logo = hasLogo
        ? Container(
            width: compact ? 40 : 56,
            height: compact ? 40 : 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: FileImage(File(profile.businessLogoPath)),
                fit: BoxFit.cover,
              ),
            ),
          )
        : null;

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(compact ? 20 : 26),
        gradient: LinearGradient(
          colors: [accent, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: preset.logoPlacement == 'Centered'
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (logo != null) ...[
                  logo,
                  const SizedBox(height: 10),
                ],
                Text(
                  profile.businessName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: compact ? 16 : 20,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.address,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.92)),
                ),
                const SizedBox(height: 10),
                _DocBadge(document: document, compact: compact),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (logo != null && preset.logoPlacement == 'Top Left') ...[
                  logo,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.businessName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: compact ? 16 : 20,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.address,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92)),
                      ),
                    ],
                  ),
                ),
                if (logo != null && preset.logoPlacement == 'Top Right') ...[
                  const SizedBox(width: 12),
                  logo,
                ] else ...[
                  const SizedBox(width: 12),
                  _DocBadge(document: document, compact: compact),
                ],
              ],
            ),
    );
  }
}

class _DocBadge extends StatelessWidget {
  const _DocBadge({
    required this.document,
    required this.compact,
  });

  final BillDocument document;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14, vertical: compact ? 8 : 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        document.type.label.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.document,
    required this.accent,
    required this.compact,
  });

  final BillDocument document;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            document.documentNumber,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: accent,
                  fontSize: compact ? 14 : 16,
                ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Issued: ${formatDate(document.issueDate)}',
                style: Theme.of(context).textTheme.bodySmall),
            if (document.type == DocumentType.invoice &&
                document.dueDate != null)
              Text('Due: ${formatDate(document.dueDate!)}',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

class _BillTo extends StatelessWidget {
  const _BillTo({
    required this.document,
    required this.compact,
  });

  final BillDocument document;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.softGray,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill To',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(document.clientName,
              style: Theme.of(context).textTheme.titleMedium),
          if (document.clientEmail.isNotEmpty)
            Text(document.clientEmail,
                style: Theme.of(context).textTheme.bodySmall),
          if (document.clientPhone.isNotEmpty)
            Text(document.clientPhone,
                style: Theme.of(context).textTheme.bodySmall),
          if (document.clientAddress.isNotEmpty)
            Text(document.clientAddress,
                style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ItemsTable extends StatelessWidget {
  const _ItemsTable({
    required this.document,
    required this.accent,
    required this.compact,
  });

  final BillDocument document;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1.3),
      },
      border: TableBorder(
        horizontalInside: BorderSide(color: accent.withValues(alpha: 0.12)),
        left: BorderSide(color: accent.withValues(alpha: 0.12)),
        right: BorderSide(color: accent.withValues(alpha: 0.12)),
        bottom: BorderSide(color: accent.withValues(alpha: 0.12)),
      ),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          children: const [
            _Cell(label: 'Item', isHeader: true),
            _Cell(label: 'Qty', isHeader: true, align: TextAlign.center),
            _Cell(label: 'Total', isHeader: true, align: TextAlign.right),
          ],
        ),
        ...document.items.map(
          (item) => TableRow(
            children: [
              _Cell(
                  label: item.description.isEmpty
                      ? item.name
                      : '${item.name}\n${item.description}'),
              _Cell(
                  label: item.quantity
                      .toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1),
                  align: TextAlign.center),
              _Cell(
                  label: formatCurrency(item.total,
                      currencyCode: document.currencyCode),
                  align: TextAlign.right,
                  strong: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    this.isHeader = false,
    this.align = TextAlign.left,
    this.strong = false,
  });

  final String label;
  final bool isHeader;
  final TextAlign align;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        label,
        textAlign: align,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isHeader ? Colors.white : AppColors.ink,
              fontWeight:
                  isHeader || strong ? FontWeight.w800 : FontWeight.w500,
            ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({
    required this.document,
    required this.accent,
    required this.compact,
  });

  final BillDocument document;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: compact ? 170 : 220,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.softGray,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _Row(
              label: 'Subtotal',
              value: formatCurrency(document.subtotal,
                  currencyCode: document.currencyCode)),
          _Row(
              label: 'Discount',
              value: formatCurrency(document.additionalDiscount,
                  currencyCode: document.currencyCode)),
          _Row(
              label: 'Tax/VAT',
              value: formatCurrency(document.additionalTax,
                  currencyCode: document.currencyCode)),
          _Row(
              label: 'Shipping',
              value: formatCurrency(document.shippingFee,
                  currencyCode: document.currencyCode)),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: textTheme.bodyMedium
                      ?.copyWith(color: accent, fontWeight: FontWeight.w800)),
              Text(
                formatCurrency(document.grandTotal,
                    currencyCode: document.currencyCode),
                style: textTheme.bodyMedium
                    ?.copyWith(color: accent, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.document,
    required this.preset,
    required this.profile,
    required this.accent,
  });

  final BillDocument document;
  final EditorPreset preset;
  final UserProfile profile;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (preset.showNotes && document.notes.isNotEmpty)
          Text(document.notes, style: Theme.of(context).textTheme.bodySmall),
        if (preset.showTerms && document.termsAndConditions.isNotEmpty)
          const SizedBox(height: 6),
        if (preset.showTerms && document.termsAndConditions.isNotEmpty)
          Text(document.termsAndConditions,
              style: Theme.of(context).textTheme.bodySmall),
        if (preset.showBankDetails) const SizedBox(height: 12),
        if (preset.showBankDetails)
          Text(
            'Payment: ${document.paymentMethod} - ${document.bankDetails.isNotEmpty ? document.bankDetails : profile.bankDetails}',
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(color: accent),
          ),
        if (preset.showBankDetails && document.paymentLink.isNotEmpty)
          const SizedBox(height: 4),
        if (preset.showBankDetails && document.paymentLink.isNotEmpty)
          Text(
            'Pay online: ${document.paymentLink}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
          ),
        const SizedBox(height: 10),
        if (profile.signaturePath.isNotEmpty &&
            File(profile.signaturePath).existsSync())
          Align(
            alignment: switch (preset.signaturePlacement) {
              'Bottom Left' => Alignment.centerLeft,
              'Centered' => Alignment.center,
              _ => Alignment.centerRight,
            },
            child: SizedBox(
              height: 34,
              child: Image.file(File(profile.signaturePath)),
            ),
          ),
      ],
    );
  }
}
