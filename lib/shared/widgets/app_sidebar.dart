import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../features/app/app_providers.dart';
import 'app_logo.dart';
import 'glass_card.dart';
import 'sidebar_item.dart';

class AppSidebar extends ConsumerWidget {
  const AppSidebar({
    super.key,
    required this.current,
    required this.onNavigate,
    required this.expanded,
    this.onToggle,
  });

  final ShellDestination current;
  final ValueChanged<ShellDestination> onNavigate;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final displayName = profile.userName.trim().isEmpty
        ? 'Your workspace'
        : profile.userName.trim();
    final businessName = profile.businessName.trim().isEmpty
        ? 'Set up your business profile'
        : profile.businessName.trim();
    final avatarInitial = profile.userName.trim().isEmpty
        ? 'U'
        : profile.userName.trim()[0].toUpperCase();

    return GlassCard(
      borderRadius: 34,
      padding: EdgeInsets.all(expanded ? 20 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: expanded
                    ? const AppLogo(size: 126, showTagline: true)
                    : const Center(child: AppLogo(size: 58)),
              ),
              if (onToggle != null)
                IconButton(
                  onPressed: onToggle,
                  icon: Icon(
                      expanded ? Icons.menu_open_rounded : Icons.menu_rounded),
                  tooltip: expanded ? 'Collapse sidebar' : 'Expand sidebar',
                ),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: expanded
                ? Container(
                    key: const ValueKey('expanded-profile'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0E4F3B),
                          Color(0xFF0A2E24),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          child: Text(
                            avatarInitial,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                businessName,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.82),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(
                    key: const ValueKey('collapsed-profile'),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.deepEmerald,
                      child: Text(
                        avatarInitial,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          if (expanded)
            Text(
              'Workspace',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: shellNavigationItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = shellNavigationItems[index];
                return SidebarItem(
                  label: item.label,
                  icon: item.icon,
                  selected: current == item.destination,
                  collapsed: !expanded,
                  highlight: false,
                  onTap: () => onNavigate(item.destination),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (expanded)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withValues(alpha: 0.42),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Today\'s focus',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Create documents fast, keep your brand sharp, and move every payment closer to done. Zero ads, just workflow.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
