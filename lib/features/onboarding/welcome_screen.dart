import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/primary_button.dart';
import '../app/app_providers.dart';
import 'onboarding_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GradientScaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact =
                constraints.maxHeight < 760 || constraints.maxWidth < 390;
            final heroHeight = constraints.maxHeight * (isCompact ? 0.38 : 0.5);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: heroHeight.clamp(240.0, 420.0),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(36),
                          child: Image.asset(
                            AppAssets.firstScreen,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.35),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          top: 18,
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: const [
                              _HeroBadge(
                                  icon: Icons.auto_graph_rounded,
                                  label: 'Clean exports'),
                              _HeroBadge(
                                  icon: Icons.lock_open_rounded,
                                  label: 'Local-first'),
                              _HeroBadge(
                                  icon: Icons.payments_rounded,
                                  label: 'Payment links'),
                            ],
                          ),
                        ),
                        if (!isCompact)
                          Positioned(
                            left: 18,
                            right: 18,
                            bottom: 18,
                            child: GlassCard(
                              borderRadius: 28,
                              padding: const EdgeInsets.all(18),
                              child: const _HeroMetrics(),
                            ),
                          ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 450.ms)
                      .slideY(begin: 0.04, end: 0),
                  if (isCompact) ...[
                    const SizedBox(height: 12),
                    const GlassCard(
                      borderRadius: 28,
                      padding: EdgeInsets.all(18),
                      child: _HeroMetrics(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create polished receipts and invoices, shap shap.',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'ShapBill helps freelancers, artisans, SMEs, consultants, and vendors move from idea to invoice with a product experience that feels sharp, modern, and practical.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            _InlineFeature(label: 'Glassy templates'),
                            _InlineFeature(label: 'Fast invoice flow'),
                            _InlineFeature(label: 'Watermark-aware exports'),
                            _InlineFeature(label: 'AI-ready drafting'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Get Started',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const OnboardingScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: 'Login or Create Account',
                          style: PrimaryButtonStyle.secondary,
                          onPressed: () => ref
                              .read(settingsControllerProvider.notifier)
                              .completeOnboarding(),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 120.ms, duration: 400.ms),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.deepEmerald,
              ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _HeroMetrics extends StatelessWidget {
  const _HeroMetrics();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: const [
        SizedBox(
            width: 110, child: _HeroMetric(value: '8', label: 'Templates')),
        SizedBox(
            width: 110,
            child: _HeroMetric(value: 'PDF', label: 'Instant sharing')),
        SizedBox(
            width: 110, child: _HeroMetric(value: 'AI', label: 'Smart assist')),
      ],
    );
  }
}

class _InlineFeature extends StatelessWidget {
  const _InlineFeature({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.deepEmerald,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
