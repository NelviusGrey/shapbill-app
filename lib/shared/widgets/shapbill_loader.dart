import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';

class ShapBillLoader extends StatelessWidget {
  const ShapBillLoader({
    super.key,
    this.width = 120,
    this.height = 120,
    this.fit = BoxFit.contain,
  });

  final double width;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final size = width < height ? width : height;
    final strokeWidth = (size * 0.06).clamp(2.4, 5.2).toDouble();
    final iconSize = (size * 0.58).clamp(16, 96).toDouble();

    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: size,
                child: CircularProgressIndicator(
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: AppColors.emerald,
                  backgroundColor: AppColors.emerald.withValues(alpha: 0.12),
                ),
              ),
              Container(
                width: iconSize,
                height: iconSize,
                padding:
                    EdgeInsets.all((iconSize * 0.08).clamp(2, 8).toDouble()),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset(
                  AppAssets.appIcon,
                  fit: fit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
