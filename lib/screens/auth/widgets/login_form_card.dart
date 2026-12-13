import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../routing/app_router.dart';
import '../../../routing/auth_redirect.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_primary_button.dart';
import '../../../widgets/atlas_scaffold.dart';

class LoginFormCard extends ConsumerStatefulWidget {
  const LoginFormCard({super.key, this.returnLocation});
  final String? returnLocation;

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
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _message = null;
    });
    try {
      final service = ref.read(authServiceProvider);
      final response = _isSignUp
          ? await service.signUp(
              email: _emailController.text,
              password: _passwordController.text,
              displayName: _nameController.text.trim(),
            )
          : await service.signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );
      if (!mounted) return;
      if (response?.session == null) {
        setState(() {
          _message = _isSignUp
              ? 'Akun terdaftar. Periksa email untuk verifikasi, lalu masuk.'
              : 'Sesi belum terbentuk. Silakan masuk kembali.';
          _messageIsError = !_isSignUp;
          _isSignUp = false;
          _passwordController.clear();
        });
        return;
      }
      TextInput.finishAutofillContext();
      ref.invalidate(currentUserProvider);
      ref.invalidate(userProfileProvider);
      context.go(
        safeReturnLocation(widget.returnLocation) ?? AppRoutes.activity,
      );
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message =
              'Akun belum bisa diproses. Periksa koneksi lalu coba lagi.';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AutofillGroup(
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WeroIconDisc(icon: WeroIcons.lock_person_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isSignUp ? 'Buat akun Wero' : 'Selamat datang kembali',
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isSignUp
                          ? 'Satu akun untuk langkah siaga bersama.'
                          : 'Masuk ke ruang siagamu.',
                      style: AppTextStyles.bodySecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_message != null) ...[
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: AtlasSurfaces.card(
                  accent: _messageIsError ? AppColors.awas : AppColors.line,
                  radius: 16,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _messageIsError
                          ? WeroIcons.error_outline_rounded
                          : WeroIcons.mark_email_read_outlined,
                      size: 20,
                      color: _messageIsError
                          ? AppColors.awas
                          : AppColors.orange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _message!,
                        style: AppTextStyles.bodySecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (_isSignUp) ...[
            TextFormField(
              controller: _nameController,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                'Nama lengkap',
                WeroIcons.person_outline_rounded,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Isi nama lengkapmu.'
                  : null,
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _emailController,
            enabled: !_isLoading,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              'Email',
              WeroIcons.alternate_email_rounded,
            ),
            validator: (value) =>
                value == null ||
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value.trim())
                ? 'Masukkan alamat email yang valid.'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            enabled: !_isLoading,
            autofillHints: [
              _isSignUp ? AutofillHints.newPassword : AutofillHints.password,
            ],
            obscureText: _hidePassword,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration:
                _inputDecoration(
                  'Kata sandi',
                  WeroIcons.lock_outline_rounded,
                ).copyWith(
                  suffixIcon: IconButton(
                    tooltip: _hidePassword
                        ? 'Tampilkan sandi'
                        : 'Sembunyikan sandi',
                    onPressed: _isLoading
                        ? null
                        : () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword
                          ? WeroIcons.visibility_outlined
                          : WeroIcons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
                ),
            validator: (value) => value == null || value.length < 6
                ? 'Kata sandi minimal 6 karakter.'
                : null,
          ),
          const SizedBox(height: 22),
          if (_isLoading) ...[
            Semantics(
              liveRegion: true,
              child: Text('Memproses akun…', style: AppTextStyles.caption),
            ),
            const SizedBox(height: 10),
          ],
          AtlasPrimaryButton(
            label: _isSignUp ? 'Buat akun' : 'Masuk ke Wero',
            onPressed: _isLoading ? null : _submit,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _isLoading
                ? null
                : () => setState(() {
                    _isSignUp = !_isSignUp;
                    _hidePassword = true;
                    _message = null;
                    _passwordController.clear();
                    _formKey.currentState?.reset();
                  }),
            child: Text(
              _isSignUp
                  ? 'Sudah punya akun? Masuk'
                  : 'Belum punya akun? Daftar',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          const Divider(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                WeroIcons.shield_outlined,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Masuk diperlukan untuk membuka aplikasi. Detail SOS dan kerabat mengikuti izin akunmu.',
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppColors.orange),
        filled: true,
        fillColor: AppColors.surface,
      );
}
