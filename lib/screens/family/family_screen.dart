import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/providers/family_providers.dart';
import '../../models/emergency_contact.dart';
import '../../models/family_checkin.dart';
import '../../models/family_snapshot.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/family_sharing.dart';
import '../../utils/phone_launcher.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/add_contact_dialog.dart';
import 'widgets/checkin_action_sheet.dart';
import 'widgets/checkin_share_sheet.dart';
import 'widgets/contact_card.dart';
import 'widgets/family_checkin_card.dart';
import 'widgets/family_hotlines_tab.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});
  static const routeName = '/family';
  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this)..addListener(_tabChanged);
  }

  void _tabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabs.removeListener(_tabChanged);
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _createCheckin() async {
    final saved = await CheckinActionSheet.show(context);
    if (!mounted) return;
    ref.invalidate(familyCheckinsProvider);
    if (saved != null) await CheckinShareSheet.show(context, saved);
  }

  Widget _failure(VoidCallback retry) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      AppFeedbackCard(
        kind: AppFeedbackKind.error,
        title: 'Data pribadi belum dapat dimuat',
        message: 'Periksa koneksi dan sesi login Anda, lalu coba lagi.',
        onRetry: retry,
      ),
    ],
  );

  Widget _cacheNotice<T>(FamilySnapshot<T> data) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AppCard(
      backgroundColor: AppColors.peach,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Salinan tersimpan', style: AppTextStyles.cardTitle),
          const SizedBox(height: 6),
          Text(
            'Pembaruan server belum berhasil. ${data.syncedAt == null ? '' : 'Sinkron terakhir: ${formatFamilyTime(data.syncedAt!)}.'} Periksa kembali nomor penerima sebelum berbagi.',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(emergencyContactsProvider);
    final checkins = ref.watch(familyCheckinsProvider);
    return AtlasScaffold(
      appBar: AppHeader(
        title: 'Kerabat Siaga',
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Kontak'),
            Tab(text: 'Check-in'),
            Tab(text: 'Hotline'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          contacts.when(
            data: _contacts,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                _failure(() => ref.invalidate(emergencyContactsProvider)),
          ),
          checkins.when(
            data: _checkins,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                _failure(() => ref.invalidate(familyCheckinsProvider)),
          ),
          FamilyHotlinesTab(
            onCallHotline: (phone) => PhoneLauncher.launchPhone(
              context,
              phone,
              label: 'Hotline Darurat',
            ),
          ),
        ],
      ),
      floatingActionButton: _tabs.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => AddContactDialog.show(context),
              backgroundColor: AppColors.navy,
              icon: const Icon(WeroIcons.person_add_outlined, color: Colors.white),
              label: const Text(
                'Tambah kerabat',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }

  Widget _contacts(FamilySnapshot<EmergencyContact> data) {
    final sorted = [...data.items]
      ..sort(
        (a, b) => a.isTrusted == b.isTrusted
            ? a.name.compareTo(b.name)
            : a.isTrusted
            ? -1
            : 1,
      );
    return RefreshIndicator(
      onRefresh: () async {
        await ref.refresh(emergencyContactsProvider.future).then((_) {});
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          AppCard(
            featured: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tetap dekat, berbagi dengan sadar.',
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: 10),
                Text(
                  'Simpan nomor keluarga dan kerabat. Kontak prioritas membantu memilih penerima; tidak memberi akses otomatis ke lokasi, check-in, atau SOS Anda.',
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (data.fromCache) _cacheNotice(data),
          if (sorted.isEmpty)
            const AppFeedbackCard(
              kind: AppFeedbackKind.empty,
              title: 'Mulai dari satu kerabat',
              message: 'Tambahkan nomor yang bisa dihubungi. Anda tetap memilih penerima setiap kali berbagi kabar.',
            ),
          for (final contact in sorted)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ContactCard(
                contact: contact,
                onEdit: () =>
                    AddContactDialog.show(context, contactToEdit: contact),
                onDelete: () => _delete(contact),
                onCall: normalizeFamilyPhone(contact.phoneNumber) == null
                    ? null
                    : () => PhoneLauncher.launchPhone(
                        context,
                        normalizeFamilyPhone(contact.phoneNumber)!,
                        label: contact.name,
                      ),
                onWhatsApp: normalizeFamilyPhone(contact.phoneNumber) == null
                    ? null
                    : () async {
                        try {
                          final uri = Uri.https(
                            'wa.me',
                            '/${normalizeFamilyPhone(contact.phoneNumber)!.substring(1)}',
                          );
                          final opened = await ref.read(
                            familyLinkLauncherProvider,
                          )(uri);
                          if (!opened && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'WhatsApp belum dapat dibuka. Coba hubungi nomor melalui telepon.',
                                ),
                              ),
                            );
                          }
                        } catch (_) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('WhatsApp belum dapat dibuka.'),
                              ),
                            );
                          }
                        }
                      },
              ),
            ),
        ],
      ),
    );
  }

  Widget _checkins(FamilySnapshot<FamilyCheckin> data) => RefreshIndicator(
    onRefresh: () async {
      await ref.refresh(familyCheckinsProvider.future).then((_) {});
    },
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        AppCard(
          featured: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Catat dulu. Pilih siapa yang tahu.',
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 10),
              Text(
                'Check-in disimpan pribadi. Setelah tersimpan, pratinjau pesan, pilih kerabat, lalu kirim sendiri di WhatsApp.',
                style: AppTextStyles.bodySecondary,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _createCheckin,
                icon: const Icon(WeroIcons.edit_note_rounded),
                label: const Text('Catat kondisi saya'),
              ),
              const SizedBox(height: 10),
              Text(
                'Check-in tidak mengirim atau menutup SOS.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (data.fromCache) _cacheNotice(data),
        Text('Riwayat check-in saya', style: AppTextStyles.screenTitle),
        const SizedBox(height: 12),
        if (data.items.isEmpty)
          const AppFeedbackCard(
            kind: AppFeedbackKind.empty,
            title: 'Belum ada catatan kondisi',
            message: 'Catatan yang sudah dikonfirmasi server akan muncul di sini. Tidak ada pesan yang dikirim otomatis.',
          ),
        for (final item in data.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: FamilyCheckinCard(
              checkin: item,
              onShare: () => CheckinShareSheet.show(context, item),
            ),
          ),
      ],
    ),
  );

  Future<void> _delete(EmergencyContact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus kontak kerabat?'),
        content: Text('${contact.name} akan dihapus dari daftar pribadi Anda.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(familyServiceProvider).deleteContact(contact.id);
      ref.invalidate(emergencyContactsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kontak dihapus dari akun Anda.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is AppException
                  ? error.message
                  : 'Penghapusan kontak belum terkonfirmasi.',
            ),
          ),
        );
      }
    }
  }
}
