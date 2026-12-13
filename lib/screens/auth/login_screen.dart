import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../routing/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/login_form_card.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.returnLocation});
  static const routeName = '/login';
  final String? returnLocation;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AtlasScaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/atlas/merapi-fajar-mobile.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99071B2B),
                  Color(0x44071B2B),
                  Color(0xCC071B2B),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const AppLogo(height: 32, light: true),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onHero,
                            ),
                            onPressed: () => context.go(AppRoutes.onboarding),
                            icon: const Icon(
                              WeroIcons.arrow_back_rounded,
                              size: 18,
                            ),
                            label: const Text('Pembuka'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'KENALI · SIAPKAN · SALING JAGA',
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.peach,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Langkah siaga\ndimulai di sini.',
                        style: AppTextStyles.heroTitle.copyWith(
                          fontSize: 34,
                          height: 1.16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Masuk untuk memantau kabar gunung, menemukan bantuan, dan terhubung dengan kerabat.',
                        style: AppTextStyles.heroBody.copyWith(
                          fontSize: 14,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 26),
                      TweenAnimationBuilder<double>(
                        duration: Duration(
                          milliseconds: reduceMotion ? 0 : 420,
                        ),
                        tween: Tween(begin: 0, end: 1),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 18 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: AppCard(
                          featured: true,
                          padding: const EdgeInsets.all(22),
                          child: LoginFormCard(returnLocation: returnLocation),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Wero · Kabar resmi, warga saling peduli.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.onHeroMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
