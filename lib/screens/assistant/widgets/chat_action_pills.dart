import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/chat_message.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/phone_launcher.dart';

class ChatActionPills extends StatelessWidget {
  const ChatActionPills({super.key, required this.actions});

  final List<ChatAction> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: actions.map((action) {
        return OutlinedButton.icon(
          onPressed: () => _handleAction(context, action),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 44),
            backgroundColor: AppColors.peach,
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.navy),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          ),
          icon: Icon(
            action.phoneNumber != null
                ? Icons.phone_outlined
                : Icons.arrow_outward_rounded,
            size: 16,
            color: AppColors.orange,
          ),
          label: Text(
            action.label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  void _handleAction(BuildContext context, ChatAction action) {
    if (action.route != null) {
      context.push(action.route!, extra: action.routeExtra);
    } else if (action.phoneNumber != null) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Panggilan Darurat'),
          content: Text('Hubungi nomor resmi ${action.phoneNumber}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                PhoneLauncher.launchPhone(
                  context,
                  action.phoneNumber!,
                  label: 'Layanan Darurat',
                );
              },
              child: const Text('Panggil'),
            ),
          ],
        ),
      );
    }
  }
}
