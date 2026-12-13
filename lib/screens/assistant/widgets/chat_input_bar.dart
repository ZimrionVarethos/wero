import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.isGenerating,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool isGenerating;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.pagePadding,
      8,
      AppSpacing.pagePadding,
      14,
    ),
    child: Container(
      decoration: AtlasSurfaces.card(featured: true, radius: 24),
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !isGenerating,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              style: AppTextStyles.body.copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Tulis pertanyaanmu…',
                hintStyle: AppTextStyles.caption,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: IconButton.filled(
              tooltip: 'Kirim pesan',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: AppColors.onHero,
                disabledBackgroundColor: AppColors.line,
                minimumSize: const Size(44, 44),
              ),
              onPressed: isGenerating ? null : onSend,
              icon: const Icon(Icons.arrow_upward_rounded, size: 21),
            ),
          ),
        ],
      ),
    ),
  );
}
