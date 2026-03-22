import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class OnboardingStore extends ChangeNotifier {
  static const String _boxName = 'app_prefs';
  static const String _key = 'onboarding_seen_v1';

  Box? _box;
  bool _seen = false;

  bool get seen => _seen;

  Future<void> init() async {
    _box ??= await Hive.openBox(_boxName);
    _seen = (_box?.get(_key) as bool?) ?? false;
    notifyListeners();
  }

  Future<void> markSeen() async {
    if (_seen) return;
    _seen = true;
    await _box?.put(_key, true);
    notifyListeners();
  }
}
