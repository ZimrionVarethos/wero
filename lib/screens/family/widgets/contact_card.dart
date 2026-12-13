import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/emergency_contact.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onEdit,
    required this.onDelete,
    this.onCall,
    this.onWhatsApp,
  });
  final EmergencyContact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.peach,
              foregroundColor: AppColors.navy,
              child: const Icon(WeroIcons.person_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: AppTextStyles.cardTitle),
                  Text(contact.relationship, style: AppTextStyles.caption),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Kelola ${contact.name}',
              onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah kontak')),
                PopupMenuItem(value: 'delete', child: Text('Hapus kontak')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SelectableText(contact.phoneNumber, style: AppTextStyles.body),
        const SizedBox(height: 8),
        if (contact.isTrusted)
          Text(
            'Kontak prioritas',
            style: AppTextStyles.badge.copyWith(color: AppColors.orange),
          ),
        const SizedBox(height: 6),
        Text(
          'Nomor tersimpan; kondisi kerabat tidak dipantau otomatis.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: onCall,
              icon: const Icon(WeroIcons.call_outlined, size: 18),
              label: const Text('Telepon'),
            ),
            OutlinedButton.icon(
              onPressed: onWhatsApp,
              icon: const Icon(WeroIcons.chat_bubble_outline, size: 18),
              label: const Text('WhatsApp'),
            ),
          ],
        ),
        if (onWhatsApp == null)
          Text(
            'Perbarui nomor agar dapat dihubungi.',
            style: AppTextStyles.caption,
          ),
      ],
    ),
  );
}
