import 'package:material_ui/material_ui.dart';
import 'package:monika/core/localization/app_locale.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/presentation/screens/conversation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {'letter': 'M', 'key': 'acronymM'},
    {'letter': 'O', 'key': 'acronymO'},
    {'letter': 'N', 'key': 'acronymN'},
    {'letter': 'I', 'key': 'acronymI'},
    {'letter': 'K', 'key': 'acronymK'},
    {'letter': 'A', 'key': 'acronymA'},
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length + 1,
                itemBuilder: (context, index) {
                  if (index < _pages.length) {
                    return _buildAcronymPage(_pages[index]);
                  }
                  return _buildWelcomePage();
                },
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildAcronymPage(Map<String, String> data) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              data['letter']!,
              style: const TextStyle(
                fontSize: 96,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocale.t(data['key']!),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('👩', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 16),
            Text(
              AppLocale.t('welcomeTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocale.t('welcomeSubtitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocale.t('welcomeQuestion'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    final isLast = _currentPage == _pages.length;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              child: Text(AppLocale.t('previousButton')),
            )
          else
            const SizedBox(width: 64),
          ElevatedButton(
            onPressed: () {
              if (isLast) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const ConversationScreen(),
                  ),
                );
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Text(isLast
                ? AppLocale.t('startConversation')
                : AppLocale.t('continueButton')),
          ),
        ],
      ),
    );
  }
}