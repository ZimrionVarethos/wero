import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/providers/auth_providers.dart';
import '../../core/providers/supabase_providers.dart';
import '../../models/region.dart';
import '../../models/user_profile.dart';
import '../../routing/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_primary_button.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/profile_edit_dialogs.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSaving = false;

  Future<void> _changeRegion(List<Region> regions, UserProfile? profile) async {
    final sel = await ProfileEditDialogs.pickRegion(
      context,
      regions: regions,
      profile: profile,
    );
    if (sel != null && sel != profile?.regionId) {
      setState(() => _isSaving = true);
      try {
        await ref
            .read(userProfileProvider.notifier)
            .updateProfile(regionId: sel);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Wilayah berhasil diperbarui.')),
          );
        }
      } on AppException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.message)));
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _editDisplayName(UserProfile? profile) async {
    final name = await ProfileEditDialogs.editDisplayName(
      context,
      profile: profile,
    );
    if (name != null &&
        name.trim().isNotEmpty &&
        name != profile?.displayName) {
      setState(() => _isSaving = true);
      try {
        await ref
            .read(userProfileProvider.notifier)
            .updateProfile(displayName: name);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nama berhasil diperbarui.')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final regionsAsync = ref.watch(regionsListProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(
        title: 'Profil Warga',
        showBackButton: context.canPop(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.base,
          AppSpacing.pagePadding,
          96,
        ),
        children: [
          AppCard(
            featured: true,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.navy, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.navy,
                        offset: Offset(0, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    (user?.email != null && user!.email!.isNotEmpty)
                        ? user.email![0].toUpperCase()
                        : 'W',
                    style: AppTextStyles.display.copyWith(
                      fontSize: 30,
                      color: AppColors.orange,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                profileAsync.when(
                  data: (p) => Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              p?.displayName ?? 'Warga Wero',
                              style: AppTextStyles.screenTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Ubah nama tampilan',
                            icon: const Icon(
                              WeroIcons.edit_outlined,
                              size: 18,
                              color: AppColors.navy,
                            ),
                            onPressed: () => _editDisplayName(p),
                          ),
                        ],
                      ),
                      Text(
                        user?.email ?? 'Belum masuk akun',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  loading: () => const AppFeedbackCard(
                    kind: AppFeedbackKind.loading,
                    title: 'Memuat profil',
                    message: 'Mengambil nama dan wilayah pantauan.',
                    compact: true,
                  ),
                  error: (_, _) => AppFeedbackCard(
                    kind: AppFeedbackKind.error,
                    title: 'Profil belum dapat dimuat',
                    message: 'Coba lagi untuk mengambil data akun.',
                    onRetry: () => ref.invalidate(userProfileProvider),
                    compact: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Wilayah Default Siaga', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Digunakan untuk menyaring kabar bencana serta laporan komunitas lokal.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          regionsAsync.when(
            data: (regions) {
              final p = profileAsync.asData?.value;
              final selectedName =
                  regions.where((r) => r.id == p?.regionId).firstOrNull?.name ??
                  p?.regionName ??
                  'Belum memilih wilayah';
              return AppCard(
                onTap: user != null ? () => _changeRegion(regions, p) : null,
                child: Row(
                  children: [
                    const WeroIconDisc(
                      icon: WeroIcons.place_outlined,
                      peach: true,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(selectedName, style: AppTextStyles.cardTitle),
                          const SizedBox(height: 2),
                          Text(
                            'Ketuk untuk mengganti kabupaten/kota',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    if (_isSaving)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(
                        WeroIcons.chevron_right_rounded,
                        color: AppColors.navy,
                      ),
                  ],
                ),
              );
            },
            loading: () => const AppFeedbackCard(
              kind: AppFeedbackKind.loading,
              title: 'Memuat wilayah',
              message: 'Mengambil daftar wilayah pantauan.',
              compact: true,
            ),
            error: (_, _) => AppFeedbackCard(
              kind: AppFeedbackKind.error,
              title: 'Wilayah belum dapat dimuat',
              message: 'Periksa koneksi lalu coba lagi.',
              onRetry: () => ref.invalidate(regionsListProvider),
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Keselamatan Keluarga', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Kelola kontak darurat keluarga dan nomor layanan darurat resmi.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () => context.push(AppRoutes.family),
            child: Row(
              children: [
                const WeroIconDisc(
                  icon: WeroIcons.family_restroom_rounded,
                  peach: false,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kerabat Siaga', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text(
                        'Kontak darurat keluarga & hotline resmi',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  WeroIcons.chevron_right_rounded,
                  color: AppColors.navy,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (user == null)
            AtlasPrimaryButton(
              label: 'Masuk / Daftar Akun',
              onPressed: () => context.push('/login'),
            )
          else
            WeroSecondaryButton(
              label: 'Keluar dari Akun',
              icon: WeroIcons.logout_rounded,
              onPressed: () async {
                await ref.read(authServiceProvider).signOut();
                ref.invalidate(userProfileProvider);
              },
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AtlasTab.profile,
      ),
    );
  }
}
