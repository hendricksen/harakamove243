import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../logistics/truck_details_page.dart';
import '../logistics/trucks_store.dart';
import 'favorites_store.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fav = context.watch<FavoritesStore>();
    final trucks = context.watch<TrucksStore>();

    final favorites = fav.truckIds
        .map((id) => trucks.visible.where((t) => t.id == id).cast<Truck?>().firstOrNull)
        .whereType<Truck>()
        .toList();

    return AppScaffold(
      title: 'Favoris',
      actions: [
        IconButton(
          tooltip: 'Vider',
          onPressed: fav.count == 0 ? null : () => context.read<FavoritesStore>().clear(),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (favorites.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.favorite_border),
                title: Text('Aucun favori'),
                subtitle: Text('Ajoute un camion en favori depuis sa fiche.'),
              ),
            ),
          for (final t in favorites)
            Card(
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(t.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text('${t.brand} • ${t.plate}\n${t.capacityM3.toStringAsFixed(0)} m³ • ${t.pricePerHour.toStringAsFixed(0)} €/h'),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Retirer',
                  onPressed: () => context.read<FavoritesStore>().remove(t.id),
                  icon: const Icon(Icons.favorite),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TruckDetailsPage(truck: t, userPosition: null)),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
