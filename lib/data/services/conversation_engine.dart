import 'package:monika/core/constants/app_strings.dart';

class AiReply {
  final String sender;
  final String text;

  const AiReply({required this.sender, required this.text});
}

class ConversationEngine {
  bool _monikaFirst = true;

  /// elapsedSeconds: কিমান সময় পাৰ হৈছে (0 – 1200)
  List<AiReply> respond(String userText, int elapsedSeconds) {
    final intent = _detectIntent(userText);
    final phase = _phaseFor(elapsedSeconds);

    final firstSender =
        _monikaFirst ? AppStrings.senderMonika : AppStrings.senderManik;
    final secondSender =
        _monikaFirst ? AppStrings.senderManik : AppStrings.senderMonika;

    _monikaFirst = !_monikaFirst;

    final firstText = _replyFor(
      phase: phase,
      sender: firstSender,
      intent: intent,
      isFirst: true,
    );
    final secondText = _replyFor(
      phase: phase,
      sender: secondSender,
      intent: intent,
      isFirst: false,
    );

    return [
      AiReply(sender: firstSender, text: firstText),
      AiReply(sender: secondSender, text: secondText),
    ];
  }

  int _phaseFor(int elapsedSeconds) {
    if (elapsedSeconds < 5 * 60) return 1; // 0–5 min: Identify Pain
    if (elapsedSeconds < 10 * 60) return 2; // 5–10 min: Understand Depth
    if (elapsedSeconds < 15 * 60) return 3; // 10–15 min: Toward Joy
    if (elapsedSeconds < 18 * 60) return 4; // 15–18 min: Dignity
    return 5; // 18–20 min: Farewell / Call to Action
  }

  String _detectIntent(String raw) {
    final t = raw.trim().toLowerCase();
    if (t.isEmpty) return 'silent';

    bool hasAny(List<String> words) => words.any((w) => t.contains(w));

    if (hasAny(['কান্দ', 'কন্দ', 'চকুলো', 'cry'])) return 'cry';
    if (hasAny(['খং', 'ৰাগ', 'অভিমান', 'angry', 'mad'])) return 'angry';
    if (hasAny(['ধন্যবাদ', 'thank'])) return 'thanks';
    if (hasAny(['সহায়', 'সাহায্য', 'সহযোগিতা', 'help', 'support'])) {
      return 'help';
    }
    if (hasAny(['আনন্দ', 'সুখ', 'ভাল লাগ', 'happy', 'joy', 'good'])) {
      return 'happy';
    }
    if (hasAny([
      'দুখ',
      'কষ্ট',
      'বেয়া',
      'একাকী',
      'অকল',
      'ভাগি',
      'হিয়া',
      'sad',
      'pain',
      'lonely',
    ])) {
      return 'sad';
    }
    if (t.length <= 3 || hasAny(['নাই', 'ঠিক', 'হুম', 'ok', 'hmm', 'হ’ব'])) {
      return 'silent';
    }
    return 'neutral';
  }

