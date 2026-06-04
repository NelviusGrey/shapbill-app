import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AnimatedIconButton extends StatefulWidget {
  const AnimatedIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isActive = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isActive;

  @override
  State<AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<AnimatedIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final child = AnimatedScale(
      scale: _pressed ? 0.92 : 1,
      duration: const Duration(milliseconds: 120),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: widget.isActive
              ? const LinearGradient(colors: [AppColors.emerald, AppColors.deepEmerald])
              : null,
          color: widget.isActive
              ? null
              : Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.54),
          border: Border.all(
            color: widget.isActive
                ? Colors.transparent
                : Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.7),
          ),
        ),
        child: Icon(
          widget.icon,
          color: widget.isActive ? Colors.white : AppColors.deepEmerald,
        ),
      ),
    );

    return Tooltip(
      message: widget.tooltip ?? '',
      child: GestureDetector(
        onTapDown: widget.onPressed == null ? null : (_) => setState(() => _pressed = true),
        onTapCancel: widget.onPressed == null ? null : () => setState(() => _pressed = false),
        onTapUp: widget.onPressed == null
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              },
        child: child,
      ),
    );
  }
}
