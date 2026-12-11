import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../routing/app_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_primary_button.dart';

/// Form card for authentication (Sign In & Sign Up) with demo login support.
class LoginFormCard extends ConsumerStatefulWidget {
  const LoginFormCard({super.key});

  @override
  ConsumerState<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends ConsumerState<LoginFormCard> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isSignUp = false;
  bool _isLoading = false;
  bool _hidePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _fillDemoAccount() {
    _emailController.text = 'siagaku.admin@gmail.com';
    _passwordController.text = 'PasswordSiagaku123!';
    _submit();
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      if (_isSignUp) {
        final res = await authService.signUp(
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _nameController.text.isNotEmpty
              ? _nameController.text
              : 'Warga Siaga',
        );
        if (res?.session == null && mounted) {
          setState(() {
            _errorMessage = 'Akun terdaftar. Silakan verifikasi email.';
            _isSignUp = false;
          });
          return;
        }
      } else {
        await authService.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }

      if (mounted) {
        ref.invalidate(currentUserProvider);
        ref.invalidate(userProfileProvider);
        context.go(AppRoutes.activity);
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'Akun belum bisa diproses. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _AtlasAccountCover(isSignUp: _isSignUp),
          const SizedBox(height: AppSpacing.lg),
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppRadius.iconTile),
                border: Border.all(color: AppColors.borderNeutral),
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(_errorMessage!, style: AppTextStyles.body),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],
          if (_isSignUp) ...[
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration(
                label: 'Nama Lengkap',
                icon: Icons.person_outline_rounded,
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nama tidak boleh kosong'
                  : null,
            ),
            const SizedBox(height: AppSpacing.base),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(
              label: 'Email',
              icon: Icons.email_outlined,
            ),
            validator: (v) => v == null || !v.contains('@')
                ? 'Masukkan email yang valid'
                : null,
          ),
          const SizedBox(height: AppSpacing.base),
          TextFormField(
            controller: _passwordController,
            obscureText: _hidePassword,
            decoration: _inputDecoration(
              label: 'Kata Sandi',
              icon: Icons.lock_outline_rounded,
            ).copyWith(
              suffixIcon: IconButton(
                tooltip: _hidePassword ? 'Tampilkan sandi' : 'Sembunyikan sandi',
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            validator: (v) => v == null || v.length < 6
                ? 'Kata sandi minimal 6 karakter'
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_isLoading)
            Semantics(
              liveRegion: true,
              child: Text(
                'Memproses akun…',
                style: AppTextStyles.bodySecondary,
              ),
            ),
          AtlasPrimaryButton(
            label: _isSignUp ? 'Daftar' : 'Masuk',
            onPressed: _isLoading ? null : _submit,
          ),
          if (!_isSignUp) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _fillDemoAccount,
              icon: const Icon(
                Icons.bolt_rounded,
                size: 18,
                color: AppColors.accentOrange,
              ),
              label: const Text('Masuk Cepat (Akun Demo)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryNavy,
                side: const BorderSide(color: AppColors.borderNeutral),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.base),
          TextButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      setState(() {
                        _isSignUp = !_isSignUp;
                        _hidePassword = true;
                        _errorMessage = null;
                      });
                    },
            child: Text(
              _isSignUp
                  ? 'Sudah punya akun? Masuk'
                  : 'Belum punya akun? Daftar sekarang',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.mutedText, fontSize: 14),
      prefixIcon: Icon(icon, size: 20, color: AppColors.primaryNavy),
      filled: true,
      fillColor: AppColors.backgroundCream.withValues(alpha: 0.35),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.borderNeutral),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.borderNeutral),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.primaryNavy, width: 1.5),
      ),
    );
  }
}

class _AtlasAccountCover extends StatelessWidget {
  const _AtlasAccountCover({required this.isSignUp});

  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE0CC),
        border: Border.all(color: AppColors.primaryNavy),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: AppColors.primaryNavy, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    isSignUp ? 'Buat akun Wero' : 'Masuk ke Wero',
                    style: AppTextStyles.screenTitle.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isSignUp
                      ? 'Mulai dari wilayah yang kamu pantau.'
                      : 'Kabar dan bantuan warga dalam satu tempat.',
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Image.asset(
            isSignUp
                ? 'assets/images/atlas/tera-pandu.webp'
                : 'assets/images/atlas/tera-sapa.webp',
            height: 104,
            width: 96,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ],
      ),
    );
  }
}
