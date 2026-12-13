import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/chat_message.dart';
import '../../services/ai_assistant_service.dart';
import 'supabase_providers.dart';

final aiAssistantServiceProvider = Provider<AiAssistantService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AiAssistantService(client);
});

class AiChatState {
  const AiChatState({
    required this.messages,
    this.isGenerating = false,
    this.isOfflineMode = true,
  });

  final List<ChatMessage> messages;
  final bool isGenerating;
  final bool isOfflineMode;

  AiChatState copyWith({
    List<ChatMessage>? messages,
    bool? isGenerating,
    bool? isOfflineMode,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isGenerating: isGenerating ?? this.isGenerating,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
    );
  }
}

class AiChatNotifier extends Notifier<AiChatState> {
  @override
  AiChatState build() {
    return AiChatState(messages: [_initialGreetingMessage()]);
  }

  AiAssistantService get _service => ref.read(aiAssistantServiceProvider);

  static ChatMessage _initialGreetingMessage() {
    return ChatMessage(
      id: 'init_welcome',
      role: ChatRole.assistant,
      text:
          'Halo! Saya **Tera, asisten siaga Wero**.\n\n'
          'Saya membantu menemukan panduan kesiapsiagaan dan fitur bantuan. Panduan tersimpan tetap bisa dibaca saat koneksi terputus.\n\n'
          'Untuk kondisi darurat, ikuti arahan petugas dan sumber resmi. Mau mulai dari mana?',
      timestamp: DateTime.now(),
      isOfflineFallback: true,
      suggestedActions: const [
        ChatAction(label: 'Gempa Bumi', route: '/guides'),
        ChatAction(label: 'Nomor Darurat', phoneNumber: '112'),
        ChatAction(label: 'Peta Evakuasi', route: '/evacuation'),
      ],
    );
  }

  Future<void> sendMessage(String text) async {
    final query = text.trim();
    if (query.isEmpty || state.isGenerating) return;

    final userMsg = ChatMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      role: ChatRole.user,
      text: query,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isGenerating: true,
    );

    try {
      final response = await _service.generateResponse(
        query,
        previousMessages: state.messages,
      );

      state = state.copyWith(
        messages: [...state.messages, response],
        isGenerating: false,
      );
    } catch (_) {
      final errorMsg = ChatMessage(
        id: 'err_${DateTime.now().millisecondsSinceEpoch}',
        role: ChatRole.assistant,
        text: 'Mohon maaf, terjadi kendala saat memproses jawaban. Silakan buka menu Panduan Bencana secara langsung.',
        timestamp: DateTime.now(),
        isOfflineFallback: true,
        suggestedActions: const [
          ChatAction(label: 'Buka Panduan Darurat', route: '/guides'),
        ],
      );

      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isGenerating: false,
      );
    }
  }

  void clearChat() {
    state = AiChatState(messages: [_initialGreetingMessage()]);
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);
