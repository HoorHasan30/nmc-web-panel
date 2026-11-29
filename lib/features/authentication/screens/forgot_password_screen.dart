import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';
import 'package:nmc_panel/common/widgets/labeled_field.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final auth = context.read<AuthController>();
    final email = _email.text.trim();
    try {
      await auth.sendResetEmail(email);
      if (!mounted) return;
      context.go('/check-email?email=${Uri.encodeQueryComponent(email)}');
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = e.code == 'invalid-email'
            ? 'Enter a valid email address.'
            : e.code == 'network-request-failed'
                ? 'Network error. Check your connection and try again.'
                : 'Could not send the reset link. Please try again.';
      });
    } catch (_) {
      setState(() => _error = 'Could not send the reset link. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Reset password',
      children: [
        const HelperText("Enter your work email and we'll send you a link to set a new password."),
        if (_error != null) ErrorBanner(_error!),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: LabeledField(
            label: 'Email address',
            controller: _email,
            hint: 'name@nmc.com.bh',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _send(),
            validator: (v) {
              final value = (v ?? '').trim();
              if (value.isEmpty) return 'Enter your email address';
              if (!value.contains('@')) return 'Enter a valid email address';
              return null;
            },
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _sending ? null : _send,
          child: _sending ? const ButtonSpinner() : const Text('Send reset link'),
        ),
        const SizedBox(height: 8),
        Center(child: LinkText('← Back to sign in', onTap: () => context.go('/login'))),
      ],
    );
  }
}