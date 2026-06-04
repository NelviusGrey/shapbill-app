import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'glass_card.dart';

class GlassExpandableSection extends StatelessWidget {
  const GlassExpandableSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.leading,
    this.initiallyExpanded = true,
    this.action,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? leading;
  final bool initiallyExpanded;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          leading: leading,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.deepEmerald,
          collapsedIconColor: AppColors.deepEmerald,
          title: Text(title, style: Theme.of(context).textTheme.titleLarge),
          subtitle: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          trailing: action ?? const Icon(Icons.keyboard_arrow_down_rounded),
          children: [
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
