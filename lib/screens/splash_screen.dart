import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'signup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _next);
  }

  void _next() {
    _timer?.cancel();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(flex: 3),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                    color: AppColors.primary, borderRadius: BorderRadius.circular(24)),
                child: const Icon(Icons.recycling, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text('ReVibe',
                  style: TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(height: 6),
              const Text('Smart Waste Reporting & Collection',
                  style: TextStyle(fontSize: 15, color: AppColors.muted)),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _next, child: const Text('Continue')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
