import 'package:material_ui/material_ui.dart';

enum MonikaMood { idle, happy, listening, dancing }

class MonikaAvatar extends StatelessWidget {
  final MonikaMood mood;
  final double size;

  const MonikaAvatar({
    super.key,
    this.mood = MonikaMood.idle,
    this.size = 140,
  });

  String get _asset {
    switch (mood) {
      case MonikaMood.happy:
        return 'assets/images/monika_happy.jpeg';
      case MonikaMood.listening:
        return 'assets/images/monika_listening.jpeg';
      case MonikaMood.dancing:
        return 'assets/images/monika_dancing.jpeg';
      case MonikaMood.idle:
        return 'assets/images/monika_idle.jpeg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: ClipRRect(
        key: ValueKey(mood),
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(
          _asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            color: const Color(0xFFF5F7F6),
            child: const Text('👩', style: TextStyle(fontSize: 56)),
          ),
        ),
      ),
    );
  }
}