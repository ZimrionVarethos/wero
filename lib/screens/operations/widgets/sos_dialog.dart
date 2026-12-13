import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/providers/operations_providers.dart';
import '../../../services/location_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/wero_dialog.dart';

class SosConfirmationDialog extends ConsumerStatefulWidget {
  const SosConfirmationDialog({super.key});

  @override
  ConsumerState<SosConfirmationDialog> createState() =>
      _SosConfirmationDialogState();
}

class _SosConfirmationDialogState extends ConsumerState<SosConfirmationDialog> {
  static const _needs = [
    'Kendaraan aksesibel',
    'Pendamping evakuasi',
    'Transportasi keluarga',
  ];

  final _landmark = TextEditingController();
  String? _need;
  String? _message;
  bool _sending = false;

  @override
  void dispose() {
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final landmark = _landmark.text.trim();
    final need = _need;
    setState(() {
      _sending = true;
      _message = null;
    });

    final notifier = ref.read(activeSosProvider.notifier);
    var locating = true;
    try {
      final position = await const LocationService().determineGpsPosition();
      locating = false;
      if (!mounted) return;
      final note = [
        if (landmark.isNotEmpty) 'Patokan penjemputan: $landmark',
        if (need != null) 'Jenis bantuan: $need',
      ].join('\n');
      await notifier.triggerSos(
        mode: 'PRIVATE',
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyM: position.accuracy,
        note: note.isEmpty ? null : note,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _message = locating
            ? 'SOS belum terkirim. Aktifkan dan izinkan lokasi, lalu coba lagi.'
            : switch (error) {
                AppAuthException() =>
                  'SOS belum terkirim. Masuk ke akun Wero, lalu coba lagi.',
                NetworkException(:final message) => message,
                ServerException(:final message) => message,
                _ => 'SOS belum terkonfirmasi. Coba lagi.',
              };
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_sending,
    child: WeroDialog(
      title: 'Konfirmasi SOS',
      icon: Icons.warning_amber_rounded,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wero akan memakai lokasi perangkat saat SOS dikirim.',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 20),
          Text('Patokan penjemputan (opsional)', style: AppTextStyles.label),
          const SizedBox(height: 8),
          TextField(
            controller: _landmark,
            enabled: !_sending,
            maxLength: 120,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Misalnya di depan balai dusun',
            ),
          ),
          const SizedBox(height: 12),
          Text('Jenis bantuan (opsional)', style: AppTextStyles.label),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: '',
            items: [
              const DropdownMenuItem(value: '', child: Text('Lewati')),
              for (final need in _needs)
                DropdownMenuItem(value: need, child: Text(need)),
            ],
            onChanged: _sending
                ? null
                : (value) => setState(() => _need = value == '' ? null : value),
          ),
          if (_message case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.awas),
                ),
              ),
            ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _sending ? null : _send,
          style: FilledButton.styleFrom(backgroundColor: AppColors.awas),
          icon: const Icon(Icons.warning_amber_rounded, size: 18),
          label: Text(_sending ? 'Memproses…' : 'Kirim SOS'),
        ),
      ],
    ),
  );
}
