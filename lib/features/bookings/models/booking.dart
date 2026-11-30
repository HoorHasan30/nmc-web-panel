import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingType {
  service('serviceBookings', 'service', 'Service'),
  testDrive('testDriveBookings', 'testDrive', 'Test drive');

  const BookingType(this.collection, this.key, this.label);

  final String collection;
  final String key; // used in slot ids, URLs and notification fields
  final String label;

  static BookingType? fromKey(String? key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return null;
  }
}

enum BookingStatus {
  pending('pending', 'Pending', 'Pending'),
  confirmed('confirmed', 'Confirmed', 'Confirmed'),
  completed('completed', 'Completed', 'Done'),
  cancelled('cancelled', 'Cancelled', 'Cancelled');

  const BookingStatus(this.id, this.label, this.chipLabel);

  final String id;
  final String label;
  final String chipLabel;

  bool get isOpen => this == pending || this == confirmed;

  static BookingStatus fromId(String? id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return pending;
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.type,
    required this.ref,
    required this.branchId,
    required this.userId,
    required this.status,
    required this.scheduledAt,
    required this.slotId,
    this.vehicleId,
    this.customerVehicleId,
    this.serviceTypeIds = const [],
    this.staffNotes,
    this.updatedBy,
    this.updatedAt,
  });

  final String id;
  final BookingType type;
  final String ref;
  final String branchId;
  final String userId;
  final BookingStatus status;
  final DateTime scheduledAt;
  final String slotId;
  final String? vehicleId; // test drives
  final String? customerVehicleId; // services
  final List<String> serviceTypeIds;
  final String? staffNotes;
  final String? updatedBy;
  final DateTime? updatedAt;

  factory Booking.fromDoc(BookingType type, DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Booking(
      id: doc.id,
      type: type,
      ref: (d['bookingRef'] as String?) ?? '#${doc.id}',
      branchId: (d['branchId'] as String?) ?? '',
      userId: (d['userId'] as String?) ?? '',
      status: BookingStatus.fromId(d['statusId'] as String?),
      scheduledAt: (d['scheduledAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      slotId: (d['slotId'] as String?) ?? '',
      vehicleId: d['vehicleId'] as String?,
      customerVehicleId: d['customerVehicleId'] as String?,
      serviceTypeIds: [for (final e in (d['serviceTypeIds'] as List? ?? const [])) e.toString()],
      staffNotes: d['staffNotes'] as String?,
      updatedBy: d['updatedBy'] as String?,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// A booking plus the names the screens need (customer, vehicle, services).
class BookingView {
  const BookingView({
    required this.booking,
    required this.customerName,
    required this.phone,
    required this.vehicle,
    this.vehicleNote,
    this.services = const [],
  });

  final Booking booking;
  final String customerName;
  final String phone;
  final String vehicle; // "Honda Civic"
  final String? vehicleNote; // "Pre-owned" or "Plate 12345"
  final List<String> services;

  String get vehicleLine => vehicleNote == null ? vehicle : '$vehicle · $vehicleNote';

  String get appointmentDetail => services.isEmpty
      ? booking.type.label
      : '${booking.type.label} · ${services.join(', ')}';

  String get searchText => '$customerName ${booking.ref} $vehicle $phone'.toLowerCase();
}