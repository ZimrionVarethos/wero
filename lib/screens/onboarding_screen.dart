import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/atlas_primary_button.dart';

/// Welcome screen shown before sign-in.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const routeName = '/';
  static const _assetPath = 'assets/images/atlas';
  static const _sky = Color(0xFFDCE5EF);
  static const _ground = Color(0xFF294563);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _sky,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final artHeight = (constraints.maxHeight * .46)
                .clamp(270.0, 400.0)
                .toDouble();

            return CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _WelcomeCopy(),
                      const Spacer(),
                      SizedBox(
                        height: artHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              '$_assetPath/merapi.webp',
                              fit: BoxFit.cover,
                              alignment: Alignment.bottomCenter,
                              excludeFromSemantics: true,
                            ),
                            const Positioned(
                              left: AppSpacing.xl,
                              bottom: AppSpacing.md,
                              child: _TeraGreeting(),
                            ),
                          ],
                        ),
                      ),
                      ColoredBox(
                        color: _ground,
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.sm,
                            AppSpacing.xl,
                            AppSpacing.lg,
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: AtlasPrimaryButton(
                              label: 'Mulai',
                              onPressed: () =>
                                  context.push(AppRoutes.onboardingRegion),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeCopy extends StatelessWidget {
  const _WelcomeCopy();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            '${OnboardingScreen._assetPath}/wordmark.webp',
            width: 92,
            semanticLabel: 'Wero',
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              'Kenali Merapi.\nSiapkan langkah.',
              style: AppTextStyles.display.copyWith(
                fontSize: 42,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -1.7,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              'Pantau kabar gunung dan temukan bantuan di desamu.',
              style: AppTextStyles.body.copyWith(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeraGreeting extends StatefulWidget {
  const _TeraGreeting();

  @override
  State<_TeraGreeting> createState() => _TeraGreetingState();
}

class _TeraGreetingState extends State<_TeraGreeting> {
  bool _isWaving = false;

  @override
  Widget build(BuildContext context) {
    final assetName = _isWaving ? 'tera-sapa' : 'tera';
    final animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isWaving)
          Semantics(
            liveRegion: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text('Hai, aku Tera!', style: AppTextStyles.label),
              ),
            ),
          ),
        Semantics(
          toggled: _isWaving,
          child: IconButton(
            tooltip: 'Sapa Tera',
            onPressed: () => setState(() => _isWaving = !_isWaving),
            icon: AnimatedSwitcher(
              duration: animationDuration,
              child: Image.asset(
                '${OnboardingScreen._assetPath}/$assetName.webp',
                key: ValueKey(assetName),
                width: 146,
                height: 122,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
