import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/theme/app_theme.dart';

class CharacterAvatar extends StatelessWidget {
  final String sender;
  final double radius;

  const CharacterAvatar({
    super.key,
    required this.sender,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isManik = sender == AppStrings.senderManik;
    final isMonika = sender == AppStrings.senderMonika;
    final isBoth = sender == AppStrings.senderBoth;

    Color bg;
    String emoji;
    String? assetPath;

    if (isManik) {
      bg = AppTheme.manikColor;
      emoji = '👨';
      assetPath = 'assets/images/manik.jpeg';
    } else if (isMonika) {
      bg = AppTheme.monikaColor;
      emoji = '👩';
      assetPath = 'assets/images/monika.jpeg';
    } else if (isBoth) {
      bg = AppTheme.bothColor;
      emoji = '👫';
    } else {
      bg = AppTheme.primaryColor;
      emoji = '🙂';
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg.withValues(alpha: 0.15),
      child: assetPath != null
          ? ClipOval(
              child: Image.asset(
                assetPath,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Text(
                  emoji,
                  style: TextStyle(fontSize: radius * 1.1),
                ),
              ),
            )
          : Text(
              emoji,
              style: TextStyle(fontSize: radius * 1.1),
            ),
    );
  }
}