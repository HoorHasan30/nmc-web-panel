import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';

/// Placeholder: the next step builds the stat cards, filters and table.
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bookings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: TAppColors.primary)),
        SizedBox(height: 12),
        Text('Branch bookings will be listed here.',
            style: TextStyle(fontSize: 13, color: TPanelColors.muted)),
      ],
    );
  }
}