import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:nmc_panel/data/repositories/lookup_repository.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/util/helpers/slot_rules.dart';

enum BookingSortColumn {
  customer,
  appointment,
  date,
  status,
}

class BookingsController extends ChangeNotifier {
  BookingsController({
    required this.branchId,
    required this.lookups,
  }) {
    _listen();
  }

  static const pageSize = 8;

  final String branchId;
  final LookupRepository lookups;

  final _raw = <BookingType, List<Booking>>{};
  final _subs = <StreamSubscription<dynamic>>[];
  int _gen = 0;
  bool _disposed = false;

  List<BookingView> all = const [];
  bool loading = true;
  String? error;

  DateTime? from;
  DateTime? to;
  BookingStatus? status;
  String query = '';
  int page = 0;

  BookingSortColumn sortColumn = BookingSortColumn.date;
  bool sortAscending = false;

  void _listen() {
    for (final type in BookingType.values) {
      _subs.add(
        FirebaseFirestore.instance
            .collection(type.collection)
            .where('branchId', isEqualTo: branchId)
            .snapshots()
            .listen(
          (snap) {
            _raw[type] = [
              for (final d in snap.docs)
                Booking.fromDoc(type, d),
            ];
            _rebuild();
          },
          onError: (_) {
            error =
                'Could not load bookings. Check your connection and Firestore rules.';
            loading = false;
            notifyListeners();
          },
        ),
      );
    }
  }

  Future<void> _rebuild() async {
    if (_raw.length < BookingType.values.length) return;

    final gen = ++_gen;
    final bookings = _raw.values.expand((list) => list).toList();
    final views = List<BookingView>.of(
      await Future.wait(bookings.map(lookups.enrich)),
    );

    if (_disposed || gen != _gen) return;

    all = views;
    loading = false;
    error = null;

    if (page >= pageCount) page = pageCount - 1;
    notifyListeners();
  }

  bool _inRange(DateTime d) {
    final day = dateOnly(d);

    if (from != null && day.isBefore(dateOnly(from!))) return false;
    if (to != null && day.isAfter(dateOnly(to!))) return false;
    return true;
  }

  List<BookingView> get inRange =>
      all.where((v) => _inRange(v.booking.scheduledAt)).toList();

  List<BookingView> get filtered {
    final q = query.trim().toLowerCase();

    final result = inRange.where((v) {
      final matchesStatus =
          status == null || v.booking.status == status;
      final matchesQuery =
          q.isEmpty || v.searchText.contains(q);

      return matchesStatus && matchesQuery;
    }).toList();

    result.sort((a, b) {
      int comparison;

      switch (sortColumn) {
        case BookingSortColumn.customer:
          comparison = a.customerName
              .toLowerCase()
              .compareTo(b.customerName.toLowerCase());

          if (comparison == 0) {
            comparison =
                a.booking.ref.compareTo(b.booking.ref);
          }

          break;
        case BookingSortColumn.appointment:
          comparison = a.booking.type.label
              .toLowerCase()
              .compareTo(b.booking.type.label.toLowerCase());

          if (comparison == 0) {
            comparison = a.vehicle
                .toLowerCase()
                .compareTo(b.vehicle.toLowerCase());
          }

          break;
        case BookingSortColumn.date:
          comparison = a.booking.scheduledAt
              .compareTo(b.booking.scheduledAt);
          break;
        case BookingSortColumn.status:
          comparison = a.booking.status.label
              .compareTo(b.booking.status.label);
          break;
      }

      return sortAscending ? comparison : -comparison;
    });

    return result;
  }

  int count(BookingStatus? s) => inRange
      .where((v) => s == null || v.booking.status == s)
      .length;

  int get pageCount =>
      max(1, (filtered.length / pageSize).ceil());

  List<BookingView> get pageItems {
    final f = filtered;
    final start = page * pageSize;

    if (start >= f.length) return const [];
    return f.sublist(
      start,
      min(f.length, start + pageSize),
    );
  }

  void setSort(BookingSortColumn column) {
    if (sortColumn == column) {
      sortAscending = !sortAscending;
    } else {
      sortColumn = column;
      sortAscending = true;
    }

    page = 0;
    notifyListeners();
  }

  void setFrom(DateTime? d) => _set(() => from = d);
  void setTo(DateTime? d) => _set(() => to = d);
  void setStatus(BookingStatus? s) => _set(() => status = s);
  void setQuery(String q) => _set(() => query = q);

  void setPage(int p) {
    page = p;
    notifyListeners();
  }

  void _set(VoidCallback change) {
    change();
    page = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    for (final s in _subs) {
      s.cancel();
    }

    super.dispose();
  }
}