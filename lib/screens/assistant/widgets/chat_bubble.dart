import 'package:flutter/material.dart';

import '../../../models/chat_message.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/cards/app_card.dart';
import 'chat_action_pills.dart';
import 'chat_markdown.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * .82,
          ),
          margin: const EdgeInsets.fromLTRB(48, 0, AppSpacing.pagePadding, 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: AtlasSurfaces.card(
            color: AppColors.peach,
            featured: true,
          ),
          child: Text(
            message.text,
            style: AppTextStyles.body.copyWith(fontSize: 14.5),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        20,
      ),
      child: AppCard(
        featured: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.navy),
                  ),
                  child: Image.asset(
                    'assets/images/atlas/tera-head.png',
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tera · Asisten Wero',
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Text(
                          message.isOfflineFallback
                              ? 'Panduan tersimpan'
                              : 'Jawaban daring',
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28, color: AppColors.line),
            ChatMarkdown(data: message.text),
            if (message.suggestedActions.isNotEmpty) ...[
              const SizedBox(height: 14),
              ChatActionPills(actions: message.suggestedActions),
            ],
          ],
        ),
      ),
    );
  }
}
