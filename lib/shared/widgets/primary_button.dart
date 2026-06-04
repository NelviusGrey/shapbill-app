import 'package:flutter/material.dart';

import 'gradient_button.dart';

enum PrimaryButtonStyle { filled, secondary, ghost }

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PrimaryButtonStyle.filled,
    this.expand = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PrimaryButtonStyle style;
  final bool expand;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      expand: expand,
      isLoading: isLoading,
      style: switch (style) {
        PrimaryButtonStyle.filled => GradientButtonStyle.filled,
        PrimaryButtonStyle.secondary => GradientButtonStyle.secondary,
        PrimaryButtonStyle.ghost => GradientButtonStyle.ghost,
      },
    );
  }
}
