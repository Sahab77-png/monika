import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/presentation/screens/onboarding_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // মনিকা তলৰ পৰা হাঁহি হাঁহি উঠি অহা
  late final Animation<Offset> _slideMonika;
  late final Animation<double> _fadeMonika;
  late final Animation<double> _scaleMonika;

  // বাৰ্তা (কথা) পিছত fade-in হৈ অহা
  late final Animation<double> _fadeText;
  late final Animation<Offset> _slideText;

  bool _talked = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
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
            // ওপৰত SAHOJOGITA ৰ নাম
            const Text(
              'SAHOJOGITA SOCIAL SYSTEM',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),

            // মনিকাৰ ছবি + হাহি হাহি ওলাই অহা এনিমেচন
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _fadeMonika,
                  child: SlideTransition(
                    position: _slideMonika,
                    child: ScaleTransition(
                      scale: _scaleMonika,
                      child: Image.asset(
                        'assets/images/monika_full.jpeg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Text(
                          '👩',
                          style: TextStyle(fontSize: 120),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // স্বাগতম বাৰ্তা (মনিকাই হাহি হাহি মুখেৰে কোৱা)
            FadeTransition(
              opacity: _fadeText,
              child: SlideTransition(
                position: _slideText,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      Text(
                        AppStrings.welcomeMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (_talked)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            '— মনিকা, হাঁহি হাঁহি মুখেৰে 🌸',
                            style: TextStyle(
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

            // পৰৱৰ্তী বুটাম
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _goNext,
                  child: const Text(AppStrings.continueButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // বাৰ্তা দেখুওৱাৰ পিছত "মনিকা" স্বাক্ষৰ fade-in কৰিবলৈ
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && !_talked) {
        setState(() => _talked = true);
      }
    });
  }
}