import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AuthStore extends ChangeNotifier {
  static const String _boxName = 'session';
  static const String _keyLoggedIn = 'logged_in_v1';
  static const String _keyEmail = 'email_v1';
  static const String _keyRole = 'role_v1';
  static const String _keyDriverTruckIds = 'driver_truck_ids_v1';

  Box? _box;

  bool _loggedIn = false;
  String? _email;
  String _role = 'client';
  List<String> _driverTruckIds = const [];

  bool get loggedIn => _loggedIn;
  String? get email => _email;
  String get role => _role;
  List<String> get driverTruckIds => List.unmodifiable(_driverTruckIds);

  Future<void> init() async {
    _box ??= await Hive.openBox(_boxName);
    _loggedIn = (_box?.get(_keyLoggedIn) as bool?) ?? false;
    _email = _box?.get(_keyEmail) as String?;
    _role = (_box?.get(_keyRole) as String?) ?? 'client';
    final raw = _box?.get(_keyDriverTruckIds);
    if (raw is List) {
      _driverTruckIds = raw.whereType<String>().toList();
    } else {
      _driverTruckIds = const [];
    }
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
    required String role,
    required List<String> driverTruckIds,
  }) async {
    // MVP local: pas de backend.
    // On valide juste une saisie minimale.
    if (email.trim().isEmpty) throw Exception('Email requis');
    if (password.trim().length < 4) throw Exception('Mot de passe trop court');

    final r = role.trim().toLowerCase();
    if (r != 'client' && r != 'driver') throw Exception('Rôle invalide');
    if (r == 'driver' && driverTruckIds.isEmpty) {
      throw Exception('Sélectionne au moins un camion');
    }

    _loggedIn = true;
    _email = email.trim();
    _role = r;
    _driverTruckIds = List<String>.from(driverTruckIds);
    await _box?.put(_keyLoggedIn, true);
    await _box?.put(_keyEmail, _email);
    await _box?.put(_keyRole, _role);
    await _box?.put(_keyDriverTruckIds, _driverTruckIds);
    notifyListeners();
  }

  Future<void> logout() async {
    _loggedIn = false;
    _email = null;
    _role = 'client';
    _driverTruckIds = const [];
    await _box?.put(_keyLoggedIn, false);
    await _box?.delete(_keyEmail);
    await _box?.delete(_keyRole);
    await _box?.delete(_keyDriverTruckIds);
    notifyListeners();
  }
}
