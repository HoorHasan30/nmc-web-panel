import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nmc_panel/features/authentication/models/app_user.dart';
import 'package:nmc_panel/data/repositories/slot_repository.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/util/formatters/booking_formatter.dart';
import 'package:nmc_panel/util/helpers/slot_rules.dart';

class BookingException implements Exception {
  BookingException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Values of the `type` field of notifications written by staff.
/// CHECK: use the same strings your app uses (your rules mention booking, edit,
/// cancel, reminder, confirmed and record).
class NotifType {
  static const confirmed = 'confirmed';
  static const edit = 'edit';
  static const cancel = 'cancel';
  static const record = 'record';
}

/// Every action is one Firestore transaction: booking + seat documents +
/// customer notification are written together or not at all.
class BookingRepository {
  BookingRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _ref(Booking b) =>
      _db.collection(b.type.collection).doc(b.id);

  DocumentReference<Map<String, dynamic>> _slot(String id) => _db.collection('slots').doc(id);

  Map<String, dynamic> _audit(AppUser by) =>
      {'updatedAt': FieldValue.serverTimestamp(), 'updatedBy': by.uid};

  String _noun(Booking b) =>
      b.type == BookingType.service ? 'service appointment' : 'test drive';

  String _branch(AppUser by) => by.branchName ?? 'the branch';

  /// Re-reads the booking inside the transaction so two staff members cannot
  /// act on the same stale screen.
  Future<Booking> _fresh(Transaction tx, Booking b, {BookingStatus? mustBe}) async {
    final snap = await tx.get(_ref(b));
    if (!snap.exists) throw BookingException('This booking no longer exists.');
    final fresh = Booking.fromDoc(b.type, snap);
    final ok = mustBe != null ? fresh.status == mustBe : fresh.status.isOpen;
    if (!ok) {
      throw BookingException(
          'This booking was changed by someone else (now ${fresh.status.label.toLowerCase()}). '
          'The page has been refreshed.');
    }
    return fresh;
  }

