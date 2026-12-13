import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/ai_assistant_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/suggested_prompts.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      } else {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _sendMessage([String? text]) {
    final query = text ?? _inputController.text;
    if (query.trim().isEmpty || ref.read(aiChatProvider).isGenerating) return;
    _inputController.clear();
    ref.read(aiChatProvider.notifier).sendMessage(query);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiChatProvider);
    ref.listen(aiChatProvider, (previous, next) => _scrollToBottom());
    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(showBackButton: Navigator.canPop(context)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                itemCount:
                    state.messages.length + 2 + (state.isGenerating ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == 0) return _buildIntroduction();
                  final messageIndex = index - 1;
                  if (messageIndex < state.messages.length) {
                    return ChatBubble(message: state.messages[messageIndex]);
                  }
                  if (state.isGenerating &&
                      messageIndex == state.messages.length) {
                    return _buildTypingIndicator();
                  }
                  return SuggestedPrompts(
                    disabled: state.isGenerating,
                    onSelectPrompt: _sendMessage,
                  );
                },
              ),
            ),
            ChatInputBar(
              controller: _inputController,
              isGenerating: state.isGenerating,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }

  Widget _buildIntroduction() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.pagePadding,
      0,
      AppSpacing.pagePadding,
      16,
    ),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const WeroIconDisc(icon: Icons.chat_bubble_outline_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ruang tanya siaga',
                  style: AppTextStyles.sectionTitle,
                ),
              ),
              IconButton(
                tooltip: 'Mulai ulang percakapan',
                onPressed: () => ref.read(aiChatProvider.notifier).clearChat(),
                icon: const Icon(
                  Icons.restart_alt_rounded,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Panduan edukasi dan navigasi bantuan. Untuk kondisi terkini, lihat sumber resmi dan arahan petugas.',
            style: AppTextStyles.caption.copyWith(height: 1.6),
          ),
        ],
      ),
    ),
  );

  Widget _buildTypingIndicator() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.pagePadding,
      0,
      AppSpacing.pagePadding,
      16,
    ),
    child: AppCard(
      child: Row(
        children: [
          const WeroIconDisc(
            icon: Icons.more_horiz_rounded,
            size: 34,
            iconSize: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tera sedang menyiapkan jawaban…',
              style: AppTextStyles.caption,
            ),
          ),
          const SizedBox(width: 10),
          if (MediaQuery.disableAnimationsOf(context))
            const Icon(
              Icons.hourglass_top_rounded,
              size: 16,
              color: AppColors.orange,
            )
          else
            const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.orange,
              ),
            ),
        ],
      ),
    ),
  );
}
