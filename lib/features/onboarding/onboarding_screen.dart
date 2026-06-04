import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import '../../shared/widgets/primary_button.dart';
import '../app/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _slides = const [
    _SlideData(
      title: 'Create invoices in seconds',
      description: 'Spin up branded invoices fast with clean line items, due dates, payment details, and live preview.',
      icon: Icons.flash_on_rounded,
    ),
    _SlideData(
      title: 'Customize receipts your way',
      description: 'Pick templates, adjust layout and branding, and keep every receipt aligned with your business identity.',
      icon: Icons.palette_rounded,
    ),
    _SlideData(
      title: 'Track, share, and get paid faster',
      description: 'Save locally, export beautifully, share on the go, and keep a clear pulse on paid and unpaid documents.',
      icon: Icons.payments_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return GlassCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 94,
                            height: 94,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              gradient: const LinearGradient(
                                colors: [AppColors.emerald, AppColors.deepEmerald],
                              ),
                            ),
                            child: Icon(slide.icon, color: Colors.white, size: 42),
                          ),
                          const SizedBox(height: 28),
                          Text(slide.title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          Text(
                            slide.description,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 350.ms);
                  },
                ),
              ),
              const SizedBox(height: 18),
              SmoothPageIndicator(
                controller: _controller,
                count: _slides.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: AppColors.deepEmerald,
                  dotColor: AppColors.emerald.withValues(alpha: 0.24),
                  dotHeight: 10,
                  dotWidth: 10,
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: _index == _slides.length - 1 ? 'Get Started' : 'Next',
                onPressed: () async {
                  if (_index == _slides.length - 1) {
                    await ref.read(settingsControllerProvider.notifier).completeOnboarding();
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
