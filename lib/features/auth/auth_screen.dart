import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/primary_button.dart';
import '../app/app_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 2, vsync: this);
  final _createFormKey = GlobalKey<FormState>();

  late final TextEditingController _workspaceEmail;
  late final TextEditingController _name;
  late final TextEditingController _businessName;
  late final TextEditingController _createEmail;

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider);
    _workspaceEmail = TextEditingController(text: profile.email);
    _name = TextEditingController(text: profile.userName);
    _businessName = TextEditingController(text: profile.businessName);
    _createEmail = TextEditingController(text: profile.email);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _workspaceEmail.dispose();
    _name.dispose();
    _businessName.dispose();
    _createEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 880;
            final isCompact = constraints.maxHeight < 760;
            final form = _AuthPanel(
              tabController: _tabController,
              createFormKey: _createFormKey,
              workspaceEmail: _workspaceEmail,
              name: _name,
              businessName: _businessName,
              createEmail: _createEmail,
              busy: _busy,
              onOpenWorkspace: _openWorkspace,
              onCreate: _createWorkspace,
              requiredValidator: _required,
              compact: isCompact,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                              child: _AuthHeroPanel(
                                  busy: _busy, compact: isCompact)),
                          const SizedBox(width: 18),
                          Expanded(child: form),
                        ],
                      )
                    : Column(
                        children: [
                          _AuthHeroPanel(busy: _busy, compact: isCompact),
                          const SizedBox(height: 18),
                          form,
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? _required(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> _openWorkspace() async {
    if (_busy) {
      return;
    }

    setState(() => _busy = true);
    try {
      final current = ref.read(profileControllerProvider);
      final enteredEmail = _workspaceEmail.text.trim();
      if (enteredEmail.isNotEmpty && enteredEmail != current.email) {
        await ref.read(profileControllerProvider.notifier).update(
              current.copyWith(email: enteredEmail),
            );
      }
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await ref.read(settingsControllerProvider.notifier).login();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _createWorkspace() async {
    if (_busy || !_createFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _busy = true);
    try {
      final current = ref.read(profileControllerProvider);
      await ref.read(profileControllerProvider.notifier).update(
            current.copyWith(
              userName: _name.text.trim(),
              businessName: _businessName.text.trim(),
              email: _createEmail.text.trim(),
            ),
          );
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await ref.read(settingsControllerProvider.notifier).login();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}

class _AuthHeroPanel extends StatelessWidget {
  const _AuthHeroPanel({
    required this.busy,
    required this.compact,
  });

  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 34,
      padding: EdgeInsets.all(compact ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.softGold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Receipts & invoices, shap shap.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.deepEmerald,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'A clean local-first workspace for beautiful billing.',
            style: Theme.of(context)
                .textTheme
                .displayMedium
                ?.copyWith(fontSize: compact ? 28 : 34),
          ),
          const SizedBox(height: 12),
          Text(
            'This build focuses on a polished offline workflow: no ads, no noisy detours, and a clear local-first path from draft to export.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          SizedBox(height: compact ? 18 : 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _HeroPoint(
                  icon: Icons.offline_bolt_rounded,
                  label: 'Local-first workspace'),
              _HeroPoint(icon: Icons.hide_source_rounded, label: 'Zero ads'),
              _HeroPoint(
                  icon: Icons.picture_as_pdf_rounded,
                  label: 'Beautiful exports'),
            ],
          ),
          SizedBox(height: compact ? 18 : 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F9B6F),
                  Color(0xFF043B2E),
                ],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.business_center_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    busy
                        ? 'Opening your workspace...'
                        : 'Create a workspace for this device or continue into the one that already lives here.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideX(begin: -0.03, end: 0);
  }
}

class _HeroPoint extends StatelessWidget {
  const _HeroPoint({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.deepEmerald),
          const SizedBox(width: 10),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _AuthPanel extends StatelessWidget {
  const _AuthPanel({
    required this.tabController,
    required this.createFormKey,
    required this.workspaceEmail,
    required this.name,
    required this.businessName,
    required this.createEmail,
    required this.busy,
    required this.onOpenWorkspace,
    required this.onCreate,
    required this.requiredValidator,
    required this.compact,
  });

  final TabController tabController;
  final GlobalKey<FormState> createFormKey;
  final TextEditingController workspaceEmail;
  final TextEditingController name;
  final TextEditingController businessName;
  final TextEditingController createEmail;
  final bool busy;
  final VoidCallback onOpenWorkspace;
  final VoidCallback onCreate;
  final String? Function(String?) requiredValidator;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 34,
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          TabBar(
            controller: tabController,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: [AppColors.emerald, AppColors.deepEmerald],
              ),
            ),
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.deepEmerald,
            tabs: const [
              Tab(text: 'Open Workspace'),
              Tab(text: 'Create Workspace'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: compact ? 360 : 430,
            child: TabBarView(
              controller: tabController,
              children: [
                ListView(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.deepEmerald.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Open the local workspace on this device',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(
                            'ShapBill stores your invoices, receipts, branding files, and presets on-device in this build. Use your business email for continuity if you want it reflected in outgoing documents.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Business email',
                      controller: workspaceEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.security_rounded),
                      title: Text('Local workspace access'),
                      subtitle: Text(
                          'This screen opens a local workspace only. Live Google sign-in can be added later when a real auth backend is connected.'),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: 'Open Workspace',
                      icon: Icons.login_rounded,
                      isLoading: busy,
                      onPressed: busy ? null : onOpenWorkspace,
                    ),
                  ],
                ),
                Form(
                  key: createFormKey,
                  child: ListView(
                    children: [
                      AppTextField(
                          label: 'Your name',
                          controller: name,
                          validator: requiredValidator),
                      const SizedBox(height: 14),
                      AppTextField(
                          label: 'Business name',
                          controller: businessName,
                          validator: requiredValidator),
                      const SizedBox(height: 14),
                      AppTextField(
                        label: 'Business email',
                        controller: createEmail,
                        keyboardType: TextInputType.emailAddress,
                        validator: requiredValidator,
                      ),
                      const SizedBox(height: 14),
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.storage_rounded),
                        title: Text('Local-first setup'),
                        subtitle: Text(
                            'Your profile is created on this device now. Secure cloud sync can be added later without changing the daily workflow.'),
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: 'Create Workspace',
                        icon: Icons.person_add_alt_1_rounded,
                        isLoading: busy,
                        onPressed: busy ? null : onCreate,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 80.ms, duration: 350.ms)
        .slideX(begin: 0.03, end: 0);
  }
}
