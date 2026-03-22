import 'inventory_store.dart';

sealed class VoiceParser {
  static InventoryItem? parse(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;

    // Extremely simple MVP parser.
    // Examples:
    // - "Ajouter trois chaises en bois dans Salon"
    // - "Ajouter 3 chaises dans Cuisine"

    final normalized = text.toLowerCase();

    int quantity = 1;
    final digitMatch = RegExp(r'\b(\d+)\b').firstMatch(normalized);
    if (digitMatch != null) {
      quantity = int.tryParse(digitMatch.group(1) ?? '1') ?? 1;
    } else {
      const words = {
        'un': 1,
        'une': 1,
        'deux': 2,
        'trois': 3,
        'quatre': 4,
        'cinq': 5,
        'six': 6,
        'sept': 7,
        'huit': 8,
        'neuf': 9,
        'dix': 10,
      };
      for (final e in words.entries) {
        if (normalized.contains(' ${e.key} ') || normalized.startsWith('${e.key} ') || normalized.endsWith(' ${e.key}')) {
          quantity = e.value;
          break;
        }
      }
    }

    String? location;
    final locMatch = RegExp(r'\bdans\s+([\w\s\-]+)$', caseSensitive: false).firstMatch(text);
    if (locMatch != null) {
      location = (locMatch.group(1) ?? '').trim();
      if (location.isEmpty) location = null;
    }

    var name = text;
    name = name.replaceAll(RegExp(r'\bajouter\b', caseSensitive: false), '').trim();
    name = name.replaceAll(RegExp(r'\b\d+\b'), '').trim();
    name = name.replaceAll(RegExp(r'\bdans\b.*$', caseSensitive: false), '').trim();

    if (name.isEmpty) return null;

    return InventoryItem(
      name: _capitalize(name),
      quantity: quantity,
      location: location,
      createdAt: DateTime.now(),
    );
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
