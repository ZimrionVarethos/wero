import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/family_providers.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../models/family_checkin.dart';
import '../../../services/location_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import 'checkin_status_selector.dart';

class CheckinActionSheet extends ConsumerStatefulWidget {
  const CheckinActionSheet({super.key});

  static Future<FamilyCheckin?> show(BuildContext context) =>
      showModalBottomSheet<FamilyCheckin>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const CheckinActionSheet(),
      );

  @override
  ConsumerState<CheckinActionSheet> createState() => _CheckinActionSheetState();
}

class _CheckinActionSheetState extends ConsumerState<CheckinActionSheet> {
  final _noteController = TextEditingController();
  final _requestId = const Uuid().v4();
  String _selectedStatus = 'SAFE';
  bool _attachLocation = false;
  bool _loading = false;
  bool _pending = false;
  String? _owner;
  String? _name;
  String? _note;
  double? _lat;
  double? _lng;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final user = ref.read(currentUserProvider);
    if (user == null || (_owner != null && user.id != _owner)) {
      setState(() => _error = 'Masuk kembali sebelum menyimpan check-in.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!_pending) {
        _owner = user.id;
        _name =
            ref.read(userProfileProvider).asData?.value?.displayName ?? 'Saya';
        _note = _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim();
        if (_attachLocation) {
          try {
            final position = await const LocationService()
                .determinePosition()
                .timeout(const Duration(seconds: 15));
            _lat = position.latitude;
            _lng = position.longitude;
          } catch (_) {
            if (mounted) {
              setState(
                () => _error = 'Lokasi belum diperoleh. Izinkan akses lokasi atau matikan pilihan lokasi sebelum melanjutkan.',
              );
            }
            return;
          }
        }
        _pending = true;
      }
      final saved = await ref
          .read(familyServiceProvider)
          .submitCheckin(
            requestId: _requestId,
            userId: _owner!,
            userName: _name!,
            status: _selectedStatus,
            note: _note,
            latitude: _lat,
            longitude: _lng,
          );
      ref.invalidate(familyCheckinsProvider);
      if (mounted && ref.read(currentUserProvider)?.id == _owner) {
        Navigator.pop(context, saved);
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException ? error.message : 'Check-in belum terkonfirmasi tersimpan. Coba lagi atau periksa riwayat.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(WeroIcons.edit_note_rounded, color: AppColors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Catat kondisi saya',
                    style: AppTextStyles.screenTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup formulir',
                  onPressed: _loading ? null : () => Navigator.pop(context),
                  icon: const Icon(WeroIcons.close),
                ),
              ],
            ),
            Text(
              'Simpan kondisi pribadi terlebih dahulu. Setelah tersimpan, Anda bisa memilih pesan dan kerabat untuk berbagi.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: 18),
            CheckinStatusSelector(
              selectedStatus: _selectedStatus,
              onChanged: _loading || _pending
                  ? null
                  : (value) => setState(() => _selectedStatus = value),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _noteController,
              enabled: !_loading && !_pending,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan pribadi (opsional)',
                hintText: 'Misalnya: bersama keluarga di titik kumpul.',
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _attachLocation,
              title: const Text('Simpan lokasi saat check-in'),
              subtitle: const Text(
                'Opsional. Lokasi tidak otomatis dimasukkan ke pesan WhatsApp.',
              ),
              onChanged: _loading || _pending
                  ? null
                  : (value) => setState(() => _attachLocation = value),
            ),
            if (_selectedStatus == 'NEED_HELP')
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Check-in ini bukan permintaan SOS. Gunakan fitur SOS atau hubungi layanan darurat bila membutuhkan pertolongan.',
                  style: AppTextStyles.bodySecondary,
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: AppTextStyles.body.copyWith(color: AppColors.awas),
                  ),
                ),
              ),
            if (_pending && !_loading)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Percobaan ulang memakai catatan yang sama agar tidak membuat duplikat. Anda juga dapat menutup formulir dan memeriksa riwayat.',
                  style: AppTextStyles.caption,
                ),
              ),
            FilledButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(WeroIcons.check_rounded),
              label: Text(
                _loading
                    ? 'Menyimpan…'
                    : _pending
                    ? 'Coba simpan lagi'
                    : 'Simpan dan pratinjau pesan',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check-in tidak mengirim pesan otomatis dan tidak mengubah status SOS.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}
