import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';
import '../widgets/decorative_backdrop.dart';

class TutorialScreen extends ConsumerStatefulWidget {
  const TutorialScreen({super.key});

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < 3) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: AppDurations.short,
        curve: Curves.easeInOut,
      );
    } else {
      _onSkip();
    }
  }

  void _onSkip() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    final List<_TutorialSlide> slides = [
      _TutorialSlide(
        icon: Icons.touch_app,
        title: strings.tutorialMechanic1Title,
        description: strings.tutorialMechanic1Body,
      ),
      _TutorialSlide(
        icon: Icons.compare_arrows,
        title: strings.tutorialMechanic2Title,
        description: strings.tutorialMechanic2Body,
      ),
      _TutorialSlide(
        icon: Icons.rotate_right,
        title: strings.tutorialMechanic3Title,
        description: strings.tutorialMechanic3Body,
      ),
      _TutorialSlide(
        icon: Icons.done_all,
        title: strings.tutorialMechanic4Title,
        description: strings.tutorialMechanic4Body,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecorativeBackdrop(glowColor: AppColors.primary),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: slides.length,
                    itemBuilder: (context, index) {
                      final slide = slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                slide.icon,
                                size: 80,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              slide.title,
                              style: Theme.of(context).textTheme.displaySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              slide.description,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TertiaryButton(
                        onPressed: _onSkip,
                        label: strings.tutorialSkip,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          slides.length,
                          (index) => AnimatedContainer(
                            duration: AppDurations.short,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == index ? 16 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? AppColors.primary
                                  : AppColors.textSecondary.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      PrimaryButton(
                        onPressed: _onNext,
                        label: _currentPage == slides.length - 1
                            ? strings.tutorialPlay
                            : strings.tutorialNext,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorialSlide {
  final IconData icon;
  final String title;
  final String description;

  const _TutorialSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}
