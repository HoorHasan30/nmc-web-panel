import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/nmc_logo.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:provider/provider.dart';

class StaffShell extends StatelessWidget {
  const StaffShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final branch = user?.branchName ?? 'NMC';
    final section = location.startsWith('/staff/account') ? 'Account' : 'Bookings';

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
                const SizedBox(
                  width: 168,
                  child: Align(alignment: Alignment.centerLeft, child: NmcLogo(height: 30)),
                ),
                Text('$branch Branch · $section',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                const Spacer(),
                Text(formatDate(DateTime.now()),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 184,
                  decoration: const BoxDecoration(
                    border: Border(right: BorderSide(color: TPanelColors.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text('STAFF',
                            style: TextStyle(
                                fontSize: 10, letterSpacing: 0.8, color: TPanelColors.muted)),
                      ),
                      _NavItem(
                        label: 'Bookings',
                        selected: section == 'Bookings',
                        onTap: () => context.go('/staff/bookings'),
                      ),
                      _NavItem(
                        label: 'Account',
                        selected: section == 'Account',
                        onTap: () => context.go('/staff/account'),
                      ),
                      const Spacer(),
                      if (user?.branchName != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text('${user!.branchName} branch',
                              style: const TextStyle(fontSize: 11, color: TPanelColors.muted)),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: child,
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

class _NavItem extends StatelessWidget {
  const _NavItem({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected ? TPanelColors.navSelected : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}