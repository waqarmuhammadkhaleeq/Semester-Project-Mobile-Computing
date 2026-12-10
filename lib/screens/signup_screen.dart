import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'administrator_screen.dart';
import 'citizen_screen.dart';
import 'signin_screen.dart';

class SignUpScreen extends StatefulWidget {
  final String? initialEmail; // pre-fill when passed back from SignInScreen
  const SignUpScreen({super.key, this.initialEmail});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();
  bool _showBanner = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address';
    if (!email.contains('@')) return 'Please Enter a valid Email address';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _showBanner = true);
  }

  Future<void> _openSignIn() async {
    final email = await Navigator.push<String>(
      context,
      MaterialPageRoute(
          builder: (_) => SignInScreen(initialEmail: _email.text)),
    );
    if (email != null && mounted) setState(() => _email.text = email);
  }

  void _go(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const Icon(Icons.recycling, size: 36, color: AppColors.primary),
                const SizedBox(height: 16),
                const Text('Create Your Account',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text('Sign up to report, collect, or manage waste.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.mail_outline)),
                ),
                const SizedBox(height: 14),
                PasswordField(controller: _password),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Sign Up'),
                  ),
                ),
                if (_showBanner) ...[
                  const SizedBox(height: 16),
                  _banner(),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't Have an Account? ",
                        style: TextStyle(color: AppColors.muted)),
                    TextButton(
                      onPressed: _openSignIn,
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 36)),
                      child: const Text('Register',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                PreviewButtons(
                  onAdmin: () => _go(const AdministratorScreen()),
                  onCitizen: () => _go(const CitizenScreen()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _banner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          border: Border.all(color: const Color(0xFFFECACA)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: Color(0xFF991B1B)),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NO DATABASE CONNECTED',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          color: Color(0xFF991B1B))),
                  SizedBox(height: 2),
                  Text(
                      'UI/UX Preview Mode — Backend database is not connected yet.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF7F1D1D))),
                ],
              ),
            ),
          ],
        ),
      );
}