  void _notify(Transaction tx, Booking b,
      {required String type, required String title, required String body}) {
    final idField =
        b.type == BookingType.service ? 'serviceBookingId' : 'testDriveBookingId';
    tx.set(_db.collection('notifications').doc(), {
      'userId': b.userId,
      idField: b.id,
      'type': type,
      'title': title,
      'body': body,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
      'sendAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------- confirm
  Future<void> confirm(BookingView v, AppUser by) => _db.runTransaction((tx) async {
        final b = await _fresh(tx, v.booking, mustBe: BookingStatus.pending);
        tx.update(_ref(b), {'statusId': 'confirmed', ..._audit(by)});
        _notify(tx, b,
            type: NotifType.confirmed,
            title: 'Booking confirmed',
            body: 'Your ${_noun(b)} on ${formatSlotRange(b.scheduledAt)} '
                'at ${_branch(by)} is confirmed.');
      });

  // ----------------------------------------------------------------- cancel
  Future<void> cancel(BookingView v, AppUser by, String reason) =>
      _db.runTransaction((tx) async {
        final b = await _fresh(tx, v.booking);
        DocumentSnapshot<Map<String, dynamic>>? seat;
        if (b.slotId.isNotEmpty) seat = await tx.get(_slot(b.slotId));

        tx.update(_ref(b), {'statusId': 'cancelled', 'staffNotes': reason, ..._audit(by)});
        if (seat != null && seat.exists) tx.update(seat.reference, {'isBooked': false});
        _notify(tx, b,
            type: NotifType.cancel,
            title: 'Booking cancelled',
            body: 'Your ${_noun(b)} on ${formatSlotRange(b.scheduledAt)} '
                'at ${_branch(by)} was cancelled. Reason: $reason');
      });

  // ------------------------------------------------------------- reschedule
  Future<void> reschedule(
    BookingView v,
    AppUser by, {
    required DateTime day,
    required String timeLabel,
    List<String>? serviceTypeIds,
    required String reason,
  }) {
    final seen = v.booking;
    final newStart = slotDateTime(day, timeLabel);

    return _db.runTransaction((tx) async {
      final b = await _fresh(tx, seen);
      if (b.slotId != seen.slotId || b.scheduledAt != seen.scheduledAt) {
        throw BookingException('This booking was moved by someone else. Close and reopen it.');
      }

      // reads first: both seats of the new time, then the old seat
      DocumentSnapshot<Map<String, dynamic>>? chosen;
      var chosenId = '';
      for (var seat = 1; seat <= slotCapacity; seat++) {
        final id = seatId(b.branchId, b.type, day, timeLabel, seat);
        final snap = await tx.get(_slot(id));
        if (chosen == null && (!snap.exists || snap.data()?['isBooked'] != true)) {
          chosen = snap;
          chosenId = id;
        }
      }
      if (chosen == null) {
        throw BookingException('That time was just taken. Pick another time.');
      }
      DocumentSnapshot<Map<String, dynamic>>? old;
      if (b.slotId.isNotEmpty && b.slotId != chosenId) old = await tx.get(_slot(b.slotId));

      // writes
      if (chosen.exists) {
        tx.update(chosen.reference, {'isBooked': true});
      } else {
        tx.set(chosen.reference, newSlotData(b.branchId, b.type, day, timeLabel));
      }
      if (old != null && old.exists) tx.update(old.reference, {'isBooked': false});

      tx.update(_ref(b), {
        'scheduledAt': Timestamp.fromDate(newStart),
        'slotId': chosenId,
        'staffNotes': 'Rescheduled: $reason',
        'serviceTypeIds': ?serviceTypeIds,
        ..._audit(by),
      });
      _notify(tx, b,
          type: NotifType.edit,
          title: 'Booking rescheduled',
          body: 'Your ${_noun(b)} at ${_branch(by)} was moved to '
              '${formatSlotRange(newStart)}. Reason: $reason');
    });
  }

  // --------------------------------------------------------------- complete
  /// Services: writes serviceRecords/{bookingId} and updates the customer's
  /// vehicle mileage. Test drives: only the status (and optional notes).
  Future<void> complete(
    BookingView v,
    AppUser by, {
    int? mileage,
    double? cost,
    String notes = '',
  }) =>
      _db.runTransaction((tx) async {
        final b = await _fresh(tx, v.booking, mustBe: BookingStatus.confirmed);
        final isService = b.type == BookingType.service;

        DocumentSnapshot<Map<String, dynamic>>? car;
        if (isService && mileage != null && b.customerVehicleId != null) {
          car = await tx.get(_db
              .collection('users')
              .doc(b.userId)
              .collection('vehicles')
              .doc(b.customerVehicleId));
        }

        tx.update(_ref(b), {
          'statusId': 'completed',
          'completedAt': FieldValue.serverTimestamp(),
          if (!isService && notes.isNotEmpty) 'staffNotes': notes,
          ..._audit(by),
        });

        if (isService) {
          tx.set(_db.collection('serviceRecords').doc(b.id), {
            'userId': b.userId,
            'serviceBookingId': b.id,
            'branchId': b.branchId,
            'customerVehicleId': b.customerVehicleId,
            'mileage': mileage,
            'cost': cost,
            'notes': notes,
            'createdAt': FieldValue.serverTimestamp(),
            'createdBy': by.uid,
          });
          if (car != null && car.exists) {
            tx.update(car.reference, {
              'mileage': mileage,
              'mileageUpdatedAt': FieldValue.serverTimestamp(),
            });
          }
        }

        _notify(tx, b,
            type: isService ? NotifType.record : NotifType.confirmed,
            title: isService ? 'Service completed' : 'Test drive completed',
            body: isService
                ? 'Your service is complete. The details are now in your service history.'
                : 'Thank you for visiting ${_branch(by)} for your test drive.');
      });

  /// The saved mileage / cost / notes of a completed service (or null).
  Future<Map<String, dynamic>?> serviceRecord(String bookingId) async {
    try {
      final snap = await _db.collection('serviceRecords').doc(bookingId).get();
      return snap.data();
    } catch (_) {
      return null;
    }
  }
}