import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'shapbill_loader.dart';

enum GradientButtonStyle { filled, secondary, ghost }

class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = GradientButtonStyle.filled,
    this.expand = true,
    this.isLoading = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GradientButtonStyle style;
  final bool expand;
  final bool isLoading;
  final EdgeInsetsGeometry padding;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final buttonChild = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: widget.isLoading
          ? const SizedBox(
              key: ValueKey('loader'),
              height: 24,
              width: 24,
              child: Center(
                child: ShapBillLoader(width: 24, height: 24),
              ),
            )
          : _ButtonLabel(
              key: const ValueKey('label'),
              label: widget.label,
              icon: widget.icon,
              isGhost: widget.style == GradientButtonStyle.ghost,
            ),
    );

    final button = switch (widget.style) {
      GradientButtonStyle.filled => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: enabled
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF19B37C), AppColors.deepEmerald],
                  )
                : LinearGradient(
                    colors: [
                      AppColors.muted.withValues(alpha: 0.35),
                      AppColors.muted.withValues(alpha: 0.28),
                    ],
                  ),
            boxShadow: enabled
                ? const [
                    BoxShadow(
                      color: Color(0x3319B37C),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? widget.onPressed : null,
              borderRadius: BorderRadius.circular(24),
              onHighlightChanged: _handleHighlight,
              child: Padding(
                padding: widget.padding,
                child: DefaultTextStyle.merge(
                  style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.white) ??
                      const TextStyle(),
                  child: IconTheme(
                    data: const IconThemeData(color: Colors.white),
                    child: Center(child: buttonChild),
                  ),
                ),
              ),
            ),
          ),
        ),
      GradientButtonStyle.secondary => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.58),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.72),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? widget.onPressed : null,
              borderRadius: BorderRadius.circular(24),
              onHighlightChanged: _handleHighlight,
              child: Padding(
                padding: widget.padding,
                child: DefaultTextStyle.merge(
                  style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: AppColors.deepEmerald) ??
                      const TextStyle(),
                  child: IconTheme(
                    data: const IconThemeData(color: AppColors.deepEmerald),
                    child: Center(child: buttonChild),
                  ),
                ),
              ),
            ),
          ),
        ),
      GradientButtonStyle.ghost => Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(20),
            onHighlightChanged: _handleHighlight,
            child: Padding(
              padding: widget.padding,
              child: DefaultTextStyle.merge(
                style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.deepEmerald) ??
                    const TextStyle(),
                child: IconTheme(
                  data: const IconThemeData(color: AppColors.deepEmerald),
                  child: Center(child: buttonChild),
                ),
              ),
            ),
          ),
        ),
    };

    final scaled = AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: button,
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: scaled)
        : scaled;
  }

  void _handleHighlight(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    super.key,
    required this.label,
    required this.icon,
    required this.isGhost,
  });

  final String label;
  final IconData? icon;
  final bool isGhost;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 10),
          ],
          Text(label, maxLines: 1, softWrap: false),
        ],
      ),
    );
  }
}
