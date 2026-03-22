import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../auth/auth_store.dart';
import 'reservations_page.dart';
import 'reservations_store.dart';

class MyReservationsMissionsPage extends StatefulWidget {
  const MyReservationsMissionsPage({super.key});

  @override
  State<MyReservationsMissionsPage> createState() => _MyReservationsMissionsPageState();
}

class _MyReservationsMissionsPageState extends State<MyReservationsMissionsPage> {
  int _tab = 0;

  static const _tabs = <({String label, String? status, IconData icon})>[
    (label: 'Toutes', status: null, icon: Icons.list_alt_outlined),
    (label: 'Proposées', status: 'Proposée', icon: Icons.inbox_outlined),
    (label: 'En cours', status: 'En cours', icon: Icons.timelapse_outlined),
    (label: 'Terminées', status: 'Terminée', icon: Icons.check_circle_outline),
    (label: 'Annulées', status: 'Annulée', icon: Icons.cancel_outlined),
    (label: 'Refusées', status: 'Refusée', icon: Icons.block_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthStore>();
    final store = context.watch<ReservationsStore>();
    final df = DateFormat('dd/MM/yyyy • HH:mm');

    final email = auth.email?.trim();
    final all = auth.role == 'driver'
        ? store.items.where((e) => auth.driverTruckIds.contains(e.truckId)).toList()
        : store.items.where((e) {
            if (email == null || email.isEmpty) return true;
            return (e.createdBy ?? '').trim() == email;
          }).toList();

    final filter = _tabs[_tab].status;
    final items = filter == null ? all : all.where((e) => e.status == filter).toList();

    return AppScaffold(
      title: auth.role == 'driver' ? 'Mes missions' : 'Mes réservations',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  auth.role == 'driver' ? 'Toutes mes missions' : 'Toutes mes réservations',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  '${all.length} au total',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<int>(
                    segments: [
                      for (var i = 0; i < _tabs.length; i++)
                        ButtonSegment(value: i, icon: Icon(_tabs[i].icon), label: Text(_tabs[i].label)),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (v) => setState(() => _tab = v.first),
                    showSelectedIcon: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (auth.role == 'driver' && auth.driverTruckIds.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.warning_amber_outlined),
                title: Text('Aucun camion sélectionné'),
                subtitle: Text('Déconnecte-toi puis connecte-toi comme chauffeur en choisissant tes camions.'),
              ),
            ),
          if (items.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: const Icon(Icons.event_busy_outlined),
                title: const Text('Aucun élément'),
                subtitle: Text(filter == null ? 'Historique vide.' : 'Aucun élément avec le statut “$filter”.'),
              ),
            ),
          for (final r in items)
            Card(
              elevation: 0,
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: theme.colorScheme.primaryContainer,
                  ),
                  child: Icon(Icons.local_shipping, color: theme.colorScheme.onPrimaryContainer),
                ),
                title: Text(r.truckName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text('${df.format(r.startAt)} • ${r.durationHours}h\n${r.pickup} → ${r.dropoff}'),
                isThreeLine: true,
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${r.priceTotal.toStringAsFixed(0)} \$', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor(theme, r.status),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        r.status,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ReservationDetailsPage(reservation: r)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static Color _statusColor(ThemeData theme, String status) {
    if (status == 'Annulée' || status == 'Refusée') return theme.colorScheme.errorContainer;
    if (status == 'En cours') return theme.colorScheme.primaryContainer;
    if (status == 'Terminée') return theme.colorScheme.secondaryContainer;
    if (status == 'Proposée') return theme.colorScheme.tertiaryContainer;
    return theme.colorScheme.surfaceContainerHighest;
  }
}
