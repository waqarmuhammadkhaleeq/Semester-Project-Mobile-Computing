import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF6F8F7);
  static const border = Color(0xFFE2E8F0);
  static const primary = Color(0xFF1B5E3A);
  static const tint = Color(0xFFE8F3ED);
  static const ink = Color(0xFF1F2937);
  static const muted = Color(0xFF64748B);
}

/// White card: 1px border, 12px radius, no shadow.
BoxDecoration cardDecoration({Color color = Colors.white}) => BoxDecoration(
      color: color,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(12),
    );

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary)
        .copyWith(primary: AppColors.primary, surface: Colors.white);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: Typography.material2021()
          .black
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.ink),
        shape: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 44),
          side: const BorderSide(color: AppColors.border),
          shape: shape,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.tint : Colors.white),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.primary : AppColors.ink),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.border)),
        ),
      ),
    );
  }
}

/// Status pill: Submitted / Assigned / Collected (+ Payment Verified for admin).
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  static const _styles = <String, List<Color>>{
    'Submitted': [Color(0xFFFEF3C7), Color(0xFF92400E)],
    'Assigned': [Color(0xFFDBEAFE), Color(0xFF1E40AF)],
    'Collected': [Color(0xFFDCFCE7), Color(0xFF166534)],
    'Payment Verified': [AppColors.tint, AppColors.primary],
  };

  @override
  Widget build(BuildContext context) {
    final s = _styles[status] ?? _styles['Submitted']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: s[0], borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style: TextStyle(color: s[1], fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// ChoiceChip with the app's calm green selected state.
class AppChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  const AppChoiceChip(
      {super.key, required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.tint,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? AppColors.primary : AppColors.ink,
      ),
    );
  }
}

/// Password field with show/hide eye icon.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  const PasswordField({super.key, required this.controller});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hide,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hide = !_hide),
        ),
      ),
    );
  }
}

/// ADMINISTRATOR / CITIZEN quick-preview buttons used on Sign-Up and Sign-In.
class PreviewButtons extends StatelessWidget {
  final VoidCallback onAdmin;
  final VoidCallback onCitizen;
  const PreviewButtons({super.key, required this.onAdmin, required this.onCitizen});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('QUICK PREVIEW',
            style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: onAdmin, child: const Text('ADMINISTRATOR'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: onCitizen, child: const Text('CITIZEN'))),
        ]),
      ],
    );
  }
}
