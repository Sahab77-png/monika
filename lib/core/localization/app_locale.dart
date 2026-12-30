import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class AppLocale {
  static String currentLang = 'en';
  static Map<String, String> _current = {};
  static bool _loaded = false;

  static const List<String> supportedLanguages = [
    'en',
    'as',
    'bn',
    'hi',
    'ar',
    'ml',
    'sv',
    'sw',
    'ru',
    'fr',
    'ur',
    'es',
    'pt',
  ];

  static Future<void> load(String langCode) async {
    final code = supportedLanguages.contains(langCode) ? langCode : 'en';
    currentLang = code;

    try {
      final jsonStr =
          await rootBundle.loadString('assets/languages/$code.json');
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      _current = decoded.map((k, v) => MapEntry(k, v.toString()));
      _loaded = true;
    } catch (_) {
      if (code != 'en') {
        try {
          final jsonStr =
              await rootBundle.loadString('assets/languages/en.json');
          final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
          _current = decoded.map((k, v) => MapEntry(k, v.toString()));
          currentLang = 'en';
          _loaded = true;
        } catch (_) {
          _current = {};
          _loaded = false;
        }
      }
    }
  }

  static String t(String key) => _loaded ? (_current[key] ?? key) : key;

  static List<String> get quickReplies => [
        t('quickReplySad'),
        t('quickReplyLonely'),
        t('quickReplyHappy'),
        t('quickReplyHelp'),
        t('quickReplyThanks'),
      ];

  static String languageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'as':
        return 'অসমীয়া';
      case 'bn':
        return 'বাংলা';
      case 'hi':
        return 'हिन्दी';
      case 'ar':
        return 'العربية';
      case 'ml':
        return 'മലയാളം';
      case 'sv':
        return 'Svenska';
      case 'sw':
        return 'Kiswahili';
      case 'ru':
        return 'Русский';
      case 'fr':
        return 'Français';
      case 'ur':
        return 'اردو';
      case 'es':
        return 'Español';
      case 'pt':
        return 'Português';
      default:
        return 'English';
    }
  }

  static List<String> get availableLanguages => supportedLanguages;
}