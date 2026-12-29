import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/data/models/message.dart';
import 'package:monika/data/services/llm_service.dart';

class AiReply {
  final String sender;
  final String text;

  const AiReply({required this.sender, required this.text});
}

class ConversationEngine {
  final LlmService _llm = LlmService();

  Future<List<AiReply>> respond({
    required List<Message> history,
    required int elapsedSeconds,
    required String langCode,
  }) async {
    final lastUser = history.lastWhere(
      (m) => m.sender == AppStrings.senderUser,
      orElse: () => Message.create(
        sender: AppStrings.senderUser,
        text: '',
      ),
    );

    final recent = history.length > 12
        ? history.sublist(history.length - 12)
        : history;

    final llmHistory = recent.map((m) {
      final role = m.sender == AppStrings.senderUser ? 'user' : 'assistant';
      final prefix =
          m.sender == AppStrings.senderMonika ? 'Monika: ' : '';
      return {'role': role, 'content': '$prefix${m.text}'};
    }).toList();

    final result = await _llm.getReply(
      history: llmHistory,
      elapsedSeconds: elapsedSeconds,
      langCode: langCode,
    );

    if (result != null) {
      return [
        AiReply(sender: AppStrings.senderMonika, text: result.monika),
      ];
    }

    // Offline fallback — single Monika
    final text = lastUser.text;
    final intent = _detectIntent(text);
    final phase = _phaseFor(elapsedSeconds);

    return [
      AiReply(
        sender: AppStrings.senderMonika,
        text: _replyFor(phase: phase, intent: intent),
      ),
    ];
  }

  int _phaseFor(int s) {
    if (s < 5 * 60) return 1;
    if (s < 10 * 60) return 2;
    if (s < 15 * 60) return 3;
    if (s < 18 * 60) return 4;
    return 5;
  }

  String _detectIntent(String raw) {
    final t = raw.trim().toLowerCase();
    if (t.isEmpty) return 'silent';
    bool hasAny(List<String> words) => words.any((w) => t.contains(w));

    if (hasAny(['কান্দ', 'কন্দ', 'cry'])) return 'cry';
    if (hasAny(['খং', 'ৰাগ', 'angry'])) return 'angry';
    if (hasAny(['ধন্যবাদ', 'thank'])) return 'thanks';
    if (hasAny(['সহায়', 'help', 'support'])) return 'help';
    if (hasAny(['আনন্দ', 'সুখ', 'happy', 'joy', 'good'])) return 'happy';
    if (hasAny(['দুখ', 'কষ্ট', 'একাকী', 'sad', 'pain', 'lonely'])) {
      return 'sad';
    }
    if (t.length <= 3 || hasAny(['নাই', 'ঠিক', 'ok', 'hmm'])) {
      return 'silent';
    }
    return 'neutral';
  }

  String _replyFor({required int phase, required String intent}) {
    if (phase == 1) {
      if (intent == 'cry' || intent == 'sad') {
        return 'I understand. You are not carrying this pain alone.';
      }
      if (intent == 'angry') {
        return 'Your anger is natural. You can share what you feel.';
      }
      if (intent == 'silent') {
        return 'No worries. I can wait.';
      }
      return 'How are you feeling today? You can share a little.';
    }
    if (phase == 2) {
      if (intent == 'cry' || intent == 'sad') {
        return 'This is not easy. You are not alone; you have already done a lot.';
      }
      if (intent == 'angry') {
        return 'Anger after pain is natural. What small step would you like to take?';
      }
      if (intent == 'help') {
        return 'I will not give solutions, but I will stay with you. Is there someone you trust?';
      }
      return 'You have already done a lot. Is there someone who can help you? What is one small step?';
    }
    if (phase == 3) {
      if (intent == 'happy') {
        return 'That is beautiful! Hold on to that joy.';
      }
      if (intent == 'thanks') {
        return 'Thank you for valuing this conversation.';
      }
      return 'Was there a moment in your life when you felt truly happy?';
    }
    if (phase == 4) {
      if (intent == 'sad' || intent == 'cry') {
        return 'Wherever you are, your dignity is intact. Do one small good thing for yourself today.';
      }
      if (intent == 'thanks' || intent == 'help') {
        return 'Help someone today, listen to someone. That is cooperation, that is dignity.';
      }
      return 'You are dignified. Your life has value. What will you do today to feel dignified?';
    }
    return 'We have developed SAHOJOGITA SOCIAL SYSTEM and SAMATA SOLUTION so that you can live a dignified life. Critique, correct, suggest, and implement. Sahoyogita is a social media app to promote this. May every human life be dignified.';
  }
}