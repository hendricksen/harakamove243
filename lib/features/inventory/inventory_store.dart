import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class InventoryStore extends ChangeNotifier {
  InventoryStore();

  static const String _boxName = 'inventory';
  static const String _keyCartons = 'cartons_v1';

  Box<String>? _box;
  final List<Carton> _cartons = [];

  List<Carton> get cartons => List.unmodifiable(_cartons);

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
    await _load();
  }

  Future<void> _load() async {
    final raw = _box?.get(_keyCartons);
    if (raw == null || raw.isEmpty) {
      _cartons
        ..clear()
        ..addAll(_seed());
      await _save();
      notifyListeners();
      return;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      _cartons
        ..clear()
        ..addAll(_seed());
      await _save();
      notifyListeners();
      return;
    }

    _cartons
      ..clear()
      ..addAll(decoded.map((e) => Carton.fromJson(e as Map<String, dynamic>)));
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_cartons.map((c) => c.toJson()).toList());
    await _box?.put(_keyCartons, raw);
  }

  Future<void> addCarton({required String code, String? label}) async {
    final exists = _cartons.any((c) => c.code == code);
    if (exists) return;

    _cartons.insert(
      0,
      Carton(
        code: code,
        label: label ?? 'Carton',
        createdAt: DateTime.now(),
        items: const [],
        photoPaths: const [],
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> addItem({required String cartonCode, required InventoryItem item}) async {
    final idx = _cartons.indexWhere((c) => c.code == cartonCode);
    if (idx < 0) return;

    final c = _cartons[idx];
    final updated = c.copyWith(items: [item, ...c.items]);
    _cartons[idx] = updated;
    await _save();
    notifyListeners();
  }

  Future<void> addPhotoPath({required String cartonCode, required String path}) async {
    final idx = _cartons.indexWhere((c) => c.code == cartonCode);
    if (idx < 0) return;

    final c = _cartons[idx];
    final updated = c.copyWith(photoPaths: [path, ...c.photoPaths]);
    _cartons[idx] = updated;
    await _save();
    notifyListeners();
  }

  Carton? findByCode(String code) {
    final idx = _cartons.indexWhere((c) => c.code == code);
    if (idx < 0) return null;
    return _cartons[idx];
  }

  List<Carton> _seed() {
    return [
      Carton(
        code: 'KM-204',
        label: 'Cuisine',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        items: const [
          InventoryItem(name: 'Assiettes', quantity: 12, location: 'Cuisine', createdAt: null),
          InventoryItem(name: 'Verres', quantity: 8, location: 'Cuisine', createdAt: null),
        ],
        photoPaths: const [],
      ),
      Carton(
        code: 'KM-105',
        label: 'Salon',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        items: const [
          InventoryItem(name: 'Coussins', quantity: 4, location: 'Salon', createdAt: null),
        ],
        photoPaths: const [],
      ),
    ];
  }
}

@immutable
class Carton {
  const Carton({
    required this.code,
    required this.label,
    required this.createdAt,
    required this.items,
    required this.photoPaths,
  });

  final String code;
  final String label;
  final DateTime? createdAt;
  final List<InventoryItem> items;
  final List<String> photoPaths;

  Carton copyWith({
    String? code,
    String? label,
    DateTime? createdAt,
    List<InventoryItem>? items,
    List<String>? photoPaths,
  }) {
    return Carton(
      code: code ?? this.code,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      photoPaths: photoPaths ?? this.photoPaths,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'label': label,
      'createdAt': createdAt?.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'photoPaths': photoPaths,
    };
  }

  factory Carton.fromJson(Map<String, dynamic> json) {
    return Carton(
      code: json['code'] as String,
      label: (json['label'] as String?) ?? 'Carton',
      createdAt: (json['createdAt'] as String?) == null ? null : DateTime.tryParse(json['createdAt'] as String),
      items: ((json['items'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => InventoryItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
      photoPaths: ((json['photoPaths'] as List?) ?? const []).whereType<String>().toList(),
    );
  }
}

@immutable
class InventoryItem {
  const InventoryItem({
    required this.name,
    required this.quantity,
    required this.location,
    required this.createdAt,
  });

  final String name;
  final int quantity;
  final String? location;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'location': location,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      name: (json['name'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      location: json['location'] as String?,
      createdAt: (json['createdAt'] as String?) == null ? null : DateTime.tryParse(json['createdAt'] as String),
    );
  }
}
