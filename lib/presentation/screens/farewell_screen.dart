import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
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
  String _selectedAction = 'আজি কাৰোবাক ফোন কৰিম';

  final List<String> _realWorldActions = [
    'আজি কাৰোবাক ফোন কৰিম',
    'কাৰোবাৰ কথা মন দি শুনিম',
    'কাকোবাক এটা সৰু সহায় কৰিম',
    'নিজৰ বাবে অলপ সময় উলিয়াম',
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
Feedback/Critique: ${feedbackText.isEmpty ? '(কোনো মন্তব্য নাই)' : feedbackText}
''';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feedback কপি হৈছে। ইয়াক Sahoyogita/SAMATA লৈ পঠিয়াব পাৰে।'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.farewellAppBarTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CharacterAvatar(sender: AppStrings.senderManik, radius: 24),
                SizedBox(width: 12),
                CharacterAvatar(sender: AppStrings.senderMonika, radius: 24),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              AppStrings.farewellThanksTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              AppStrings.farewellManik1,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 8),
            const Text(
              AppStrings.farewellMonika1,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 8),
            const Text(
              AppStrings.farewellManik2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            const Text(
              AppStrings.realWorldPrompt,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _realWorldActions.map((action) {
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
              '${AppStrings.trustRatingLabel} (${_trustRating.toStringAsFixed(1)} / 5)',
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
            const Text(
              AppStrings.feedbackPrompt,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: AppStrings.feedbackHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _copyFeedback,
              icon: const Icon(Icons.copy),
              label: const Text(AppStrings.copyFeedback),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.restartButton),
            ),
            const SizedBox(height: 24),
            const Text(
              AppStrings.sahoyogitaConnectNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}