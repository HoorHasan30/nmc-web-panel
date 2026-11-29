import 'package:nmc_panel/features/branches/models/branch.dart';

const slotMinutes = 60; // length of one slot
const slotCapacity = 2; // bookings per slot per booking type
const _daysAhead = 10; // how many days ahead a customer can book

/// Sunday = 1 ... Saturday = 7
int appWeekday(DateTime d) => d.weekday % 7 + 1;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime slotDateTime(DateTime day, String slot) {
  final p = slot.split(':');
  return DateTime(day.year, day.month, day.day, int.parse(p[0]), int.parse(p[1]));
}

/// "09:00"
String slotLabel(DateTime d) =>'${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

int _min(String t) {
  final p = t.split(':');
  return (int.tryParse(p[0]) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
}

/// A working weekday and not a holiday.
bool isOpenDay(Branch b, DateTime day) =>
    b.workingDays.contains(appWeekday(day)) && !b.closedDates.contains(dayKey(day));

List<String> generateSlots(Branch b, DateTime day, {DateTime? now}) {
  if (!isOpenDay(b, day)) return const [];

  final open = _min(b.openingTime);
  final close = _min(b.closingTime);
  final limit = (now ?? DateTime.now()).add(const Duration(hours: 1));

  final out = <String>[];
  for (var m = open; m + slotMinutes <= close; m += slotMinutes) {
    final label =
        '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    if (slotDateTime(day, label).isAfter(limit)) out.add(label);
  }
  return out;
}

List<DateTime> bookableDays(Branch b, {DateTime? now}) {
  final n = now ?? DateTime.now();
  return [
    for (var i = 0; i < _daysAhead; i++)
      if (generateSlots(b, DateTime(n.year, n.month, n.day + i), now: n).isNotEmpty)
        DateTime(n.year, n.month, n.day + i),
  ];
}