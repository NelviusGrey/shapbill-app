import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 112,
    this.showTagline = false,
    this.center = false,
  });

  final double size;
  final bool showTagline;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'ShapBill',
          image: true,
          child: Image.asset(
            AppAssets.appIcon,
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          const Text(
            'Receipts & invoices, shap shap.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
