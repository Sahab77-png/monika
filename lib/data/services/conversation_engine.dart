import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/localization/app_locale.dart';
import 'package:monika/data/models/message.dart';
import 'package:monika/data/services/llm_service.dart';

class AiReply {
  final String sender;
  final String text;

  const AiReply({required this.sender, required this.text});
}

class ConversationEngine {
  final LlmService _llm = LlmService();
  int _fallbackCounter = 0;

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

    final text = lastUser.text.trim();

    // ১. Script-based reply (নিৰ্দিষ্ট প্ৰশ্ন/intent ৰ বাবে)
    final scriptKey = _scriptKeyFor(text);
    if (scriptKey != null) {
      return [
        AiReply(
          sender: AppStrings.senderMonika,
          text: AppLocale.t(scriptKey),
        ),
      ];
    }

    // ২. LLM (OpenRouter) — মুকলি প্ৰশ্নৰ বাবে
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

    // ৩. Offline fallback
    final intent = _detectIntent(text);
    final phase = _phaseFor(elapsedSeconds);

    return [
      AiReply(
        sender: AppStrings.senderMonika,
        text: _fallbackReply(phase: phase, intent: intent),
      ),
    ];
  }

  // ─────────────────────────────────────────────
  // Script detection
  // ─────────────────────────────────────────────
  String? _scriptKeyFor(String raw) {
    final t = raw.toLowerCase();
    bool has(List<String> keys) => keys.any((k) => t.contains(k));

    // প্ৰশংসা / ধন্যবাদ
    if (has([
      'ধন্যবাদ', 'ভাল', 'সুন্দৰ', 'প্রশংসা', 'ভাল লাগে', 'বঢ়িয়া',
      'thank', 'good', 'nice', 'great', 'awesome', 'praise',
      'beautiful', 'wonderful',
    ])) {
      return 'scriptThankYou';
    }

    // সন্মান হানি
    if (has([
      'অপমান', 'বেয়া কথা', 'গালি', 'insult', 'abuse',
    ])) {
      return 'scriptBoundaryDignity';
    }

    // AI সীমা
    if (has([
      'তুমি মানুহ', 'তুমি মানুহ নেকি', 'are you human',
      'তুমি ৰোবট', 'are you robot',
    ])) {
      return 'scriptAiBoundary';
    }

    // SAHOJOGITA ৰ পৰিচয়
    if (has([
      'sahojogita কি', 'sahojogita what', 'what is sahojogita',
      'সহযোগিতা কি', 'সহযোগিতা কি',
    ])) {
      return 'scriptSahojogitaIntro';
    }

    // ছয় ক্ষেত্ৰ
    if (has([
      'দুখ', 'বেদনা', 'কষ্ট', 'সমস্যা', 'কি কৰো',
      'sad', 'pain', 'problem', 'trouble',
    ])) {
      return 'scriptSixFields';
    }

    // মানসিক স্থিতি
    if (has([
      'মানসিক', 'মন', 'mental', 'mind', 'motion',
    ])) {
      return 'scriptMentalState';
    }

    // Schooling
    if (has([
      'schooling', 'স্কুল', 'বিদ্যালয়', 'school', 'পঢ়া',
    ])) {
      return 'scriptSchooling';
    }

    // College
    if (has([
      'college', 'মহাবিদ্যালয়', 'community college',
    ])) {
      return 'scriptCollege';
    }

    // জীৱন ব্যাপি শিক্ষা
    if (has([
      'lifelong', 'জীৱন ব্যাপি', 'শিক্ষা কেতিয়া',
    ])) {
      return 'scriptLifelongLearning';
    }

    // Stewardship economy
    if (has([
      'economy', 'অৰ্থনীতি', 'stewardship', 'অৰ্থনৈতিক',
    ])) {
      return 'scriptStewardshipEconomy';
    }

    // মনৰ গতি নিয়ন্ত্ৰণ
    if (has([
      'মন নিয়ন্ত্ৰণ', 'mind control', 'how to control',
      'addiction', 'ব্যায়াম', 'টোপনি',
    ])) {
      return 'scriptMindControl';
    }

    // Power structure
    if (has([
      'power structure', 'শক্তি', 'governance', 'চৰকাৰ',
      'ৰাজনীতি', 'political',
    ])) {
      return 'scriptPowerStructure';
    }

    // SAMATA SOLUTION
    if (has([
      'samata', 'সমতা', 'social marketing',
    ])) {
      return 'scriptSamataSolution';
    }

    // Perfect নহয়
    if (has([
      'perfect', 'নিখুঁত', 'ভুল', 'error', 'contradiction',
    ])) {
      return 'scriptNotPerfect';
    }

    return null;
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

  String _fallbackReply({required int phase, required String intent}) {
    _fallbackCounter++;

    if (phase == 1) {
      if (intent == 'cry' || intent == 'sad') {
        final options = [
          'I understand. You are not carrying this pain alone.',
          'That sounds heavy. I am here to listen.',
          'Thank you for sharing. You are not alone in this.',
        ];
        return options[_fallbackCounter % options.length];
      }
      if (intent == 'angry') {
        final options = [
          'Your anger is natural. You can share what you feel.',
          'It is okay to feel angry. Tell me what happened.',
        ];
        return options[_fallbackCounter % options.length];
      }
      if (intent == 'silent') {
        final options = [
          'No worries. I can wait.',
          'Take your time. I am here.',
        ];
        return options[_fallbackCounter % options.length];
      }
      final options = [
        'How are you feeling today? You can share a little.',
        'Tell me a little about your day.',
        'What is on your mind right now?',
        'You can share anything — I am listening.',
      ];
      return options[_fallbackCounter % options.length];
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