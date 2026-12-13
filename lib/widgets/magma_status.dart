import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../models/magma_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

const magmaCredit = 'MAGMA Indonesia, PVMBG';
const magmaDisclaimer = 'Wero bukan kanal peringatan resmi PVMBG.';

class MagmaTimestamp extends StatelessWidget {
  const MagmaTimestamp({super.key, required this.data});
  final MagmaData data;
  @override
  Widget build(BuildContext context) {
    final date = data.fetchedAt.toUtc().add(const Duration(hours: 7));
    final time =
        '${date.day}/${date.month}/${date.year} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} WIB';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            data.stale || data.offline
                ? WeroIcons.cloud_off_outlined
                : WeroIcons.schedule_rounded,
            size: 17,
            color: AppColors.mutedText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${data.offline ? 'Offline · ' : ''}${data.stale ? 'Data tersimpan; pembaruan belum terkonfirmasi' : 'Salinan sinkronisasi MAGMA'}\n$time',
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class MagmaActivityLabel extends StatelessWidget {
  const MagmaActivityLabel({
    super.key,
    required this.label,
    required this.level,
  });
  final String label;
  final int level;
  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      4 => AppColors.awas,
      3 => AppColors.siaga,
      2 => const Color(0xFF8D6500),
      _ => AppColors.aman,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: color)),
    );
  }
}
