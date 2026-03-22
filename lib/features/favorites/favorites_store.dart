import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritesStore extends ChangeNotifier {
  static const String _boxName = 'favorites';
  static const String _key = 'truck_ids_v1';

  Box<String>? _box;
  final Set<String> _truckIds = {};

  List<String> get truckIds => List.unmodifiable(_truckIds);
  int get count => _truckIds.length;

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
    await _load();
  }

  bool contains(String truckId) => _truckIds.contains(truckId);

  Future<void> _load() async {
    final raw = _box?.get(_key);
    if (raw == null || raw.isEmpty) {
      _truckIds
        ..clear()
        ..addAll(const <String>[]);
      notifyListeners();
      return;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      _truckIds.clear();
      notifyListeners();
      return;
    }

    _truckIds
      ..clear()
      ..addAll(decoded.whereType<String>());
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_truckIds.toList());
    await _box?.put(_key, raw);
  }

  Future<void> toggle(String truckId) async {
    final id = truckId.trim();
    if (id.isEmpty) return;

    if (_truckIds.contains(id)) {
      _truckIds.remove(id);
    } else {
      _truckIds.add(id);
    }

    await _save();
    notifyListeners();
  }

  Future<void> remove(String truckId) async {
    if (!_truckIds.remove(truckId)) return;
    await _save();
    notifyListeners();
  }

  Future<void> clear() async {
    if (_truckIds.isEmpty) return;
    _truckIds.clear();
    await _save();
    notifyListeners();
  }
}