  String _replyFor({
    required int phase,
    required String sender,
    required String intent,
    required bool isFirst,
  }) {
    final isMonika = sender == AppStrings.senderMonika;

    // পৰ্যায় ১
    if (phase == 1) {
      if (intent == 'cry' || intent == 'sad') {
        return isMonika
            ? "মই বুজি পাওঁ। আপুনি এই কষ্ট অকলে বহন নকৰিব।"
            : "আপোনাৰ অনুভৱ সঁচা। মই শুনিবলৈ ইয়াত আছোঁ।";
      }
      if (intent == 'angry') {
        return isMonika
            ? "আপোনাৰ খং স্বাভাৱিক। আপুনি যি অনুভৱ কৰিছে, সেয়া ক'ব পাৰে।"
            : "আপোনাৰ অনুভৱক আমি সন্মান কৰোঁ।";
      }
      if (intent == 'silent') {
        return isMonika
            ? "চিন্তা নকৰিব। আমি অপেক্ষা কৰিব পাৰোঁ।"
            : "যেতিয়া আপুনি সাজু হ'ব, তেতিয়া কওক।";
      }
      return isMonika
          ? "আজি আপুনি কেনে অনুভৱ কৰিছে, অলপ ক'ব নে?"
          : "আপোনাৰ কথা শুনিবলৈ আমি দুয়ো সাজু আছোঁ।";
    }

    // পৰ্যায় ২
    if (phase == 2) {
      if (intent == 'cry' || intent == 'sad') {
        return isFirst
            ? "এইটো সহজ নহয়, মই বুজি পাওঁ।"
            : "আপুনি অকলে নহয়। আপুনি ইতিমধ্যে বহুত কৰিছে।";
      }
      if (intent == 'angry') {
        return isMonika
            ? "কষ্টৰ পিছত খং উঠাটো স্বাভাৱিক।"
            : "আপুনি কি সৰু এটা পদক্ষেপ ল'ব বিচাৰে?";
      }
      if (intent == 'help') {
        return isMonika
            ? "আমি সমাধান নিদিওঁ, কিন্তু আপোনাৰ লগত থাকিম।"
            : "আপোনাৰ ওচৰত কোনোবা বিশ্বাসৰ মানুহ আছে নে?";
      }
      return isMonika
          ? "আপুনি ইতিমধ্যে বহুত কৰিছে। এইটো সহজ নহয়।"
          : "আপোনাৰ ওচৰত কোনে সহায় কৰিব পাৰে? এটা সৰু পদক্ষেপ কি হ'ব?";
    }

    // পৰ্যায় ৩
    if (phase == 3) {
      if (intent == 'happy') {
        return isMonika
            ? "সেয়া বৰ সুন্দৰ! আপুনি সেই আনন্দ ধৰি ৰাখক।"
            : "সৰু সুখো জীৱনৰ ডাঙৰ শক্তি।";
      }
      if (intent == 'thanks') {
        return isFirst
            ? "ধন্যবাদ আপোনাৰ। আপুনি এই কথোপকথনক মূল্য দিছে।"
            : "আপোনাৰ কৃতজ্ঞতাই আমাক শক্তি দিয়ে।";
      }
      return isFirst
          ? "আপোনাৰ জীৱনত কোনোবা এটা মুহূৰ্ত আছিল নে যেতিয়া আপুনি সঁচাকৈ আনন্দিত হৈছিল?"
          : "এতিয়া নহ'লেও, আজিৰ কোনো এটা সৰু ভাল লগা কথা কওকচোন।";
    }

    // পৰ্যায় ৪
    if (phase == 4) {
      if (intent == 'sad' || intent == 'cry') {
        return isMonika
            ? "আপুনি যি অৱস্থাতেই থাকক, আপোনাৰ মৰ্যদা অটল।"
            : "আজি নিজৰ বাবে এটা সৰু ভাল কাম কৰক।";
      }
      if (intent == 'thanks' || intent == 'help') {
        return isMonika
            ? "আজি কাৰোবাক সহায় কৰক, কাৰোবাৰ কথা শুনক।"
            : "সেয়াই সহযোগিতা, সেয়াই মৰ্যদা।";
      }
      return isMonika
          ? "আপুনি মৰ্যদাপূৰ্ণ। আপোনাৰ জীৱনৰ মূল্য আছে।"
          : "নিজকে মৰ্যদাপূৰ্ণ বুলি অনুভৱ কৰিবলৈ আপুনি আজি কি কৰিব?";
    }

    // পৰ্যায় ৫
    return isMonika
        ? "আপোনালোকে যাতে মৰ্যদাপূৰ্ণ জীৱন যাপন কৰিব পাৰে, তাৰ বাবে আমি SAHOJOGITA SOCIAL SYSTEM আৰু SAMATA SOLUTION develop কৰিছো।"
        : "ইয়াক সমালোচনা কৰক, correction কৰক, পৰামৰ্শ দিয়ক আৰু implement কৰক। Sahoyogita ইয়াক প্ৰচাৰ কৰিবলৈ social media app।";
  }
}