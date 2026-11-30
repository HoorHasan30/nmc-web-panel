import 'package:flutter/material.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:provider/provider.dart';

const _titleStyle = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w700,
  color: TAppColors.primary,
);

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user == null) return const SizedBox.shrink();

    return Align(
  alignment: Alignment.topLeft,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Account', style: _titleStyle),
      const SizedBox(height: 12),
      Container(
        width: 600,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: TPanelColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Staff Information',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _Row('Name', user.fullName),
            _Row('Email', user.email),
            _Row('Phone', user.phone),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Role, branch and profile changes are managed by '
              'your administrator.',
              style: TextStyle(
                fontSize: 11,
                color: TPanelColors.muted,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: TPanelColors.border),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: TPanelColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}