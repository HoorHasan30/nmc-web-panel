const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// "Oct"
String monthShort(DateTime d) => _months[d.month - 1];

// 2026-10-10 -> "10 Oct 2026"
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

// 9:05 -> "9:05"
String formatTime(DateTime d) =>'${d.hour}:${d.minute.toString().padLeft(2, '0')}';