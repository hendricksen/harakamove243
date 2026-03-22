import 'package:latlong2/latlong.dart';

import '../inventory/inventory_store.dart';
import 'trucks_store.dart';

class TruckRecommendation {
  const TruckRecommendation({
    required this.truck,
    required this.distanceKm,
    required this.estimatedVolumeM3,
    required this.suggested,
  });

  final Truck truck;
  final double distanceKm;
  final double estimatedVolumeM3;
  final bool suggested;
}

sealed class TruckRecommender {
  static List<TruckRecommendation> recommend({
    required LatLng userPosition,
    required List<Truck> trucks,
    required List<Carton> cartons,
  }) {
    final estimated = estimateVolumeM3(cartons);
    final dist = const Distance();

    final recs = trucks
        .map((t) {
          final km = dist.as(LengthUnit.Kilometer, userPosition, LatLng(t.lat, t.lng));
          final suggested = estimated <= 0 ? true : t.capacityM3 >= (estimated * 1.2);
          return TruckRecommendation(
            truck: t,
            distanceKm: km,
            estimatedVolumeM3: estimated,
            suggested: suggested,
          );
        })
        .toList();

    recs.sort((a, b) {
      final s = (b.suggested ? 1 : 0) - (a.suggested ? 1 : 0);
      if (s != 0) return s;
      final d = a.distanceKm.compareTo(b.distanceKm);
      if (d != 0) return d;
      return a.truck.pricePerHour.compareTo(b.truck.pricePerHour);
    });

    return recs;
  }

  static double estimateVolumeM3(List<Carton> cartons) {
    double sum = 0;

    for (final c in cartons) {
      for (final it in c.items) {
        final qty = it.quantity <= 0 ? 1 : it.quantity;
        sum += _estimateItemVolume(it.name) * qty;
      }
    }

    return sum;
  }

  static double _estimateItemVolume(String name) {
    final n = name.toLowerCase();

    // Heuristics (very rough MVP)
    if (n.contains('canap') || n.contains('sofa')) return 2.5;
    if (n.contains('lit') || n.contains('matelas')) return 2.0;
    if (n.contains('armoire') || n.contains('placard')) return 2.0;
    if (n.contains('frigo') || n.contains('réfrig')) return 1.6;
    if (n.contains('machine') || n.contains('lave')) return 1.0;
    if (n.contains('table')) return 0.9;
    if (n.contains('fauteuil')) return 1.2;
    if (n.contains('chaise')) return 0.12;
    if (n.contains('carton') || n.contains('boite') || n.contains('box')) return 0.07;
    if (n.contains('tv') || n.contains('télé')) return 0.25;

    return 0.15;
  }
}
