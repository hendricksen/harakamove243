import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../logistics/trucks_store.dart';

@immutable
class ReservationInventoryItem {
  const ReservationInventoryItem({
    required this.name,
    required this.quantity,
    required this.description,
    required this.photoPaths,
  });

  final String name;
  final int quantity;
  final String? description;
  final List<String> photoPaths;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'description': description,
      'photoPaths': photoPaths,
    };
  }

  factory ReservationInventoryItem.fromJson(Map<String, dynamic> json) {
    return ReservationInventoryItem(
      name: (json['name'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      description: json['description'] as String?,
      photoPaths: ((json['photoPaths'] as List?) ?? const []).whereType<String>().toList(),
    );
  }
}

@immutable
class Reservation {
  const Reservation({
    required this.id,
    required this.truckId,
    required this.truckName,
    required this.createdBy,
    required this.priceTotal,
    required this.pricePerHour,
    required this.durationHours,
    required this.startAt,
    required this.pickup,
    required this.dropoff,
    required this.createdAt,
    required this.status,
    required this.inventory,
    required this.type,
    required this.pickupLat,
    required this.pickupLng,
  });

  final String id;
  final String truckId;
  final String truckName;
  final String? createdBy;
  final double priceTotal;
  final double pricePerHour;
  final int durationHours;
  final DateTime startAt;
  final String pickup;
  final String dropoff;
  final DateTime createdAt;
  final String status;
  final List<ReservationInventoryItem> inventory;
  final String type;
  final double? pickupLat;
  final double? pickupLng;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'truckId': truckId,
      'truckName': truckName,
      'createdBy': createdBy,
      'priceTotal': priceTotal,
      'pricePerHour': pricePerHour,
      'durationHours': durationHours,
      'startAt': startAt.toIso8601String(),
      'pickup': pickup,
      'dropoff': dropoff,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'inventory': inventory.map((e) => e.toJson()).toList(),
      'type': type,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
    };
  }

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] as String,
      truckId: json['truckId'] as String,
      truckName: (json['truckName'] as String?) ?? 'Camion',
      createdBy: (json['createdBy'] as String?)?.trim().isEmpty == true ? null : (json['createdBy'] as String?),
      priceTotal: (json['priceTotal'] as num?)?.toDouble() ?? 0,
      pricePerHour: (json['pricePerHour'] as num?)?.toDouble() ?? 0,
      durationHours: (json['durationHours'] as num?)?.toInt() ?? 1,
      startAt: DateTime.parse(json['startAt'] as String),
      pickup: (json['pickup'] as String?) ?? '',
      dropoff: (json['dropoff'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: (json['status'] as String?) ?? 'Proposée',
      inventory: ((json['inventory'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ReservationInventoryItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
      type: (json['type'] as String?) ?? 'reservation',
      pickupLat: (json['pickupLat'] as num?)?.toDouble(),
      pickupLng: (json['pickupLng'] as num?)?.toDouble(),
    );
  }

  static Reservation create({
    required Truck truck,
    required String? createdBy,
    required DateTime startAt,
    required int durationHours,
    required String pickup,
    required String dropoff,
    required List<ReservationInventoryItem> inventory,
    required String type,
    required double? pickupLat,
    required double? pickupLng,
  }) {
    final now = DateTime.now();
    final id = 'r_${now.millisecondsSinceEpoch}';
    final total = truck.pricePerHour * durationHours;
    return Reservation(
      id: id,
      truckId: truck.id,
      truckName: truck.name,
      createdBy: createdBy,
      priceTotal: total,
      pricePerHour: truck.pricePerHour,
      durationHours: durationHours,
      startAt: startAt,
      pickup: pickup,
      dropoff: dropoff,
      createdAt: now,
      status: 'Proposée',
      inventory: inventory,
      type: type,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
    );
  }
}

class ReservationsStore extends ChangeNotifier {
  ReservationsStore();

  static const String _boxName = 'reservations';
  static const String _keyList = 'reservations_v1';

  Box<String>? _box;
  final List<Reservation> _items = [];

  List<Reservation> get items => List.unmodifiable(_items);

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
    await _load();
  }

  Future<void> _load() async {
    final raw = _box?.get(_keyList);
    if (raw == null || raw.isEmpty) {
      _items.clear();
      notifyListeners();
      return;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      _items.clear();
      notifyListeners();
      return;
    }

    _items
      ..clear()
      ..addAll(decoded.whereType<Map>().map((e) => Reservation.fromJson(e.cast<String, dynamic>())));
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_items.map((e) => e.toJson()).toList());
    await _box?.put(_keyList, raw);
  }

  Future<void> add(Reservation r) async {
    _items.insert(0, r);
    await _save();
    notifyListeners();
  }

  Future<void> cancel(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final old = _items[idx];
    _items[idx] = Reservation(
      id: old.id,
      truckId: old.truckId,
      truckName: old.truckName,
      createdBy: old.createdBy,
      priceTotal: old.priceTotal,
      pricePerHour: old.pricePerHour,
      durationHours: old.durationHours,
      startAt: old.startAt,
      pickup: old.pickup,
      dropoff: old.dropoff,
      createdAt: old.createdAt,
      status: 'Annulée',
      inventory: old.inventory,
      type: old.type,
      pickupLat: old.pickupLat,
      pickupLng: old.pickupLng,
    );
    await _save();
    notifyListeners();
  }

  Future<void> acceptMission(String id) async => _updateStatus(id, 'En cours');

  Future<void> refuseMission(String id) async => _updateStatus(id, 'Refusée');

  Future<void> completeMission(String id) async => _updateStatus(id, 'Terminée');

  Future<void> _updateStatus(String id, String status) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final old = _items[idx];

    _items[idx] = Reservation(
      id: old.id,
      truckId: old.truckId,
      truckName: old.truckName,
      createdBy: old.createdBy,
      priceTotal: old.priceTotal,
      pricePerHour: old.pricePerHour,
      durationHours: old.durationHours,
      startAt: old.startAt,
      pickup: old.pickup,
      dropoff: old.dropoff,
      createdAt: old.createdAt,
      status: status,
      inventory: old.inventory,
      type: old.type,
      pickupLat: old.pickupLat,
      pickupLng: old.pickupLng,
    );
    await _save();
    notifyListeners();
  }
}
