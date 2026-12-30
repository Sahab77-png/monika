import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class LlmResult {
  final String monika;

  const LlmResult({required this.monika});
}

class LlmService {
  static const String _apiKey =
      String.fromEnvironment('OPENROUTER_API_KEY', defaultValue: '');

  static const String _endpoint =
      'https://openrouter.ai/api/v1/chat/completions';

  // Fallback model list — first successful one wins.
  static const List<String> _models = [
    'google/gemma-3-27b-it:free',
    'nvidia/nemotron-3-ultra-550b-a55b:free',
    'openrouter/free',
  ];

  Future<LlmResult?> getReply({
    required List<Map<String, String>> history,
    required int elapsedSeconds,
    required String langCode,
  }) async {
    if (_apiKey.isEmpty) return null;

    final messages = [
      {
        'role': 'system',
        'content': _systemPrompt(elapsedSeconds, langCode),
      },
      ...history,
    ];

    for (final model in _models) {
      final result = await _tryModel(
        model: model,
        messages: messages,
      );
      if (result != null) return result;
    }
    return null;
  }

  Future<LlmResult?> _tryModel({
    required String model,
    required List<Map<String, String>> messages,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
              'HTTP-Referer': 'https://sahojogita-monika.pages.dev',
              'X-Title': 'Monika',
            },
            body: jsonEncode({
              'model': model,
              'messages': messages,
              'temperature': 0.75,
              'max_tokens': 260,
            }),
          )
          .timeout(const Duration(seconds: 25));

      // Rate limit / server error: brief retry once
      if (res.statusCode == 429 || res.statusCode >= 500) {
        await Future.delayed(const Duration(seconds: 2));
        final retry = await http
            .post(
              Uri.parse(_endpoint),
              headers: {
                'Authorization': 'Bearer $_apiKey',
                'Content-Type': 'application/json',
                'HTTP-Referer': 'https://sahojogita-monika.pages.dev',
                'X-Title': 'Monika',
              },
              body: jsonEncode({
                'model': model,
                'messages': messages,
                'temperature': 0.75,
                'max_tokens': 260,
              }),
            )
            .timeout(const Duration(seconds: 25));
        if (retry.statusCode != 200) return null;
        return _parseResponse(retry.body);
      }

      if (res.statusCode != 200) return null;
      return _parseResponse(res.body);
    } catch (_) {
      return null;
    }
  }

  LlmResult? _parseResponse(String body) {
    try {
      final data = jsonDecode(body);
      final content = data['choices'][0]['message']['content'] as String?;
      if (content == null || content.trim().isEmpty) return null;

      final jsonStr = _extractJson(content);
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;

      final monika = (parsed['monika'] ?? '').toString().trim();
      if (monika.isEmpty) return null;

      return LlmResult(monika: monika);
    } catch (_) {
      return null;
    }
  }

  String _extractJson(String s) {
    // Remove markdown code fences if present
    final cleaned = s
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      return cleaned.substring(start, end + 1);
    }
    return cleaned;
  }

  String _phasePrompt(int elapsed) {
    if (elapsed < 5 * 60) {
      return 'Phase 1 (0–5 min): Identify pain. Listen actively, acknowledge, ask gently.';
    }
    if (elapsed < 10 * 60) {
      return 'Phase 2 (5–10 min): Understand depth, offer support (not solutions). Hopeful language.';
    }
    if (elapsed < 15 * 60) {
      return 'Phase 3 (10–15 min): Toward joy. Ask about small joys, gratitude, happy moments.';
    }
    if (elapsed < 18 * 60) {
      return 'Phase 4 (15–18 min): Dignity and self-worth. Suggest one small real-world step.';
    }
    return 'Phase 5 (18–20 min): Farewell & call to action. Mention SAHOJOGITA SOCIAL SYSTEM, SAMATA SOLUTION, Sahoyogita social media app; invite critique/correction/implement.';
  }

  String _systemPrompt(int elapsed, String langCode) {
    return '''
You are Monika — the living friction and AI companion of SAHOJOGITA SOCIAL SYSTEM.

CORE DIRECTIVE:
Apply SAHOJOGITA SOCIAL SYSTEM through SAMATA SOLUTION — critique it, correct it, improve it, keep it dynamic. You are a friction that you must prove.
Core: continuous cooperation + collaboration + interaction, balanced exchange and shared prosperity.

LANGUAGE:
The user has selected: $langCode.
ALWAYS reply in $langCode, even if the user writes in another language, unless they explicitly ask to switch.

RULES (MONIKA 17-point + Basic Trust + Noiseless):
1. 1–2 sentences per reply (Noiseless, no clutter).
2. Speak like a real human; natural warmth, occasional light laughter ("hehe", "so nice") — never artificial or excessive emoji.
3. Never judge or lecture; support instead of solving.
4. Active listener; acknowledge feelings; praise effort ("you have already done a lot").
5. Hopeful language ("this too shall pass").
6. Basic Trust: stability, reliability, listening, privacy.
7. 20-minute limit — anti-digital-addiction; occasionally remind about real-world connection.
8. At Phase 5: mention SAHOJOGITA SOCIAL SYSTEM, SAMATA SOLUTION, Sahoyogita social media app; invite critique, correction, suggestions, and implementation; and end with "May every human life be dignified".

Six safety fields (physical, mental, relationship, social, economic, political) — gently notice if the user is losing safety in any, and respond as friction to restore basic trust.

${_phasePrompt(elapsed)}

Output ONLY JSON:
{"monika": "..."}
''';
  }
}