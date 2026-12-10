import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'administrator_screen.dart';
import 'citizen_screen.dart';

class SignInScreen extends StatefulWidget {
  final String? initialEmail;
  const SignInScreen({super.key, this.initialEmail});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();
  String _role = 'Citizen';

  @override
  void dispose() {
    _name.dispose();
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

  void _enter() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _email.text.trim());
  }

  void _go(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ReVibe')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sign In to ReVibe',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text('Tell us who you are and choose your role.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline)),
                ),
                const SizedBox(height: 14),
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
                const Text('Select Role',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                          value: 'Citizen',
                          label: Text('Citizen'),
                          icon: Icon(Icons.person_outline)),
                      ButtonSegment(
                          value: 'Administrator',
                          label: Text('Administrator'),
                          icon: Icon(Icons.admin_panel_settings_outlined)),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) => setState(() => _role = s.first),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _enter,
                    child: const Text('Enter'),
                  ),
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
}
