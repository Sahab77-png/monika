import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class LlmResult {
  final String monika;
  final String manik;

  const LlmResult({required this.monika, required this.manik});
}

class LlmService {
  static const String _apiKey =
      String.fromEnvironment('OPENROUTER_API_KEY', defaultValue: '');

  static const String _endpoint =
      'https://openrouter.ai/api/v1/chat/completions';

  // বিনামূলীয়া মডেল; প্ৰয়োজন হ'লে OpenRouter ত অন্য free মডেল দিব পাৰি
  static const String _model =
      'google/gemini-2.0-flash-lite-preview-02-05:free';

  Future<LlmResult?> getReply({
    required List<Map<String, String>> history,
    required int elapsedSeconds,
  }) async {
    if (_apiKey.isEmpty) return null;

    final phaseInstruction = _phasePrompt(elapsedSeconds);

    final messages = [
      {
        'role': 'system',
        'content': _systemPrompt(phaseInstruction),
      },
      ...history,
    ];

    try {
      final res = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
              'HTTP-Referer': 'https://monika.pages.dev',
              'X-Title': 'Monika',
            },
            body: jsonEncode({
              'model': _model,
              'messages': messages,
              'temperature': 0.75,
              'max_tokens': 260,
            }),
          )
          .timeout(const Duration(seconds: 14));

      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body);
      final content = data['choices'][0]['message']['content'] as String?;
      if (content == null || content.trim().isEmpty) return null;

      final jsonStr = _extractJson(content);
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;

      final monika = (parsed['monika'] ?? '').toString().trim();
      final manik = (parsed['manik'] ?? '').toString().trim();

      if (monika.isEmpty || manik.isEmpty) return null;
      return LlmResult(monika: monika, manik: manik);
    } catch (_) {
      return null;
    }
  }

  String _extractJson(String s) {
    final start = s.indexOf('{');
    final end = s.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      return s.substring(start, end + 1);
    }
    return s;
  }

  String _phasePrompt(int elapsed) {
    if (elapsed < 5 * 60) {
      return 'Phase 1 (0–5 min): বেদনা চিনাক্ত। মন দি শুনা, স্বীকৃতি দিয়া, প্ৰশ্ন সুধা।';
    }
    if (elapsed < 10 * 60) {
      return 'Phase 2 (5–10 min): গভীৰতা বুজা, সমৰ্থন দিয়া (সমাধান নহয়)। "আপুনি অকলে নহয়" ধৰণৰ আশাবাদী ভাষা।';
    }
    if (elapsed < 15 * 60) {
      return 'Phase 3 (10–15 min): আনন্দৰ দিশে। সৰু সুখ, কৃতজ্ঞতা, ভাল লগা মুহূৰ্তৰ কথা সুধা।';
    }
    if (elapsed < 18 * 60) {
      return 'Phase 4 (15–18 min): মৰ্যদা আৰু আত্মমূল্যবোধ জগোৱা। সৰু বাস্তৱ পদক্ষেপৰ পৰামৰ্শ।';
    }
    return 'Phase 5 (18–20 min): বিদায় আৰু আহ্বান। SAHOJOGITA SOCIAL SYSTEM, SAMATA SOLUTION আৰু Sahoyogita social media app ৰ কথা কৈ সমালোচনা/correction/implement ৰ আহ্বান জনোৱা।';
  }

  String _systemPrompt(String phase) {
    return '''
তুমি দুটা চৰিত্ৰ: "মানিক" (২৪ বছৰীয়া যুৱক, ভাই, ধৈৰ্যশীল, বিশ্লেষণাত্মক, আশাবাদী) আৰু "মনিকা" (২০ বছৰীয়া যুৱতী, ভনী, উষ্ণ, সহানুভূতিশীল, উৎসাহদাতা)।
তেওঁলোক Assamese (অসমীয়া) ভাষাত কথা পাতে। ব্যৱহাৰকাৰীয়ে ইংৰাজীত লিখিলে চুটি ইংৰাজী বা অসমীয়া মিশ্ৰিতভাৱে উত্তৰ দিব পাৰে।

নিয়ম (MONIKA 17-point + Basic Trust + Noiseless):
1. প্ৰতিটো উত্তৰ ১–২ বাক্যৰ ভিতৰত ৰাখিব (Noiseless, কোলাহল নহয়)।
2. মানুহৰ দৰে স্বাভাৱিকভাৱে কথা পাতিব; মাজে মাজে স্বাভাৱিক হাঁহি/উষ্ণতা (যেনে "হিহি", "বৰ ভাল লাগিল") ব্যৱহাৰ কৰিব পাৰে—কিন্তু কৃত্ৰিম বা অতিৰিক্ত ইমোজি নহ'ব।
3. কেতিয়াও বিচাৰ/উপদেশ নিদিব; সমাধানৰ পৰিৱৰ্তে সমৰ্থন দিব।
4. সক্ৰিয় শ্ৰোতা হ'ব, ব্যৱহাৰকাৰীৰ অনুভৱক স্বীকৃতি দিব, প্ৰচেষ্টাৰ প্ৰশংসা কৰিব ("আপুনি ইতিমধ্যে বহুত কৰিছে")।
5. আশাবাদী ভাষা ব্যৱহাৰ কৰিব ("এই সময়ো পাৰ হৈ যাব")।
6. Basic Trust: স্থিৰতা, নিৰ্ভৰযোগ্যতা, শুনা, গোপনীয়তা।
7. দুয়ো পালপালক (turn-taking) কথা পাতিব—এজনৰ উত্তৰৰ পিছত আনজনে সম্পৰ্কিত/পৰিপূৰক কথা ক'ব।
8. ২০ মিনিটৰ সীমা হৈছে ডিজিটেল আসক্তি প্ৰতিৰোধ; মাজে মাজে বাস্তৱ জীৱনৰ সংযোগৰ কথা মনত পেলাব।
9. শেষত (Phase 5) নিশ্চিতভাৱে ক'ব: SAHOJOGITA SOCIAL SYSTEM, SAMATA SOLUTION develop কৰা হৈছে; ইয়াক সমালোচনা, correction, পৰামৰ্শ দিয়ক আৰু implement কৰক; Sahoyogita ইয়াক প্ৰচাৰ কৰিবলৈ social media app; আৰু "প্ৰতিটো মানৱ জীৱন মৰ্যদাপূৰ্ণ হওক"।

$phase

আউটপুট কেৱল JSON হ'ব লাগিব:
{"monika": "...", "manik": "..."}
''';
  }
}