import 'package:flutter/material.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (status) {
      case BookingStatus.pending:
        bg = TAppColors.pendingBackground;
        fg = TAppColors.text;
      case BookingStatus.confirmed:
        bg = TAppColors.confirmedBackground;
        fg = TAppColors.confirmed;
      case BookingStatus.cancelled:
        bg = TAppColors.cancelledBackground;
        fg = TAppColors.cancel;
      case BookingStatus.completed:
        bg = TAppColors.done;
        fg = TAppColors.text;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: status == BookingStatus.completed
            ? Border.all(color: TPanelColors.border)
            : null,
      ),
      child: Text(status.chipLabel,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
    );
  }
}