import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/localization/app_locale.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/presentation/screens/onboarding_screen.dart';
import 'package:monika/presentation/widgets/character_avatar.dart';

class FarewellScreen extends StatefulWidget {
  final int messagesCount;

  const FarewellScreen({super.key, this.messagesCount = 0});

  @override
  State<FarewellScreen> createState() => _FarewellScreenState();
}

class _FarewellScreenState extends State<FarewellScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  double _trustRating = 3.0;
  late String _selectedAction;

  @override
  void initState() {
    super.initState();
    _selectedAction = AppLocale.t('realAction1');
  }

  List<String> get _realWorldActions => [
        AppLocale.t('realAction1'),
        AppLocale.t('realAction2'),
        AppLocale.t('realAction3'),
        AppLocale.t('realAction4'),
      ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _copyFeedback() {
    final feedbackText = _feedbackController.text.trim();
    final text = '''
MONIKA APP FEEDBACK
Basic Trust Rating: ${_trustRating.toStringAsFixed(1)}/5.0
Real-world action chosen: $_selectedAction
Feedback/Critique: ${feedbackText.isEmpty ? AppLocale.t('noComment') : feedbackText}
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocale.t('copiedFeedbackMessage')),
      ),
    );
  }

  void _restart() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = _realWorldActions;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocale.t('farewellAppBarTitle')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CharacterAvatar(sender: AppStrings.senderMonika, radius: 28),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              AppLocale.t('farewellThanksTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocale.t('farewellMonika1'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocale.t('farewellMonika2'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocale.t('farewellMonika3'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              AppLocale.t('realWorldPrompt'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: actions.map((action) {
                final selected = _selectedAction == action;
                return ChoiceChip(
                  label: Text(action),
                  selected: selected,
                  selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedAction = action),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              '${AppLocale.t('trustRatingLabel')} (${_trustRating.toStringAsFixed(1)} / 5)',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _trustRating,
              min: 1,
              max: 5,
              divisions: 8,
              activeColor: AppTheme.primaryColor,
              onChanged: (v) => setState(() => _trustRating = v),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocale.t('feedbackPrompt'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: AppLocale.t('feedbackHint'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _copyFeedback,
              icon: const Icon(Icons.copy),
              label: Text(AppLocale.t('copyFeedback')),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocale.t('restartButton')),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocale.t('sahoyogitaConnectNote'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}