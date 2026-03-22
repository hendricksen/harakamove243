import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.mine,
    required this.createdAt,
  });

  final String id;
  final String text;
  final bool mine;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'mine': mine,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
      mine: (json['mine'] as bool?) ?? false,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}

@immutable
class ChatThread {
  const ChatThread({
    required this.id,
    required this.truckId,
    required this.truckName,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String truckId;
  final String truckName;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  ChatThread copyWith({
    String? id,
    String? truckId,
    String? truckName,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
  }) {
    return ChatThread(
      id: id ?? this.id,
      truckId: truckId ?? this.truckId,
      truckName: truckName ?? this.truckName,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.first;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'truckId': truckId,
      'truckName': truckName,
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages.map((e) => e.toJson()).toList(),
    };
  }

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    final msgs = ((json['messages'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => ChatMessage.fromJson(e.cast<String, dynamic>()))
        .toList();

    return ChatThread(
      id: (json['id'] as String?) ?? '',
      truckId: (json['truckId'] as String?) ?? '',
      truckName: (json['truckName'] as String?) ?? 'Chauffeur',
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime.now(),
      messages: msgs,
    );
  }
}

class ChatStore extends ChangeNotifier {
  ChatStore();

  static const String _boxName = 'chat';
  static const String _keyThreads = 'threads_v1';

  Box<String>? _box;
  final List<ChatThread> _threads = [];

  List<ChatThread> get threads {
    final items = List<ChatThread>.from(_threads);
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(items);
  }

  Future<void> init() async {
    _box ??= await Hive.openBox<String>(_boxName);
    await _load();
  }

  Future<void> _load() async {
    final raw = _box?.get(_keyThreads);
    if (raw == null || raw.isEmpty) {
      _threads
        ..clear()
        ..addAll(_seed());
      await _save();
      notifyListeners();
      return;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      _threads
        ..clear()
        ..addAll(_seed());
      await _save();
      notifyListeners();
      return;
    }

    _threads
      ..clear()
      ..addAll(decoded.whereType<Map>().map((e) => ChatThread.fromJson(e.cast<String, dynamic>())));
    notifyListeners();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_threads.map((e) => e.toJson()).toList());
    await _box?.put(_keyThreads, raw);
  }

  ChatThread? findByTruckId(String truckId) {
    final idx = _threads.indexWhere((t) => t.truckId == truckId);
    if (idx < 0) return null;
    return _threads[idx];
  }

  Future<ChatThread> openThread({required String truckId, required String truckName}) async {
    final existingIdx = _threads.indexWhere((t) => t.truckId == truckId);
    if (existingIdx >= 0) {
      return _threads[existingIdx];
    }

    final now = DateTime.now();
    final t = ChatThread(
      id: 'c_${now.millisecondsSinceEpoch}',
      truckId: truckId,
      truckName: truckName,
      updatedAt: now,
      messages: const [],
    );

    _threads.insert(0, t);
    await _save();
    notifyListeners();
    return t;
  }

  Future<void> sendMessage({required String threadId, required String text, required bool mine}) async {
    final idx = _threads.indexWhere((t) => t.id == threadId);
    if (idx < 0) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    final msg = ChatMessage(
      id: 'm_${now.microsecondsSinceEpoch}',
      text: trimmed,
      mine: mine,
      createdAt: now,
    );

    final old = _threads[idx];
    final updated = old.copyWith(
      updatedAt: now,
      messages: [msg, ...old.messages],
    );

    _threads[idx] = updated;
    await _save();
    notifyListeners();

    if (mine) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await sendMessage(threadId: threadId, text: 'Bien reçu. Je te confirme dans 2 minutes.', mine: false);
    }
  }

  List<ChatThread> _seed() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'c_seed_1',
        truckId: 't1',
        truckName: 'Camion 20m³',
        updatedAt: now.subtract(const Duration(minutes: 18)),
        messages: [
          ChatMessage(id: 'm1', text: 'Bonjour, vous êtes disponible pour demain ?', mine: true, createdAt: now.subtract(const Duration(minutes: 22))),
          ChatMessage(id: 'm2', text: 'Oui, je suis dispo. Quelle adresse de départ ?', mine: false, createdAt: now.subtract(const Duration(minutes: 20))),
          ChatMessage(id: 'm3', text: 'Départ: Gombe. Arrivée: Limete.', mine: true, createdAt: now.subtract(const Duration(minutes: 18))),
        ],
      ),
    ];
  }
}
