import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/common/widgets/nmc_logo.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:provider/provider.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';
import 'package:nmc_panel/common/widgets/app_small_btn.dart';

class StaffShell extends StatelessWidget {
  const StaffShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final branch = user?.branchName ?? 'NMC';
    final section = location.startsWith('/staff/account')
        ? 'Account'
        : 'Bookings';

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 184,
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: TPanelColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 80,
                  alignment: Alignment.center,
                  child: const NmcLogo(width: 180),
                ),
                const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 8)),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: AppSmallButton(
                    label: 'Logout',
                    type: AppButtonType.outlined,
                    color: TAppColors.cancel,
                    onPressed: () => context.read<AuthController>().signOut(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: TPanelColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Staff - $branch Branch · $section',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        formatDate(DateTime.now()),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
