import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';
import '../app/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Settings',
          subtitle:
              'Tune the product feel, local-first storage behavior, and release readiness.',
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ThemeMode.values
                    .map(
                      (mode) => ChoiceChip(
                        label: Text(_labelFor(mode)),
                        selected: themeMode == mode,
                        onSelected: (_) => ref
                            .read(settingsControllerProvider.notifier)
                            .setThemeMode(mode),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.motion_photos_auto_rounded),
                title: Text('Polished motion system'),
                subtitle: Text(
                    'Buttons, drawers, and key product moments use lightweight motion for a more polished feel.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            children: [
              SwitchListTile(
                value: settings.hasSeenOnboarding,
                title: const Text('Onboarding completed'),
                subtitle: const Text('Stored locally for this device.'),
                onChanged: null,
              ),
              SwitchListTile(
                value: settings.isAuthenticated,
                title: const Text('Workspace active on this device'),
                subtitle: const Text(
                    'This build opens a local-first workspace instead of a cloud auth session.'),
                onChanged: null,
              ),
              const ListTile(
                title: Text('Cloud sync'),
                subtitle: Text(
                    'Not enabled in this build. Documents and branding data stay on-device for now.'),
              ),
              const ListTile(
                title: Text('Secure keys'),
                subtitle: Text(
                    'Payment and OpenAI credentials should live in secure configuration, not source code.'),
              ),
              const ListTile(
                title: Text('Export services'),
                subtitle: Text(
                    'PDF, image, WhatsApp-style sharing, and system email sharing are live. Dedicated delivery providers can be connected later.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Privacy & data',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColors.deepEmerald.withValues(alpha: 0.08),
                ),
                child: Text(
                  'ShapBill currently stores invoices, receipts, profile details, saved chats, and branding files on this device. No ads are shown in the app.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.deepEmerald),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_rounded),
                title: const Text('View in-app privacy summary'),
                subtitle: const Text(
                    'Useful for Play Console prep while your hosted privacy policy URL is being arranged.'),
                onTap: () => _showPrivacySummary(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _labelFor(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  void _showPrivacySummary(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.78,
        child: GlassCard(
          borderRadius: 30,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: const [
              Text('ShapBill privacy summary',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              SizedBox(height: 12),
              Text(
                  '1. ShapBill stores invoices, receipts, presets, chat history, and profile details locally on your device in this build.'),
              SizedBox(height: 8),
              Text(
                  '2. When you upload a business logo or signature, the selected file is copied into the app storage so it can be reused in templates and exports.'),
              SizedBox(height: 8),
              Text(
                  '3. Export actions create PDF or image files on-device and hand them to the system share sheet when you choose to share them.'),
              SizedBox(height: 8),
              Text(
                  '4. The AI assistant currently runs in an offline suggestions mode unless a secure production backend is connected in a future release.'),
              SizedBox(height: 8),
              Text(
                  '5. ShapBill does not require an app purchase in this launch build. Payment links inside documents are only for your customers to pay you.'),
              SizedBox(height: 8),
              Text('6. ShapBill does not show third-party ads in this build.'),
              SizedBox(height: 8),
              Text(
                  '7. Before publishing on Google Play, host a public privacy policy URL that matches this in-app summary and your final production integrations.'),
            ],
          ),
        ),
      ),
    );
  }
}
