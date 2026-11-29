import 'package:flutter/material.dart';
import 'package:nmc_panel/common/widgets/nmc_logo.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:provider/provider.dart';

/// Placeholder admin landing page (no admin designs yet).
class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: TPanelColors.border)),
            ),
            child: Row(
              children: [
                const NmcLogo(height: 30),
                const SizedBox(width: 24),
                const Text('Administration panel',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                const Spacer(),
                SizedBox(
                  width: 100,
                  child: OutlinedButton(
                    onPressed: () => context.read<AuthController>().signOut(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(36),
                      foregroundColor: TAppColors.cancel,
                      side: const BorderSide(color: TAppColors.cancel),
                    ),
                    child: const Text('Logout', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, ${user?.firstName ?? ''}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700, color: TAppColors.primary)),
                  const SizedBox(height: 8),
                  const Text(
                      'Administration screens (staff, branches, reports) will be added here.',
                      style: TextStyle(fontSize: 13, color: TPanelColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}