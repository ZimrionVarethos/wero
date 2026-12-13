import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../core/providers/family_providers.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../models/emergency_contact.dart';
import '../../../models/family_checkin.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/family_sharing.dart';
import '../../../widgets/cards/app_card.dart';

class CheckinShareSheet extends ConsumerStatefulWidget {
  const CheckinShareSheet({super.key, required this.checkin});
  final FamilyCheckin checkin;

  static Future<void> show(BuildContext context, FamilyCheckin checkin) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => CheckinShareSheet(checkin: checkin),
      );

  @override
  ConsumerState<CheckinShareSheet> createState() => _CheckinShareSheetState();
}

class _CheckinShareSheetState extends ConsumerState<CheckinShareSheet> {
  bool _includeNote = false;
  bool _includeLocation = false;
  bool _opening = false;
  String? _selectedId;
  String? _feedback;

  bool get _isOwner =>
      ref.read(currentUserProvider)?.id == widget.checkin.userId;
  String get _message => familyShareMessage(
    widget.checkin,
    includeNote: _includeNote,
    includeLocation: _includeLocation,
  );

  Future<void> _openWhatsApp(EmergencyContact contact) async {
    if (!_isOwner || contact.userId != widget.checkin.userId || _opening) {
      return;
    }
    setState(() {
      _opening = true;
      _feedback = null;
    });
    try {
      final opened = await ref.read(familyLinkLauncherProvider)(
        familyWhatsAppUri(contact.phoneNumber, _message),
      );
      if (!mounted || !_isOwner) return;
      setState(
        () => _feedback = opened
            ? 'WhatsApp dibuka. Periksa penerima dan tekan Kirim di WhatsApp. Wero tidak dapat memastikan pesan sudah terkirim.'
            : 'WhatsApp belum dapat dibuka. Gunakan Salin pesan untuk membagikan sendiri.',
      );
    } catch (_) {
      if (mounted && _isOwner) {
        setState(
          () => _feedback = 'WhatsApp belum dapat dibuka. Gunakan Salin pesan untuk membagikan sendiri.',
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(currentUserProvider)?.id;
    if (owner == null || owner != widget.checkin.userId) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Masuk kembali untuk membuka kabar pribadi Anda.'),
      );
    }
    final contacts = ref.watch(emergencyContactsProvider);
    final entries =
        (contacts.asData?.value.items ?? <EmergencyContact>[])
            .where((contact) => contact.userId == owner)
            .toList()
          ..sort(
            (a, b) => a.isTrusted == b.isTrusted
                ? a.name.compareTo(b.name)
                : a.isTrusted
                ? -1
                : 1,
          );
    final selected = entries
        .where(
          (contact) =>
              contact.id == _selectedId &&
              normalizeFamilyPhone(contact.phoneNumber) != null,
        )
        .firstOrNull;
    return FractionallySizedBox(
      heightFactor: .92,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          children: [
            Row(
              children: [
                const Icon(
                  WeroIcons.mark_chat_unread_outlined,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Bagikan kabar pribadi',
                    style: AppTextStyles.screenTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pratinjau',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(WeroIcons.close),
                ),
              ],
            ),
            Text(
              'Check-in tersimpan di akun Anda. Pilih isi pesan dan satu penerima; belum ada pesan yang dikirim otomatis.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: 18),
            AppCard(
              featured: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pratinjau pesan', style: AppTextStyles.cardTitle),
                  const SizedBox(height: 10),
                  SelectableText(
                    _message,
                    key: const Key('family-message-preview'),
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
            if (widget.checkin.note?.trim().isNotEmpty ?? false)
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sertakan catatan'),
                subtitle: const Text(
                  'Catatan mungkin berisi informasi pribadi. Periksa pratinjau.',
                ),
                value: _includeNote,
                onChanged: _opening
                    ? null
                    : (value) => setState(() => _includeNote = value),
              ),
            if (hasFamilyCoordinates(widget.checkin))
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sertakan lokasi saat check-in'),
                subtitle: const Text(
                  'Menambahkan tautan koordinat ke pesan. Ini bukan lokasi langsung.',
                ),
                value: _includeLocation,
                onChanged: _opening
                    ? null
                    : (value) => setState(() => _includeLocation = value),
              ),
            const SizedBox(height: 18),
            Text('Pilih kerabat', style: AppTextStyles.cardTitle),
            const SizedBox(height: 8),
            if (contacts.isLoading) const LinearProgressIndicator(),
            if (contacts.hasError) ...[
              const Text(
                'Daftar kontak belum dapat dimuat. Anda tetap bisa menyalin pesan.',
              ),
              TextButton(
                onPressed: () => ref.invalidate(emergencyContactsProvider),
                child: const Text('Coba muat kontak'),
              ),
            ],
            if (contacts.asData?.value.fromCache ?? false)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'Memakai kontak tersimpan. Periksa kembali nomor penerima.',
                ),
              ),
            if (contacts.hasValue && entries.isEmpty)
              const Text(
                'Belum ada kontak. Tambahkan melalui tab Kontak, atau salin pesan untuk dibagikan sendiri.',
              ),
            if (entries.isNotEmpty)
              DropdownButtonFormField<String>(
                key: ValueKey(
                  entries
                      .map((contact) => '${contact.id}:${contact.phoneNumber}')
                      .join(','),
                ),
                initialValue: selected?.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Penerima WhatsApp',
                ),
                items: entries
                    .map(
                      (contact) => DropdownMenuItem(
                        value: contact.id,
                        enabled:
                            normalizeFamilyPhone(contact.phoneNumber) != null,
                        child: Text(
                          '${contact.name} · ${contact.phoneNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _opening
                    ? null
                    : (value) => setState(() {
                        _selectedId = value;
                        _feedback = null;
                      }),
              ),
            if (selected != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Tujuan: ${selected.name}\n${normalizeFamilyPhone(selected.phoneNumber)}',
                  style: AppTextStyles.body,
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: selected == null || _opening
                  ? null
                  : () => _openWhatsApp(selected),
              icon: const Icon(WeroIcons.open_in_new),
              label: Text(_opening ? 'Membuka WhatsApp…' : 'Buka WhatsApp'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _opening
                  ? null
                  : () async {
                      if (!_isOwner) return;
                      try {
                        await Clipboard.setData(ClipboardData(text: _message));
                        if (mounted && _isOwner) {
                          setState(
                            () => _feedback = 'Pesan disalin. Pilih penerima dan kirim sendiri melalui aplikasi pesan.',
                          );
                        }
                      } catch (_) {
                        if (mounted && _isOwner) {
                          setState(
                            () => _feedback = 'Pesan belum dapat disalin. Pilih teks pada pratinjau untuk menyalin manual.',
                          );
                        }
                      }
                    },
              icon: const Icon(WeroIcons.copy_outlined),
              label: const Text('Salin pesan'),
            ),
            if (_feedback != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Semantics(
                  liveRegion: true,
                  child: Text(_feedback!, style: AppTextStyles.bodySecondary),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Berbagi kabar tidak mengirim SOS dan tidak menutup permintaan bantuan yang sedang aktif.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}
