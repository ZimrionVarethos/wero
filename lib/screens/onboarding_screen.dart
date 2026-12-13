import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_logo.dart';
import '../widgets/atlas_primary_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const routeName = '/';
  static const _heroIllustration =
      'assets/images/atlas/merapi-fajar-mobile.jpg';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navyDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _heroIllustration,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.22, 0.44, 0.70, 1.0],
                  colors: [
                    Color(0x42071B2B),
                    Color(0x00071B2B),
                    Color(0x00071B2B),
                    Color(0x85071B2B),
                    Color(0xBD071B2B),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.xl,
                        AppSpacing.xl,
                        42,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppLogo(height: 36, light: true),
                          const Spacer(),
                          const SizedBox(height: AppSpacing.xxl),
                          Semantics(
                            header: true,
                            child: Text(
                              'Kenali Merapi.\nSiapkan langkah.',
                              style: AppTextStyles.heroTitle,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Text(
                              'Pantau kabar Merapi dan temukan bantuan di desamu.',
                              style: AppTextStyles.heroBody,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          WeroMulaiButton(
                            label: 'Mulai',
                            onPressed: () => context.go(AppRoutes.activity),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
