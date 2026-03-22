import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

@immutable
class RatingEntry {
  const RatingEntry({
    required this.id,
    required this.targetId,
    required this.targetLabel,
    required this.stars,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String targetId;
  final String targetLabel;
  final int stars;
  final String? comment;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'targetId': targetId,
      'targetLabel': targetLabel,
      'stars': stars,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RatingEntry.fromJson(Map<String, dynamic> json) {
    return RatingEntry(
      id: json['id'] as String,
      targetId: (json['targetId'] as String?) ?? '',
      targetLabel: (json['targetLabel'] as String?) ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class RatingsStore extends ChangeNotifier {
  static const String _boxName = 'ratings';
  static const String _key = 'ratings_v1';

  Box<String>? _box;
  final List<RatingEntry> _items = [];

  List<RatingEntry> get items => List.unmodifiable(_items);

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
    await _load();
  }

  Future<void> _load() async {
    final raw = _box?.get(_key);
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
      ..addAll(decoded.whereType<Map>().map((e) => RatingEntry.fromJson(e.cast<String, dynamic>())));
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_items.map((e) => e.toJson()).toList());
    await _box?.put(_key, raw);
  }

  Future<void> add({required String targetId, required String targetLabel, required int stars, String? comment}) async {
    final s = stars.clamp(1, 5);
    final now = DateTime.now();
    _items.insert(
      0,
      RatingEntry(
        id: 'rate_${now.millisecondsSinceEpoch}',
        targetId: targetId,
        targetLabel: targetLabel,
        stars: s,
        comment: comment?.trim().isEmpty == true ? null : comment,
        createdAt: now,
      ),
    );
    await _save();
    notifyListeners();
  }
}
