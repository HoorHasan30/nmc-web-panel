import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';
import 'package:nmc_panel/common/widgets/labeled_field.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<AuthController>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return AuthScaffold(
      title: 'Sign in',
      children: [
        const HelperText('Staff and administrator access to the NMC portal.'),
        if (auth.errorMessage != null) ErrorBanner(auth.errorMessage!),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabeledField(
                  label: 'Email address',
                  controller: _email,
                  hint: 'name@nmc.com.bh',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  hasError: auth.highlightFields,
                  onChanged: (_) => auth.clearError(),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Enter your email address';
                    if (!value.contains('@')) return 'Enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Password',
                  controller: _password,
                  hint: 'Enter your password',
                  obscure: true,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  hasError: auth.highlightFields,
                  onChanged: (_) => auth.clearError(),
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your password' : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: LinkText('Forgot password?', onTap: () {
            auth.clearError();
            context.go('/forgot-password');
          }),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: auth.busy ? null : _submit,
          child: auth.busy ? const ButtonSpinner() : const Text('Sign in'),
        ),
        const SizedBox(height: 12),
        const HelperText(
          "You'll be taken to your branch bookings or the administration panel, "
          'depending on your account.',
        ),
      ],
    );
  }
}