import 'package:material_ui/material_ui.dart' hide GlobalMaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:monika/lib/core/theme/app_theme.dart';
import 'package:monika/lib/presentation/screens/onboarding_screen.dart';

class MonikaApp extends StatelessWidget {
  const MonikaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monika',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme as dynamic,
      localizationsDelegates: const [
        GlobalWidgetsLocalizations.delegate,
        
      ],
      supportedLocales: const [
        Locale('as', 'IN'),
        Locale('en', 'US'),
      ],
      locale: const Locale('as', 'IN'),
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          for (final supported in supportedLocales) {
            if (supported.languageCode == locale.languageCode) {
              return supported;
            }
          }
        }
        return const Locale('as', 'IN');
      },
      home: const OnboardingScreen(),
    );
  }
}