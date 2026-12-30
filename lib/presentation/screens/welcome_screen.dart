import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monika/core/localization/app_locale.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/presentation/screens/onboarding_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _talkingController;

  late final Animation<Offset> _slideMonika;
  late final Animation<double> _fadeMonika;
  late final Animation<double> _scaleMonika;

  late final Animation<double> _fadeText;
  late final Animation<Offset> _slideText;

  final FlutterTts _tts = FlutterTts();
  bool _talked = false;
  bool _speaking = false;
  bool _ttsReady = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _talkingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _slideMonika = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _fadeMonika = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeIn),
    );

    _scaleMonika = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
      ),
    );

    _fadeText = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );

    _slideText = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    _initTts();

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && !_talked) {
        setState(() => _talked = true);
      }
    });
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage(_ttsLangCode());
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.2);

      _tts.setStartHandler(() {
        if (mounted) {
          setState(() => _speaking = true);
          _talkingController.repeat(reverse: true);
        }
      });
      _tts.setCompletionHandler(() {
        if (mounted) {
          setState(() => _speaking = false);
          _talkingController.stop();
          _talkingController.reset();
        }
      });
      _tts.setCancelHandler(() {
        if (mounted) {
          setState(() => _speaking = false);
          _talkingController.stop();
          _talkingController.reset();
        }
      });
      _tts.setErrorHandler((_) {
        if (mounted) {
          setState(() => _speaking = false);
          _talkingController.stop();
          _talkingController.reset();
        }
      });

      _ttsReady = true;
    } catch (_) {
      try {
        await _tts.setLanguage('en-US');
        _ttsReady = true;
      } catch (_) {
        _ttsReady = false;
      }
    }
  }

  String _ttsLangCode() {
    switch (AppLocale.currentLang) {
      case 'as':
        return 'as-IN';
      case 'bn':
        return 'bn-IN';
      case 'hi':
        return 'hi-IN';
      case 'ar':
        return 'ar-SA';
      case 'ml':
        return 'ml-IN';
      case 'sv':
        return 'sv-SE';
      case 'sw':
        return 'sw-KE';
      case 'ru':
        return 'ru-RU';
      case 'fr':
        return 'fr-FR';
      case 'ur':
        return 'ur-PK';
      case 'es':
        return 'es-ES';
      case 'pt':
        return 'pt-PT';
      default:
        return 'en-US';
    }
  }

  Future<void> _speakWelcome() async {
    if (!_ttsReady) {
      await _initTts();
      if (!_ttsReady) return;
    }
    if (_speaking) {
      await _tts.stop();
      if (mounted) {
        setState(() => _speaking = false);
        _talkingController.stop();
        _talkingController.reset();
      }
      return;
    }
    await _tts.speak(AppLocale.t('welcomeMessage'));
  }

  @override
  void dispose() {
    _tts.stop();
    _talkingController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    _tts.stop();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              AppLocale.t('sahojogitaTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FadeTransition(
                      opacity: _fadeMonika,
                      child: SlideTransition(
                        position: _slideMonika,
                        child: ScaleTransition(
                          scale: _scaleMonika,
                          child: AnimatedBuilder(
                            animation: _talkingController,
                            builder: (context, child) {
                              final t = _talkingController.value;
                              final dy = (_speaking ? (t - 0.5) * 6 : 0.0);
                              return Transform.translate(
                                offset: Offset(0, dy),
                                child: child,
                              );
                            },
                            child: Image.asset(
                              'assets/images/monika_full.jpeg',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Text(
                                '👩',
                                style: TextStyle(fontSize: 120),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: FadeTransition(
                        opacity: _fadeText,
                        child: FloatingActionButton.small(
                          heroTag: 'speak_btn',
                          backgroundColor: AppTheme.monikaColor,
                          onPressed: _speakWelcome,
                          tooltip: _speaking
                              ? AppLocale.t('stop')
                              : AppLocale.t('listen'),
                          child: Icon(
                            _speaking ? Icons.stop : Icons.volume_up,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            FadeTransition(
              opacity: _fadeText,
              child: SlideTransition(
                position: _slideText,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      Text(
                        AppLocale.t('welcomeMessage'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (_talked)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            AppLocale.t('signatureMonika'),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.monikaColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _goNext,
                  child: Text(AppLocale.t('continueButton')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}