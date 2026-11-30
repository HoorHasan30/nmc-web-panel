import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';
import 'package:nmc_panel/common/widgets/labeled_field.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:provider/provider.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';

class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key, required this.oobCode});

  final String? oobCode;

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _checking = true;
  bool _saving = false;
  String? _email;
  String? _error;
  bool _linkInvalid = false;

  @override
  void initState() {
    super.initState();
    _verifyLink();
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _verifyLink() async {
    final code = widget.oobCode;
    if (code == null || code.isEmpty) {
      setState(() {
        _checking = false;
        _linkInvalid = true;
      });
      return;
    }
    final auth = context.read<AuthController>();
    try {
      final email = await auth.verifyResetCode(code);
      if (!mounted) return;
      setState(() {
        _email = email;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _linkInvalid = true;
      });
    }
  }

  String? _validateNew(String? v) {
    final value = v ?? '';
    if (value.length < 8)
      return 'Use at least 8 characters, a number and a symbol.';
    if (!RegExp(r'\d').hasMatch(value)) return 'Include at least one number.';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(value))
      return 'Include at least one symbol.';
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final auth = context.read<AuthController>();
    try {
      await auth.confirmReset(widget.oobCode!, _password.text);
      // Sign in straight away; the router then sends the user to their panel.
      final ok = await auth.signIn(_email!, _password.text);
      if (!mounted) return;
      if (!ok) context.go('/login');
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'weak-password' =>
            'That password is too weak. Choose a stronger one.',
          'expired-action-code' || 'invalid-action-code' =>
            'This link has expired or was already used. Request a new one.',
          'network-request-failed' =>
            'Network error. Check your connection and try again.',
          _ => 'Could not set your password. Please try again.',
        };
      });
    } catch (_) {
      setState(() => _error = 'Could not set your password. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const AuthScaffold(
        title: 'Set your password',
        children: [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
      );
    }

    if (_linkInvalid) {
      return AuthScaffold(
        title: 'Link not valid',
        children: [
          const HelperText(
            'This link has expired or was already used. '
            'Request a new reset link to continue.',
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Request a new link',
            onPressed: () => context.go('/forgot-password'),
          ),
          const SizedBox(height: 8),
          Center(
            child: LinkText(
              '← Back to sign in',
              onTap: () => context.go('/login'),
            ),
          ),
        ],
      );
    }

    return AuthScaffold(
      title: 'Set your password',
      children: [
        HelperText('Welcome. Choose a password for $_email.'),
        if (_error != null) ErrorBanner(_error!),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabeledField(
                label: 'New password',
                controller: _password,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                validator: _validateNew,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Confirm password',
                controller: _confirm,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (v) =>
                    v != _password.text ? 'Passwords do not match.' : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const HelperText('Use at least 8 characters, a number and a symbol.'),
        const SizedBox(height: 16),
        AppButton(
          label: 'Set password and continue',
          loading: _saving,
          onPressed: _submit,
        ),
      ],
    );
  }
}
