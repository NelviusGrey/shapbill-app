import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../shared/components/document_editor_screen.dart';
import '../../shared/widgets/app_sidebar.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../ai_assistant/ai_assistant_screen.dart';
import '../analytics/analytics_screen.dart';
import '../app/app_providers.dart';
import '../editor/customization_studio_screen.dart';
import '../editor/elements_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/settings_screen.dart';
import '../support/support_screen.dart';
import '../templates/template_gallery_screen.dart';
import 'dashboard_screen.dart';

class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final destination = ref.watch(shellDestinationProvider);
    final isWide = MediaQuery.sizeOf(context).width > 1040;
    final sidebarExpanded = ref.watch(sidebarExpandedProvider);
    final profile = ref.watch(profileControllerProvider);
    final displayName =
        profile.userName.trim().isEmpty ? 'there' : profile.userName.trim();
    final content = _buildContent(destination, ref);

    return GradientScaffold(
      scaffoldKey: _scaffoldKey,
      appBar: AppBar(
        leading: isWide
            ? null
            : IconButton(
                icon: const Icon(Icons.menu_rounded),
                tooltip: 'Open navigation',
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titleFor(destination)),
            Text(
              'Welcome back, $displayName',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => ref.read(shellDestinationProvider.notifier).state =
                ShellDestination.aiAssistant,
            icon: const Icon(Icons.auto_awesome_rounded),
            tooltip: 'Open AI assistant',
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: Colors.transparent,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppSidebar(
                    current: destination,
                    expanded: true,
                    onNavigate: (value) {
                      ref.read(shellDestinationProvider.notifier).state = value;
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickCreate(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Quick Create'),
      ),
      bottomNavigationBar: isWide
          ? null
          : _MobileNavBar(
              current: destination,
              onSelected: (value) {
                if (value == null) {
                  _scaffoldKey.currentState?.openDrawer();
                  return;
                }
                ref.read(shellDestinationProvider.notifier).state = value;
              },
            ),
      body: SafeArea(
        child: isWide
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: sidebarExpanded ? 320 : 112,
                      child: AppSidebar(
                        current: destination,
                        expanded: sidebarExpanded,
                        onToggle: () => ref
                            .read(sidebarExpandedProvider.notifier)
                            .state = !sidebarExpanded,
                        onNavigate: (value) => ref
                            .read(shellDestinationProvider.notifier)
                            .state = value,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GlassCard(
                        borderRadius: 34,
                        padding: EdgeInsets.zero,
                        child: content,
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: content,
              ),
      ),
    );
  }

  Widget _buildContent(ShellDestination destination, WidgetRef ref) {
    return switch (destination) {
      ShellDestination.home => DashboardScreen(
          onNavigate: (value) =>
              ref.read(shellDestinationProvider.notifier).state = value,
        ),
      ShellDestination.createInvoice =>
        const DocumentEditorScreen(type: DocumentType.invoice, embedded: true),
      ShellDestination.createReceipt =>
        const DocumentEditorScreen(type: DocumentType.receipt, embedded: true),
      ShellDestination.templates => const TemplateGalleryScreen(),
      ShellDestination.customization => const CustomizationStudioScreen(),
      ShellDestination.elements => const ElementsScreen(),
      ShellDestination.aiAssistant => const AiAssistantScreen(),
      ShellDestination.analytics => const AnalyticsScreen(),
      ShellDestination.history => const HistoryScreen(),
      ShellDestination.profile => const ProfileScreen(),
      ShellDestination.settings => const SettingsScreen(),
      ShellDestination.support => const SupportScreen(),
    };
  }

  String _titleFor(ShellDestination destination) {
    return switch (destination) {
      ShellDestination.home => 'Dashboard',
      ShellDestination.createInvoice => 'Create Invoice',
      ShellDestination.createReceipt => 'Create Receipt',
      ShellDestination.templates => 'Templates',
      ShellDestination.customization => 'Customization Studio',
      ShellDestination.elements => 'Elements',
      ShellDestination.aiAssistant => 'AI Assistant',
      ShellDestination.analytics => 'Analytics',
      ShellDestination.history => 'History',
      ShellDestination.profile => 'Profile',
      ShellDestination.settings => 'Settings',
      ShellDestination.support => 'Support',
    };
  }

  void _showQuickCreate(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxHeight: constraints.maxHeight * 0.78),
                child: GlassCard(
                  borderRadius: 30,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _QuickCreateTile(
                          icon: Icons.description_rounded,
                          title: 'Create invoice',
                          subtitle:
                              'Start a polished invoice with live preview.',
                          onTap: () {
                            ref.read(shellDestinationProvider.notifier).state =
                                ShellDestination.createInvoice;
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(height: 10),
                        _QuickCreateTile(
                          icon: Icons.receipt_long_rounded,
                          title: 'Create receipt',
                          subtitle:
                              'Capture paid transactions and share instantly.',
                          onTap: () {
                            ref.read(shellDestinationProvider.notifier).state =
                                ShellDestination.createReceipt;
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(height: 10),
                        _QuickCreateTile(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Open AI assistant',
                          subtitle:
                              'Draft reminders, notes, and invoice ideas.',
                          onTap: () {
                            ref.read(shellDestinationProvider.notifier).state =
                                ShellDestination.aiAssistant;
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MobileNavBar extends StatelessWidget {
  const _MobileNavBar({
    required this.current,
    required this.onSelected,
  });

  final ShellDestination current;
  final ValueChanged<ShellDestination?> onSelected;

  @override
  Widget build(BuildContext context) {
    final index = switch (current) {
      ShellDestination.home => 0,
      ShellDestination.createInvoice => 1,
      ShellDestination.createReceipt => 2,
      ShellDestination.history => 3,
      _ => 4,
    };

    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) {
        switch (value) {
          case 0:
            onSelected(ShellDestination.home);
          case 1:
            onSelected(ShellDestination.createInvoice);
          case 2:
            onSelected(ShellDestination.createReceipt);
          case 3:
            onSelected(ShellDestination.history);
          default:
            onSelected(null);
        }
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(
            icon: Icon(Icons.description_rounded), label: 'Invoice'),
        NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded), label: 'Receipt'),
        NavigationDestination(
            icon: Icon(Icons.history_rounded), label: 'History'),
        NavigationDestination(
            icon: Icon(Icons.dashboard_customize_rounded), label: 'More'),
      ],
    );
  }
}

class _QuickCreateTile extends StatelessWidget {
  const _QuickCreateTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Colors.white.withValues(alpha: 0.28),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF19B37C), Color(0xFF043B2E)],
                  ),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
