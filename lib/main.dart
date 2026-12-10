import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const ReVibeApp());

class ReVibeApp extends StatelessWidget {
  const ReVibeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReVibe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
      // Centered mobile viewport (max 412px) when running on wide web/desktop screens.
      builder: (context, child) {
        final wide = MediaQuery.of(context).size.width > 1024;
        return ColoredBox(
          color: wide ? const Color(0xFFE9EEEC) : AppColors.bg,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1601),
              child: ClipRect(child: child),
            ),
          ),
        );
      },
    );
  }
}
