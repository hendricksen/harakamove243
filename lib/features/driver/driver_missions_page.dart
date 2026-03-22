import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../auth/auth_store.dart';
import '../collab/chat_store.dart';
import '../collab/chat_thread_page.dart';
import '../reservations/reservations_page.dart';
import '../reservations/reservations_store.dart';

class DriverMissionsPage extends StatefulWidget {
  const DriverMissionsPage({super.key});

  @override
  State<DriverMissionsPage> createState() => _DriverMissionsPageState();
}

class _ClientsMapCard extends StatelessWidget {
  const _ClientsMapCard({required this.missions, required this.onOpenMission});

  final List<Reservation> missions;
  final void Function(Reservation mission) onOpenMission;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (missions.isEmpty) {
      return Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerHighest,
        child: const ListTile(
          leading: Icon(Icons.map_outlined),
          title: Text('Carte clients'),
          subtitle: Text('Aucune course avec localisation pour le moment.'),
        ),
      );
    }

    final first = missions.first;
    final center = LatLng(first.pickupLat!, first.pickupLng!);

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 190,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 12,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'haraka_move',
                ),
                MarkerLayer(
                  markers: [
                    for (final m in missions)
                      Marker(
                        width: 46,
                        height: 46,
                        point: LatLng(m.pickupLat!, m.pickupLng!),
                        child: GestureDetector(
                          onTap: () => onOpenMission(m),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _markerColor(theme, m.status),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: theme.colorScheme.surface, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(_markerIcon(m.status), color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.map_outlined, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Clients (${missions.length}) • Clique sur un client pour voir les détails',
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LegendDot(color: _markerColor(theme, 'Proposée')),
                      const SizedBox(width: 6),
                      Text('Non prise', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      _LegendDot(color: _markerColor(theme, 'En cours')),
                      const SizedBox(width: 6),
                      Text('Prise', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      _LegendDot(color: _markerColor(theme, 'Terminée')),
                      const SizedBox(width: 6),
                      Text('Terminée', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _markerColor(ThemeData theme, String status) {
    if (status == 'Proposée') return theme.colorScheme.tertiary;
    if (status == 'En cours') return theme.colorScheme.primary;
    if (status == 'Terminée') return theme.colorScheme.secondary;
    if (status == 'Annulée' || status == 'Refusée') return theme.colorScheme.error;
    return theme.colorScheme.primary;
  }

  static IconData _markerIcon(String status) {
    if (status == 'Proposée') return Icons.hourglass_top;
    if (status == 'En cours') return Icons.directions_run;
    if (status == 'Terminée') return Icons.check_circle;
    return Icons.person_pin_circle;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _DriverMissionsPageState extends State<DriverMissionsPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthStore>();
    final store = context.watch<ReservationsStore>();
    final df = DateFormat('dd/MM/yyyy • HH:mm');

    final selectedTruckIds = auth.driverTruckIds.toSet();
    final mine = store.items.where((m) => selectedTruckIds.contains(m.truckId)).toList();

    final proposed = mine.where((m) => m.status == 'Proposée').toList();
    final inProgress = mine.where((m) => m.status == 'En cours').toList();
    final done = mine.where((m) => m.status == 'Terminée').toList();

    final current = switch (_tab) {
      0 => proposed,
      1 => inProgress,
      _ => done,
    };

    final clientMarkers = mine.where((m) => m.pickupLat != null && m.pickupLng != null).toList();

    return AppScaffold(
      title: 'Missions',
      actions: [
        IconButton(
          tooltip: 'Mes camions',
          onPressed: () => _showTrucksDialog(context, auth),
          icon: const Icon(Icons.local_shipping_outlined),
        ),
        IconButton(
          tooltip: 'Déconnexion',
          onPressed: () => context.read<AuthStore>().logout(),
          icon: const Icon(Icons.logout),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _ClientsMapCard(
            missions: clientMarkers,
            onOpenMission: (m) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ReservationDetailsPage(reservation: m)),
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Suivi missions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _CountChip(label: 'Proposées', value: proposed.length)),
                    const SizedBox(width: 10),
                    Expanded(child: _CountChip(label: 'En cours', value: inProgress.length)),
                    const SizedBox(width: 10),
                    Expanded(child: _CountChip(label: 'Terminées', value: done.length)),
                  ],
                ),
                const SizedBox(height: 10),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, icon: Icon(Icons.inbox_outlined), label: Text('Proposées')),
                    ButtonSegment(value: 1, icon: Icon(Icons.timelapse_outlined), label: Text('En cours')),
                    ButtonSegment(value: 2, icon: Icon(Icons.check_circle_outline), label: Text('Terminées')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (v) => setState(() => _tab = v.first),
                  showSelectedIcon: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (selectedTruckIds.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.warning_amber_outlined),
                title: Text('Aucun camion sélectionné'),
                subtitle: Text('Déconnecte-toi puis connecte-toi comme chauffeur en choisissant tes camions.'),
              ),
            ),
          if (selectedTruckIds.isNotEmpty && current.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: const Icon(Icons.work_off_outlined),
                title: const Text('Aucune mission'),
                subtitle: Text(_tab == 0 ? 'Aucune mission proposée.' : _tab == 1 ? 'Aucune mission en cours.' : 'Aucune mission terminée.'),
              ),
            ),
          for (final m in current)
            _MissionCard(
              mission: m,
              df: df,
              onAccept: m.status == 'Proposée' ? () => context.read<ReservationsStore>().acceptMission(m.id) : null,
              onRefuse: m.status == 'Proposée' ? () => context.read<ReservationsStore>().refuseMission(m.id) : null,
              onComplete: m.status == 'En cours' ? () => context.read<ReservationsStore>().completeMission(m.id) : null,
              onChat: () async {
                final thread = await context.read<ChatStore>().openThread(truckId: m.truckId, truckName: m.truckName);
                if (!context.mounted) return;
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatThreadPage(threadId: thread.id)));
              },
            ),
        ],
      ),
    );
  }

  void _showTrucksDialog(BuildContext context, AuthStore auth) {
    final ids = auth.driverTruckIds;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Mes camions'),
          content: Text(ids.isEmpty ? '—' : ids.join('\n')),
          actions: [
            FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK')),
          ],
        );
      },
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(value.toString(), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.onSecondaryContainer)),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSecondaryContainer)),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.mission,
    required this.df,
    required this.onAccept,
    required this.onRefuse,
    required this.onComplete,
    required this.onChat,
  });

  final Reservation mission;
  final DateFormat df;
  final Future<void> Function()? onAccept;
  final Future<void> Function()? onRefuse;
  final Future<void> Function()? onComplete;
  final Future<void> Function() onChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final status = mission.status;
    final Color statusBg;
    final Color statusFg;
    if (status == 'Proposée') {
      statusBg = theme.colorScheme.tertiaryContainer;
      statusFg = theme.colorScheme.onTertiaryContainer;
    } else if (status == 'En cours') {
      statusBg = theme.colorScheme.primaryContainer;
      statusFg = theme.colorScheme.onPrimaryContainer;
    } else if (status == 'Terminée') {
      statusBg = theme.colorScheme.secondaryContainer;
      statusFg = theme.colorScheme.onSecondaryContainer;
    } else if (status == 'Refusée' || status == 'Annulée') {
      statusBg = theme.colorScheme.errorContainer;
      statusFg = theme.colorScheme.onErrorContainer;
    } else {
      statusBg = theme.colorScheme.surfaceContainerHighest;
      statusFg = theme.colorScheme.onSurface;
    }

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.assignment_outlined, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mission.truckName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        '${df.format(mission.startAt)} • ${mission.durationHours}h • ${mission.priceTotal.toStringAsFixed(0)} \$',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(999)),
                  child: Text(status, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: statusFg)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('${mission.pickup} → ${mission.dropoff}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => onChat(),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Chat'),
                  ),
                ),
                const SizedBox(width: 10),
                if (onAccept != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onAccept!(),
                      icon: const Icon(Icons.check),
                      label: const Text('Accepter'),
                    ),
                  ),
                if (onComplete != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onComplete!(),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Terminer'),
                    ),
                  ),
              ],
            ),
            if (onRefuse != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => onRefuse!(),
                icon: const Icon(Icons.close),
                label: const Text('Refuser'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
