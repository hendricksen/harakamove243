import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

@immutable
class InboxNotification {
  const InboxNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'read': read,
    };
  }

  factory InboxNotification.fromJson(Map<String, dynamic> json) {
    return InboxNotification(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      read: (json['read'] as bool?) ?? false,
    );
  }

  InboxNotification copyWith({bool? read}) {
    return InboxNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      read: read ?? this.read,
    );
  }
}

class NotificationsInboxStore extends ChangeNotifier {
  static const String _boxName = 'inbox';
  static const String _key = 'notifications_v1';

  Box<String>? _box;
  final List<InboxNotification> _items = [];

  List<InboxNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((e) => !e.read).length;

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
      ..addAll(decoded.whereType<Map>().map((e) => InboxNotification.fromJson(e.cast<String, dynamic>())));
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_items.map((e) => e.toJson()).toList());
    await _box?.put(_key, raw);
  }

  Future<void> add({required String title, required String body}) async {
    final now = DateTime.now();
    final n = InboxNotification(
      id: 'n_${now.millisecondsSinceEpoch}',
      title: title,
      body: body,
      createdAt: now,
      read: false,
    );
    _items.insert(0, n);
    await _save();
    notifyListeners();
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(read: true);
    }
    await _save();
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    if (_items[idx].read) return;
    _items[idx] = _items[idx].copyWith(read: true);
    await _save();
    notifyListeners();
  }
}
