import 'package:flutter/foundation.dart';

@immutable
class Truck {
  const Truck({
    required this.id,
    required this.name,
    required this.brand,
    required this.plate,
    required this.capacityM3,
    required this.pricePerHour,
    required this.rating,
    required this.lat,
    required this.lng,
    required this.tags,
  });

  final String id;
  final String name;
  final String brand;
  final String plate;
  final double capacityM3;
  final double pricePerHour;
  final double rating;
  final double lat;
  final double lng;
  final List<String> tags;
}

class TrucksStore extends ChangeNotifier {
  final List<Truck> _all = _seed();
  String _query = '';
  String? _selectedId;
  final Set<String> _filters = {};

  String get query => _query;
  String? get selectedId => _selectedId;
  Set<String> get filters => Set.unmodifiable(_filters);

  List<Truck> get visible {
    final q = _query.trim().toLowerCase();
    final hasQuery = q.isNotEmpty;
    final hasFilters = _filters.isNotEmpty;
    if (!hasQuery && !hasFilters) return List.unmodifiable(_all);

    return List.unmodifiable(
      _all.where((t) {
        final queryOk = !hasQuery ||
            t.name.toLowerCase().contains(q) ||
            t.brand.toLowerCase().contains(q) ||
            t.plate.toLowerCase().contains(q) ||
            t.tags.any((e) => e.toLowerCase().contains(q));

        final filtersOk = !hasFilters || _matchFilters(t);
        return queryOk && filtersOk;
      }),
    );
  }

  bool _matchFilters(Truck t) {
    for (final f in _filters) {
      switch (f) {
        case '8m³':
          if (t.capacityM3 != 8) return false;
          break;
        case '12m³':
          if (t.capacityM3 != 12) return false;
          break;
        case '20m³':
          if (t.capacityM3 != 20) return false;
          break;
        case '30m³':
          if (t.capacityM3 != 30) return false;
          break;
        case 'Pro':
          if (!t.tags.any((e) => e.toLowerCase() == 'pro')) return false;
          break;
        case 'Économique':
          if (!t.tags.any((e) => e.toLowerCase().contains('économique'))) return false;
          break;
        default:
          if (!t.tags.any((e) => e.toLowerCase().contains(f.toLowerCase()))) return false;
          break;
      }
    }

    return true;
  }

  Truck? get selected {
    final id = _selectedId;
    if (id == null) return null;
    return _all.where((t) => t.id == id).cast<Truck?>().firstOrNull;
  }

  void setQuery(String v) {
    _query = v;
    notifyListeners();
  }

  void toggleFilter(String label) {
    if (_filters.contains(label)) {
      _filters.remove(label);
    } else {
      _filters.add(label);
    }
    notifyListeners();
  }

  void clearFilters() {
    if (_filters.isEmpty) return;
    _filters.clear();
    notifyListeners();
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  void clearSelection() {
    _selectedId = null;
    notifyListeners();
  }

  static List<Truck> _seed() {
    return const [
      Truck(
        id: 't1',
        name: 'Camion 20m³',
        brand: 'Iveco Daily',
        plate: 'AB-123-CD',
        capacityM3: 20,
        pricePerHour: 65,
        rating: 4.8,
        lat: -4.3250,
        lng: 15.3222,
        tags: ['Hayons', 'Sangles', 'Pro'],
      ),
      Truck(
        id: 't2',
        name: 'Camion 12m³',
        brand: 'Renault Master',
        plate: 'EF-456-GH',
        capacityM3: 12,
        pricePerHour: 49,
        rating: 4.6,
        lat: -4.3312,
        lng: 15.3096,
        tags: ['Compact', 'Ville'],
      ),
      Truck(
        id: 't3',
        name: 'Camion 30m³',
        brand: 'Mercedes Sprinter',
        plate: 'IJ-789-KL',
        capacityM3: 30,
        pricePerHour: 85,
        rating: 4.9,
        lat: -4.3178,
        lng: 15.3009,
        tags: ['Gros volume', '2 aides'],
      ),
      Truck(
        id: 't4',
        name: 'Camion 8m³',
        brand: 'Ford Transit',
        plate: 'MN-246-OP',
        capacityM3: 8,
        pricePerHour: 39,
        rating: 4.4,
        lat: -4.3408,
        lng: 15.2895,
        tags: ['Économique', 'Rapide'],
      ),
      Truck(
        id: 't5',
        name: 'Camion 20m³ Premium',
        brand: 'MAN TGE',
        plate: 'KN-112-AA',
        capacityM3: 20,
        pricePerHour: 72,
        rating: 4.7,
        lat: -4.3149,
        lng: 15.3307,
        tags: ['Pro', 'Assurance', 'Couvertures'],
      ),
      Truck(
        id: 't6',
        name: 'Camion 12m³ Express',
        brand: 'Fiat Ducato',
        plate: 'KN-309-BB',
        capacityM3: 12,
        pricePerHour: 52,
        rating: 4.5,
        lat: -4.3561,
        lng: 15.2738,
        tags: ['Rapide', 'Ville'],
      ),
      Truck(
        id: 't7',
        name: 'Camion 30m³ XL',
        brand: 'Isuzu N-Series',
        plate: 'KN-778-CC',
        capacityM3: 30,
        pricePerHour: 92,
        rating: 4.8,
        lat: -4.2902,
        lng: 15.3121,
        tags: ['Gros volume', 'Pro', 'Hayons'],
      ),
      Truck(
        id: 't8',
        name: 'Camion 8m³ Éco',
        brand: 'Toyota Hiace',
        plate: 'KN-450-DD',
        capacityM3: 8,
        pricePerHour: 35,
        rating: 4.2,
        lat: -4.3474,
        lng: 15.3142,
        tags: ['Économique', 'Compact'],
      ),
      Truck(
        id: 't9',
        name: 'Camion 20m³ Confort',
        brand: 'Volkswagen Crafter',
        plate: 'KN-621-EE',
        capacityM3: 20,
        pricePerHour: 68,
        rating: 4.6,
        lat: -4.3029,
        lng: 15.3408,
        tags: ['Sangles', 'Pro'],
      ),
      Truck(
        id: 't10',
        name: 'Camion 12m³ Standard',
        brand: 'Nissan NV400',
        plate: 'KN-502-FF',
        capacityM3: 12,
        pricePerHour: 47,
        rating: 4.3,
        lat: -4.3338,
        lng: 15.3462,
        tags: ['Standard', 'Ville'],
      ),
    ];
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
