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
  bool _monikaFirst = true;

  Future<List<AiReply>> respond({
    required List<Message> history,
    required int elapsedSeconds,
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
      final prefix = m.sender == AppStrings.senderMonika
          ? 'মনিকা: '
          : m.sender == AppStrings.senderManik
              ? 'মানিক: '
              : '';
      return {'role': role, 'content': '$prefix${m.text}'};
    }).toList();

    final result = await _llm.getReply(
      history: llmHistory,
      elapsedSeconds: elapsedSeconds,
    );

    if (result != null) {
      return _orderReplies(result.monika, result.manik);
    }

    // Offline fallback
    final text = lastUser.text;
    final intent = _detectIntent(text);
    final phase = _phaseFor(elapsedSeconds);

    final firstSender =
        _monikaFirst ? AppStrings.senderMonika : AppStrings.senderManik;
    final secondSender =
        _monikaFirst ? AppStrings.senderManik : AppStrings.senderMonika;
    _monikaFirst = !_monikaFirst;

    if (_isQuestion(text)) {
      final qa = _answerQuestion(text);
      return [
        AiReply(
          sender: firstSender,
          text: firstSender == AppStrings.senderMonika ? qa.monika : qa.manik,
        ),
        AiReply(
          sender: secondSender,
          text: secondSender == AppStrings.senderManik ? qa.manik : qa.monika,
        ),
      ];
    }

    return [
      AiReply(
        sender: firstSender,
        text: _replyFor(
          phase: phase,
          sender: firstSender,
          intent: intent,
          isFirst: true,
        ),
      ),
      AiReply(
        sender: secondSender,
        text: _replyFor(
          phase: phase,
          sender: secondSender,
          intent: intent,
          isFirst: false,
        ),
      ),
    ];
  }

  List<AiReply> _orderReplies(String monika, String manik) {
    if (_monikaFirst) {
      _monikaFirst = false;
      return [
        AiReply(sender: AppStrings.senderMonika, text: monika),
        AiReply(sender: AppStrings.senderManik, text: manik),
      ];
    } else {
      _monikaFirst = true;
      return [
        AiReply(sender: AppStrings.senderManik, text: manik),
        AiReply(sender: AppStrings.senderMonika, text: monika),
      ];
    }
  }

  bool _isQuestion(String t) {
    if (t.isEmpty) return false;
    if (t.contains('?')) return true;
    final qWords = [
      'কি', 'কেনেকৈ', 'কিয়', 'কোন', 'ক’ত', 'কত', 'কেতিয়া',
      'নেকি', 'what', 'how', 'why', 'who', 'where', 'when',
    ];
    return qWords.any((w) => t.toLowerCase().contains(w));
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
      'দুখ', 'কষ্ট', 'বেয়া', 'একাকী', 'অকল', 'ভাগি', 'হিয়া',
      'sad', 'pain', 'lonely',
    ])) {
      return 'sad';
    }
    if (t.length <= 3 || hasAny(['নাই', 'ঠিক', 'হুম', 'ok', 'hmm', 'হ’ব'])) {
      return 'silent';
    }
    return 'neutral';
  }

  _QaPair _answerQuestion(String q) {
    final t = q.toLowerCase();
    bool has(List<String> keys) => keys.any((k) => t.contains(k));

    if (has(['sahojogita', 'সহযোগিতা social', 'social system'])) {
      return const _QaPair(
        monika: 'SAHOJOGITA হৈছে এটা সামাজিক ব্যৱস্থাৰ তাত্ত্বিক কাঠামো, যি Flow, Gradient আৰু Friction মডেলৰ ওপৰত ভিত্তি কৰি মৰ্যদাপূৰ্ণ জীৱনৰ বাবে সাজি উলিওৱা হৈছে।',
        manik: 'ই ক্ষমতা, জ্ঞান আৰু সম্পদৰ সৰ্বজনীন প্ৰবাহ নিশ্চিত কৰে আৰু limbic tendency ক creativity আৰু সহযোগিতালৈ ৰূপান্তৰ কৰিবলৈ friction policy ব্যৱহাৰ কৰে।',
      );
    }
    if (has(['samata'])) {
      return const _QaPair(
        monika: 'SAMATA SOLUTION হৈছে SAHOJOGITA SOCIAL SYSTEM ৰ ব্যৱহাৰিক পথ—সামাজিক বিপণন আৰু সমন্বয়ৰ এটা প্ৰণালী, যি মৰ্যদা আৰু সহযোগিতাক মানুহৰ মাজত প্ৰতিষ্ঠা কৰে।',
        manik: 'ই friction policy ৰ বাস্তৱ ৰূপ, যিয়ে সমাজত Basic Trust গঢ়ি তুলিবলৈ সহায় কৰে।',
      );
    }
    if (has(['sahoyogita'])) {
      return const _QaPair(
        monika: 'Sahoyogita হৈছে এটা social media app, যি SAHOJOGITA SOCIAL SYSTEM আৰু SAMATA SOLUTION ক মানুহৰ ওচৰলৈ প্ৰচাৰ কৰিবলৈ বনোৱা হৈছে।',
        manik: 'সেয়া মুকলি আলোচনা, সমালোচনা আৰু সহযোগিতাৰ বাবে এটা সংযোগৰ মাধ্যম।',
      );
    }
    if (has(['monika app', 'মনিকা', 'এই app'])) {
      return const _QaPair(
        monika: 'Monika হৈছে ১৭টা মৰ্যদা আৰু Basic Trust পূৰণ কৰিবলৈ বনোৱা এটা অভিজ্ঞতাৰ স্তৰ—য’ত ২০ মিনিটৰ কথোপকথনত মানিক আৰু মনিকা ে আপোনাৰ লগত থাকে।',
        manik: 'ই ডিজিটেল আসক্তি নবঢ়ায়, বৰঞ্চ বাস্তৱ মানুহৰ সংযোগলৈ উৎসাহ দিয়ে।',
      );
    }
    if (has(['17', 'সোতৰ', 'seventeen', 'পইণ্ট'])) {
      return const _QaPair(
        monika: '১৭টা পইণ্ট হৈছে—হাস্যৰস, হাঁহিৰে সন্মুখীন, শ্ৰোতা, কৃতজ্ঞতা, সময়, সমৰ্থন, সহানুভূতি, লগত থকা, বাস্তৱ সংযোগ, সমাধান নহয় সমৰ্থন, আশাবাদী ভাষা, স্বীকৃতি, অনুপ্ৰেৰণা, উৎসৱ, নতুন অভিজ্ঞতা, দলগত প্ৰকল্প আৰু মৰ্যদাপূৰ্ণ জীৱন।',
        manik: 'ইয়াৰ সৈতে Basic Trust হৈছে মূল ভেটি—শুনা, স্বীকৃতি, স্থিৰতা, গোপনীয়তা আৰু নিৰ্ভৰযোগ্যতা।',
      );
    }
    if (has(['basic trust', 'বিশ্বাস', 'ভৰষা', 'trust'])) {
      return const _QaPair(
        monika: 'Basic Trust হৈছে মানুহৰ জীয়াই থকাৰ মূল ভেটি। ভৰষা হেৰালে মানুহ মানসিকভাৱে ভাগি পৰে, একাকী অনুভৱ কৰে।',
        manik: 'Monika ৰ লক্ষ্য হৈছে শুনা, স্বীকৃতি আৰু স্থিৰতাৰ জৰিয়তে সমাজত এই ভৰষা পুনৰ গঢ়ি তোলা।',
      );
    }
    if (has(['মৰ্যদা', 'dignity'])) {
      return const _QaPair(
        monika: 'মৰ্যদাপূৰ্ণ জীৱন মানে কোনো ব্যক্তিয়ে নিজৰ মূল্য অনুভৱ কৰা, অপমান নোহোৱাকৈ জীয়াই থকা আৰু সমাজত সহযোগী হিচাপে অংশ লোৱা।',
        manik: 'ইয়াৰ বাবে প্ৰয়োজন—মৌলিক প্ৰয়োজনীয়তা, বিশ্বাস, কৃতজ্ঞতা আৰু বাস্তৱ সংযোগ।',
      );
    }
    if (has(['দুখ', 'কষ্ট', 'একাকী', 'অকলশৰীয়া', 'sad', 'lonely'])) {
      return const _QaPair(
        monika: 'প্ৰথমে নিজকে স্বীকৃতি দিয়ক—আপোনাৰ অনুভৱ সঁচা। আপুনি অকলে নহয়।',
        manik: 'কোনোবা এজনক ফোন কৰক বা কথা পাতক; সৰু এটা পদক্ষেপ ল’বলৈ চেষ্টা কৰক। আপুনি ইতিমধ্যে বহুত কৰিছে।',
      );
    }
    if (has(['সহায়', 'সহযোগিতা', 'help'])) {
      return const _QaPair(
        monika: 'শুনি সহায় কৰিব পাৰে—বিচাৰ নকৰাকৈ কাৰোবাৰ কথা মন দি শুনক।',
        manik: 'সমাধানৰ পৰিৱৰ্তে সমৰ্থন দিয়ক, আৰু সৰু এটা বাস্তৱ পদক্ষেপত লগত থাকক।',
      );
    }
    return const _QaPair(
      monika: 'এই প্ৰশ্নটোৰ বিষয়ে মই নিশ্চিত নহয়। কিন্তু আপুনি কি অনুভৱ কৰিছে, সেয়া মোক ক’ব পাৰে।',
      manik: 'আপুনি SAHOJOGITA, SAMATA, ১৭টা পইণ্ট, Basic Trust বা মৰ্যদাৰ বিষয়ে সুধিব পাৰে—আমি যিমান পাৰো সহায় কৰিম।',
    );
  }

  String _replyFor({
    required int phase,
    required String sender,
    required String intent,
    required bool isFirst,
  }) {
    final isMonika = sender == AppStrings.senderMonika;

    if (phase == 1) {
      if (intent == 'cry' || intent == 'sad') {
        return isMonika
            ? 'মই বুজি পাওঁ। আপুনি এই কষ্ট অকলে বহন নকৰিব।'
            : 'আপোনাৰ অনুভৱ সঁচা। মই শুনিবলৈ ইয়াত আছোঁ।';
      }
      if (intent == 'angry') {
        return isMonika
            ? 'আপোনাৰ খং স্বাভাৱিক। আপুনি যি অনুভৱ কৰিছে, সেয়া ক’ব পাৰে।'
            : 'আপোনাৰ অনুভৱক আমি সন্মান কৰোঁ।';
      }
      if (intent == 'silent') {
        return isMonika
            ? 'চিন্তা নকৰিব। আমি অপেক্ষা কৰিব পাৰোঁ।'
            : 'যেতিয়া আপুনি সাজু হ’ব, তেতিয়া কওক।';
      }
      return isMonika
          ? 'আজি আপুনি কেনে অনুভৱ কৰিছে, অলপ ক’ব নে?'
          : 'আপোনাৰ কথা শুনিবলৈ আমি দুয়ো সাজু আছোঁ।';
    }

    if (phase == 2) {
      if (intent == 'cry' || intent == 'sad') {
        return isFirst
            ? 'এইটো সহজ নহয়, মই বুজি পাওঁ।'
            : 'আপুনি অকলে নহয়। আপুনি ইতিমধ্যে বহুত কৰিছে।';
      }
      if (intent == 'angry') {
        return isMonika
            ? 'কষ্টৰ পিছত খং উঠাটো স্বাভাৱিক।'
            : 'আপুনি কি সৰু এটা পদক্ষেপ ল’ব বিচাৰে?';
      }
      if (intent == 'help') {
        return isMonika
            ? 'আমি সমাধান নিদিওঁ, কিন্তু আপোনাৰ লগত থাকিম।'
            : 'আপোনাৰ ওচৰত কোনোবা বিশ্বাসৰ মানুহ আছে নে?';
      }
      return isMonika
          ? 'আপুনি ইতিমধ্যে বহুত কৰিছে। এইটো সহজ নহয়।'
          : 'আপোনাৰ ওচৰত কোনে সহায় কৰিব পাৰে? এটা সৰু পদক্ষেপ কি হ’ব?';
    }

    if (phase == 3) {
      if (intent == 'happy') {
        return isMonika
            ? 'সেয়া বৰ সুন্দৰ! আপুনি সেই আনন্দ ধৰি ৰাখক।'
            : 'সৰু সুখো জীৱনৰ ডাঙৰ শক্তি।';
      }
      if (intent == 'thanks') {
        return isFirst
            ? 'ধন্যবাদ আপোনাৰ। আপুনি এই কথোপকথনক মূল্য দিছে।'
            : 'আপোনাৰ কৃতজ্ঞতাই আমাক শক্তি দিয়ে।';
      }
      return isFirst
          ? 'আপোনাৰ জীৱনত কোনোবা এটা মুহূৰ্ত আছিল নে যেতিয়া আপুনি সঁচাকৈ আনন্দিত হৈছিল?'
          : 'এতিয়া নহ’লেও, আজিৰ কোনো এটা সৰু ভাল লগা কথা কওকচোন।';
    }

    if (phase == 4) {
      if (intent == 'sad' || intent == 'cry') {
        return isMonika
            ? 'আপুনি যি অৱস্থাতেই থাকক, আপোনাৰ মৰ্যদা অটল।'
            : 'আজি নিজৰ বাবে এটা সৰু ভাল কাম কৰক।';
      }
      if (intent == 'thanks' || intent == 'help') {
        return isMonika
            ? 'আজি কাৰোবাক সহায় কৰক, কাৰোবাৰ কথা শুনক।'
            : 'সেয়াই সহযোগিতা, সেয়াই মৰ্যদা।';
      }
      return isMonika
          ? 'আপুনি মৰ্যদাপূৰ্ণ। আপোনাৰ জীৱনৰ মূল্য আছে।'
          : 'নিজকে মৰ্যদাপূৰ্ণ বুলি অনুভৱ কৰিবলৈ আপুনি আজি কি কৰিব?';
    }

    return isMonika
        ? 'আপোনালোকে যাতে মৰ্যদাপূৰ্ণ জীৱন যাপন কৰিব পাৰে, তাৰ বাবে আমি SAHOJOGITA SOCIAL SYSTEM আৰু SAMATA SOLUTION develop কৰিছো।'
        : 'ইয়াক সমালোচনা কৰক, correction কৰক, পৰামৰ্শ দিয়ক আৰু implement কৰক। Sahoyogita ইয়াক প্ৰচাৰ কৰিবলৈ social media app।';
  }
}

class _QaPair {
  final String manik;
  final String monika;

  const _QaPair({required this.manik, required this.monika});
}