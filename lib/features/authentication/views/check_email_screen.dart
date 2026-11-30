import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final who = email.isEmpty ? 'your email' : email;
    return AuthScaffold(
      title: 'Check your email',
      children: [
        HelperText('If an account exists for $who, a reset link is on its way. '
            'The link expires in 60 minutes.'),
        const SizedBox(height: 16),
        AppButton(
          label: 'Back to sign in',
          type: AppButtonType.outlined,
          onPressed: () => context.go('/login'),
        ),
        const SizedBox(height: 12),
        const HelperText("Can't find it? Check your spam folder."),
      ],
    );
  }
}