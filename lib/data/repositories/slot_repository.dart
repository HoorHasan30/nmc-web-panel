import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/features/branches/models/branch.dart';
import 'package:nmc_panel/util/helpers/slot_rules.dart';

/// One document per seat, `slotCapacity` seats per time:
/// {branchId}_{type}_{yyyy-MM-dd}_{HHmm}_{seat}
/// e.g. jcT375xXmuunIBJDJhGH_service_2026-11-28_0900_1
String seatId(String branchId, BookingType type, DateTime day, String label, int seat) =>
    '${branchId}_${type.key}_${dayKey(day)}_${label.replaceAll(':', '')}_$seat';

/// Fields of a seat document the first time it is claimed.
/// CHECK: open one existing document in `slots` and make sure `day`, `time` and
/// `slotTypeId` look exactly like this. If not, change it here (only place).
Map<String, dynamic> newSlotData(
        String branchId, BookingType type, DateTime day, String label) =>
    {
      'branchId': branchId,
      'day': dayKey(day),
      'time': label,
      'slotTypeId': type.key,
      'isBooked': true,
    };

class SlotRepository {
  SlotRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Time labels (e.g. "09:00") on [day] that still have a free seat.
  Future<Set<String>> freeLabels(
      Branch branch, BookingType type, DateTime day, List<String> labels) async {
    final free = <String>{};
    await Future.wait(labels.map((label) async {
      for (var seat = 1; seat <= slotCapacity; seat++) {
        final snap = await _db
            .collection('slots')
            .doc(seatId(branch.id, type, day, label, seat))
            .get();
        if (!snap.exists || snap.data()?['isBooked'] != true) {
          free.add(label);
          return;
        }
      }
    }));
    return free;
  }
}