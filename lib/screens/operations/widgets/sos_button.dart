import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/operations_providers.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../routing/app_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/sos_manage_sheet.dart';
import '../../../widgets/wero_dialog.dart';
import 'sos_dialog.dart';

class SosButton extends ConsumerWidget {
  const SosButton({super.key, this.compact = false});

  final bool compact;

  static Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Masuk akun warga untuk mengirim permintaan SOS ke posko.',
          ),
        ),
      );
      context.push(AppRoutes.login);
      return;
    }

    final sent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const SosConfirmationDialog(),
    );
    if (sent == true && context.mounted) await _showStatus(context, ref);
  }

  static Future<void> _showStatus(BuildContext context, WidgetRef ref) async {
    final startNew = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Consumer(
        builder: (context, ref, _) {
          final sos = ref.watch(activeSosProvider).asData?.value;
          return WeroDialog(
            title: 'Bantuan saya',
            icon: Icons.health_and_safety_outlined,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Status terakhir dari server'),
                Text(sos?.residentStatus ?? 'Status belum tersedia'),
                if (sos?.note case final note?)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(note),
                  ),
              ],
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
              if (sos?.isActive == true)
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Kelola SOS'),
                ),
              if (sos?.isActive == false)
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Buat SOS baru'),
                ),
            ],
          );
        },
      ),
    );
    if (!context.mounted) return;
    if (startNew == true) {
      await _confirm(context, ref);
    } else if (startNew == false) {
      final sos = ref.read(activeSosProvider).asData?.value;
      if (sos != null && sos.isActive) await SosManageSheet.show(context, sos);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(activeSosProvider);
    final sos = status.asData?.value;
    final color = sos != null ? AppColors.navy : AppColors.surface;

    if (compact) {
      return IconButton(
        visualDensity: VisualDensity.standard,
        tooltip: sos == null
            ? 'SOS · Bantuan darurat'
            : 'SOS · Lihat status bantuan',
        icon: const Icon(
          Icons.warning_rounded,
          color: AppColors.awas,
          size: 24,
        ),
        onPressed: sos != null
            ? () => _showStatus(context, ref)
            : () => _confirm(context, ref),
      );
    }

    return Material(
      color: sos != null ? AppColors.surface : AppColors.awas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: sos != null ? AppColors.navy : AppColors.awas,
          width: sos != null ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: sos != null
            ? () => _showStatus(context, ref)
            : () => _confirm(context, ref),
        leading: Icon(Icons.warning_amber_rounded, color: color),
        title: Text(
          sos != null ? 'Lihat status bantuan' : 'SOS · Butuh bantuan darurat',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        subtitle: sos != null ? Text(sos.residentStatus) : null,
        trailing: Icon(Icons.chevron_right_rounded, color: color),
      ),
    );
  }
}
