class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.type,
    required this.openingTime,
    required this.closingTime,
    required this.workingDays,
    required this.closedDates,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
    required this.location,
  });

  final String id;
  final String name;
  final String type;
  final String openingTime; // "09:00"
  final String closingTime; // "17:00"
  final List<int> workingDays; // Sunday = 1 ... Saturday = 7
  final List<String> closedDates; // "2026-12-16" (same format as dayKey)
  final String phoneNumber;
  final double latitude;
  final double longitude;
  final String location;

  /// [id] is the Firestore document id, [d] is `doc.data()`.
  factory Branch.fromMap(String id, Map<String, dynamic> d) => Branch(
        id: id,
        name: (d['name'] as String?) ?? '',
        type: (d['type'] as String?) ?? '',
        openingTime: (d['openingTime'] as String?) ?? '09:00',
        closingTime: (d['closingTime'] as String?) ?? '17:00',
        workingDays: ((d['workingDays'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        closedDates: ((d['closedDates'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        phoneNumber: (d['phoneNumber'] as String?) ?? '',
        latitude: (d['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (d['longitude'] as num?)?.toDouble() ?? 0,
        location: (d['location'] as String?) ?? '',
      );
}