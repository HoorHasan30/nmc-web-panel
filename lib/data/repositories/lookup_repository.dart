import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/features/branches/models/branch.dart';

class CustomerInfo {
  const CustomerInfo(this.name, this.phone);
  final String name;
  final String phone;
}

class VehicleInfo {
  const VehicleInfo(this.name, this.note);
  final String name;
  final String? note;
}

class ServiceTypeOption {
  const ServiceTypeOption(this.id, this.name);
  final String id;
  final String name;
}

/// Reads the documents a booking points to (customer, vehicle, make, service
/// types, branch). Every document is read once and cached.
class LookupRepository {
  LookupRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final _docs = <String, Future<Map<String, dynamic>>>{};

  /// Never throws: a missing or unreadable document comes back empty.
  Future<Map<String, dynamic>> _doc(String path) => _docs.putIfAbsent(path, () async {
        try {
          final snap = await _db.doc(path).get();
          return snap.data() ?? <String, dynamic>{};
        } catch (_) {
          return <String, dynamic>{};
        }
      });

  static String _sentence(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  static String _unslug(String s) => _sentence(s.replaceAll('-', ' ').replaceAll('_', ' '));

  Future<CustomerInfo> customer(String uid) async {
    final d = await _doc('users/$uid');
    final name = '${d['firstName'] ?? ''} ${d['lastName'] ?? ''}'.trim();
    return CustomerInfo(name, (d['phone'] as String?) ?? '');
  }

  Future<String> _makeName(Object? makeId) async {
    if (makeId is! String || makeId.isEmpty) return '';
    return ((await _doc('vehicleMakes/$makeId'))['name'] as String?) ?? '';
  }

  Future<VehicleInfo> _vehicle(Map<String, dynamic> d, String? note) async {
    final make = (d['make'] as String?) ?? await _makeName(d['makeId']);
    final name = '$make ${d['model'] ?? ''}'.trim();
    return VehicleInfo(name.isEmpty ? 'Vehicle' : name, note);
  }

  /// Test drives point at the showroom catalogue (vehicles/{id}).
  Future<VehicleInfo> catalogVehicle(String? id) async {
    if (id == null) return const VehicleInfo('Vehicle', null);
    final d = await _doc('vehicles/$id');
    final condition = d['condition'] as String?;
    return _vehicle(d, condition == null || condition.isEmpty ? null : _sentence(condition));
  }

  /// Services point at the customer's own car (users/{uid}/vehicles/{id}).
  Future<VehicleInfo> customerVehicle(String uid, String? vid) async {
    if (vid == null) return const VehicleInfo('Vehicle', null);
    final d = await _doc('users/$uid/vehicles/$vid');
    final plate = d['plateNumber'] as String?;
    return _vehicle(d, plate == null || plate.isEmpty ? null : 'Plate $plate');
  }

  Future<String> _serviceTypeName(String id) async {
    final d = await _doc('serviceTypes/$id');
    return (d['serviceName'] as String?) ?? _unslug(id);
  }

  Future<List<String>> serviceTypeNames(List<String> ids) =>
      Future.wait(ids.map(_serviceTypeName));

  Future<List<ServiceTypeOption>> allServiceTypes() async {
    final snap = await _db.collection('serviceTypes').get();
    final list = [
      for (final d in snap.docs)
        ServiceTypeOption(d.id, (d.data()['serviceName'] as String?) ?? _unslug(d.id)),
    ];
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  final _branches = <String, Future<Branch?>>{};

  Future<Branch?> branch(String id) => _branches.putIfAbsent(id, () async {
        final d = await _doc('branches/$id');
        return d.isEmpty ? null : Branch.fromMap(id, d);
      });

  Future<BookingView> enrich(Booking b) async {
    final person = await customer(b.userId);
    final isService = b.type == BookingType.service;
    final vehicle = isService
        ? await customerVehicle(b.userId, b.customerVehicleId)
        : await catalogVehicle(b.vehicleId);
    final services = isService ? await serviceTypeNames(b.serviceTypeIds) : const <String>[];
    return BookingView(
      booking: b,
      customerName: person.name.isEmpty ? 'Customer' : person.name,
      phone: person.phone,
      vehicle: vehicle.name,
      vehicleNote: vehicle.note,
      services: services,
    );
  }
}