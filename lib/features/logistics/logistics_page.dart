import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../inventory/inventory_store.dart';
import 'truck_details_page.dart';
import 'truck_details_sheet.dart';
import 'truck_recommender.dart';
import 'trucks_store.dart';

class LogisticsPage extends StatefulWidget {
  const LogisticsPage({super.key});

  @override
  State<LogisticsPage> createState() => _LogisticsPageState();
}

class _LogisticsPageState extends State<LogisticsPage> {
  Position? _pos;
  String? _error;
  final MapController _mapController = MapController();
  final TextEditingController _search = TextEditingController();
  bool _mapView = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() => _error = 'Service de localisation désactivé.');
        return;
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        setState(() => _error = 'Permission localisation refusée.');
        return;
      }

      final p = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _pos = p;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trucks = context.watch<TrucksStore>();
    final selected = trucks.selected;
    final inventory = context.watch<InventoryStore>();

    final lat = _pos?.latitude ?? -4.3250;
    final lng = _pos?.longitude ?? 15.3222;
    final userPos = _pos == null ? null : LatLng(lat, lng);
    final visible = trucks.visible;
    final dist = const Distance();

    return AppScaffold(
      title: 'Logistique',
      actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.my_location_outlined)),
      ],
      child: Stack(
        children: [
          Positioned.fill(
            child: _MapCard(
              mapController: _mapController,
              center: LatLng(lat, lng),
              visible: visible,
              selectedId: trucks.selectedId,
              onTruckTap: (t) => _openTruck(context, trucks, t),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Material(
                      color: theme.colorScheme.surface.withValues(alpha: 0.88),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            TextField(
                              controller: _search,
                              onChanged: trucks.setQuery,
                              decoration: InputDecoration(
                                hintText: 'Rechercher un camion (volume, marque, tag...)',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: (trucks.query.isEmpty && trucks.filters.isEmpty)
                                    ? null
                                    : IconButton(
                                        tooltip: 'Effacer',
                                        onPressed: () {
                                          _search.clear();
                                          trucks.setQuery('');
                                          trucks.clearFilters();
                                        },
                                        icon: const Icon(Icons.close),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _FiltersRow(active: trucks.filters, onToggle: trucks.toggleFilter),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                SegmentedButton<bool>(
                                  segments: const [
                                    ButtonSegment(value: true, icon: Icon(Icons.map_outlined), label: Text('Carte')),
                                    ButtonSegment(value: false, icon: Icon(Icons.list_alt_outlined), label: Text('Liste')),
                                  ],
                                  selected: {_mapView},
                                  onSelectionChanged: (v) => setState(() => _mapView = v.first),
                                  showSelectedIcon: false,
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Propositions',
                                  onPressed: () => _openProposals(context, trucks, inventory, LatLng(lat, lng)),
                                  icon: const Icon(Icons.auto_awesome_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Ma position',
                                  onPressed: _load,
                                  icon: const Icon(Icons.my_location_outlined),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),

          if (!_mapView)
            DraggableScrollableSheet(
              initialChildSize: 0.22,
              minChildSize: 0.12,
              maxChildSize: 0.62,
              builder: (context, controller) {
                return Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.18),
                        blurRadius: 22,
                        offset: const Offset(0, -10),
                      ),
                    ],
                  ),
                  child: ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: Text('Camions (${visible.length})', style: theme.textTheme.titleMedium)),
                          if (_error != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text('GPS', style: TextStyle(color: theme.colorScheme.onErrorContainer, fontWeight: FontWeight.w700)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (visible.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('Aucun camion. Essaie une autre recherche.'),
                        ),
                      for (final t in visible)
                        _TruckTile(
                          truck: t,
                          selected: trucks.selectedId == t.id,
                          userPosition: userPos,
                          distanceKm: userPos == null ? null : dist.as(LengthUnit.Kilometer, userPos, LatLng(t.lat, t.lng)),
                          onTap: () => _openTruckDetailsPage(context, trucks, t, userPos),
                        ),
                    ],
                  ),
                );
              },
            ),
          if (selected != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: _SelectedTruckMiniCard(
                truck: selected,
                onOpen: () => _openTruck(context, trucks, selected),
                onClose: trucks.clearSelection,
              ),
            ),
        ],
      ),
    );
  }

  void _openTruckDetailsPage(BuildContext context, TrucksStore trucks, Truck t, LatLng? userPos) {
    trucks.select(t.id);
    _mapController.move(LatLng(t.lat, t.lng), 14);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TruckDetailsPage(truck: t, userPosition: userPos),
      ),
    );
  }

  void _openTruck(BuildContext context, TrucksStore trucks, Truck t) {
    trucks.select(t.id);
    _mapController.move(LatLng(t.lat, t.lng), 14);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: TruckDetailsSheet(truck: t),
        );
      },
    );
  }

  void _openProposals(BuildContext context, TrucksStore trucks, InventoryStore inventory, LatLng pos) {
    final recs = TruckRecommender.recommend(userPosition: pos, trucks: trucks.visible, cartons: inventory.cartons);
    final estimated = recs.isEmpty ? 0.0 : recs.first.estimatedVolumeM3;

    if (inventory.cartons.isEmpty || estimated <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoute des objets dans Inventaire pour obtenir une proposition.')),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Propositions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(
                    'Volume estimé: ${estimated.toStringAsFixed(1)} m³ • Camions proches et adaptés.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: recs.length.clamp(0, 10),
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final r = recs[i];
                        return _RecommendationTile(
                          rec: r,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            _openTruck(context, trucks, r.truck);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  const _RecommendationTile({required this.rec, required this.onTap});

  final TruckRecommendation rec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ok = rec.suggested;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: ok ? theme.colorScheme.primary : theme.colorScheme.errorContainer,
                ),
                child: Icon(Icons.local_shipping, color: ok ? Colors.white : theme.colorScheme.onErrorContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rec.truck.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(
                      '${rec.truck.capacityM3.toStringAsFixed(0)} m³ • ${rec.truck.pricePerHour.toStringAsFixed(0)} \$/h • ${rec.distanceKm.toStringAsFixed(1)} km',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SmallChip(text: ok ? 'Adapté' : 'Trop petit', tone: ok ? 1 : 2),
                        _SmallChip(text: 'Proposé', tone: 0),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip({required this.text, required this.tone});
  final String text;
  final int tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color bg;
    final Color fg;
    if (tone == 1) {
      bg = theme.colorScheme.primaryContainer;
      fg = theme.colorScheme.onPrimaryContainer;
    } else if (tone == 2) {
      bg = theme.colorScheme.errorContainer;
      fg = theme.colorScheme.onErrorContainer;
    } else {
      bg = theme.colorScheme.secondaryContainer;
      fg = theme.colorScheme.onSecondaryContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: fg)),
    );
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({required this.active, required this.onToggle});

  final Set<String> active;
  final void Function(String) onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filters = const ['8m³', '12m³', '20m³', '30m³', 'Pro', 'Économique'];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final f = filters[i];
          final selected = active.contains(f);
          return FilterChip(
            selected: selected,
            label: Text(f, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
            onSelected: (_) => onToggle(f),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({
    required this.mapController,
    required this.center,
    required this.visible,
    required this.selectedId,
    required this.onTruckTap,
  });

  final MapController mapController;
  final LatLng center;
  final List<Truck> visible;
  final String? selectedId;
  final void Function(Truck) onTruckTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: 13,
        ),
        mapController: mapController,
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.haraka_move',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: center,
                width: 46,
                height: 46,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.my_location, color: Colors.white),
                ),
              ),
              for (final t in visible)
                Marker(
                  point: LatLng(t.lat, t.lng),
                  width: 52,
                  height: 52,
                  child: GestureDetector(
                    onTap: () => onTruckTap(t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      decoration: BoxDecoration(
                        color: selectedId == t.id ? theme.colorScheme.tertiary : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.shadow.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        color: selectedId == t.id ? Colors.white : theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectedTruckMiniCard extends StatelessWidget {
  const _SelectedTruckMiniCard({required this.truck, required this.onOpen, required this.onClose});

  final Truck truck;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ListTile(
            onTap: onOpen,
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: theme.colorScheme.primary,
              ),
              child: const Icon(Icons.local_shipping, color: Colors.white),
            ),
            title: Text(truck.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text('${truck.capacityM3.toStringAsFixed(0)} m³ • ${truck.pricePerHour.toStringAsFixed(0)} €/h • ${truck.brand}'),
            trailing: IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
              tooltip: 'Fermer',
            ),
          ),
        ),
      ),
    );
  }
}

class _TruckTile extends StatelessWidget {
  const _TruckTile({
    required this.truck,
    required this.selected,
    required this.onTap,
    required this.userPosition,
    required this.distanceKm,
  });

  final Truck truck;
  final bool selected;
  final VoidCallback onTap;
  final LatLng? userPosition;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final distText = distanceKm == null ? '—' : '${distanceKm!.toStringAsFixed(1)} km';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: selected ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.local_shipping, color: selected ? Colors.white : theme.colorScheme.primary),
        ),
        title: Text(truck.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        subtitle: Text(
          '${truck.capacityM3.toStringAsFixed(0)} m³ • ${truck.pricePerHour.toStringAsFixed(0)} €/h • ${truck.brand}\n'
          '${truck.plate} • ${truck.lat.toStringAsFixed(4)}, ${truck.lng.toStringAsFixed(4)} • $distText\n'
          '${truck.tags.isEmpty ? '—' : truck.tags.join(' • ')}',
        ),
        isThreeLine: true,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: 0.45) : theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 16, color: selected ? theme.colorScheme.primary : theme.colorScheme.onSecondaryContainer),
              const SizedBox(width: 4),
              Text(
                truck.rating.toStringAsFixed(1),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? theme.colorScheme.primary : theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
