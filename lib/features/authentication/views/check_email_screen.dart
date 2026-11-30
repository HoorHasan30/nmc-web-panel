import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final who = email.isEmpty ? 'your email' : maskEmail(email);
    return AuthScaffold(
      title: 'Check your email',
      children: [
        HelperText('If an account exists for $who, a reset link is on its way. '
            'The link expires in 60 minutes.'),
        const SizedBox(height: 16),
        AppButton(
          label: 'Back to login',
          type: AppButtonType.outlined,
          onPressed: () => context.go('/login'),
        ),
        const SizedBox(height: 12),
        const HelperText("Can't find it? Check your spam folder."),
      ],
    );
  }
}

String maskEmail(String email) {
  final parts = email.split('@');

  if (parts.length != 2 || parts.first.isEmpty) return email;

  final name = parts.first;
  final firstLetter = name.characters.first;
  final hiddenName = '*' * (name.length - 1);

  return '$firstLetter$hiddenName@${parts.last}';
}