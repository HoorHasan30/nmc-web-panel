import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:nmc_panel/util/helpers/slot_rules.dart';

String _two(int n) => n.toString().padLeft(2, '0');

/// 9:00 -> "09:00 AM"
String formatTime12(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '${_two(h)}:${_two(d.minute)} ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// "10 Nov 2026 · 09:00 AM"
String formatDateTime(DateTime d) => '${formatDate(d)} · ${formatTime12(d)}';

/// "10 Nov 2026 · 09:00–10:00 AM"
String formatSlotRange(DateTime start) {
  final s = formatTime12(start);
  final e = formatTime12(start.add(const Duration(minutes: slotMinutes)));
  final sameHalf = s.substring(6) == e.substring(6);
  return '${formatDate(start)} · ${sameHalf ? s.substring(0, 5) : s}–$e';
}