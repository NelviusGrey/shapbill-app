import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'glass_card.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = const [AppColors.emerald, AppColors.deepEmerald],
  });

  final String label;
  final String value;
  final IconData icon;
  final List<Color> highlight;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 22,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 122;
          final iconSize = compact ? 34.0 : 42.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(compact ? 12 : 14),
                      gradient: LinearGradient(colors: highlight),
                    ),
                    child: Icon(icon,
                        color: Colors.white, size: compact ? 18 : 22),
                  ),
                  const Spacer(),
                  Icon(Icons.north_east_rounded,
                      color: highlight.first, size: compact ? 16 : 18),
                ],
              ),
              SizedBox(height: compact ? 8 : 12),
              Flexible(
                child: Text(
                  label,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              SizedBox(height: compact ? 2 : 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
