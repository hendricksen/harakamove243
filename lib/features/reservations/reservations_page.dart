import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../logistics/logistics_page.dart';
import 'reservations_store.dart';

class ReservationsPage extends StatelessWidget {
  const ReservationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.watch<ReservationsStore>();
    final items = store.items;
    final df = DateFormat('dd/MM/yyyy • HH:mm');
    final activeCount = items.where((e) => e.status != 'Annulée').length;
    final cancelledCount = items.where((e) => e.status == 'Annulée').length;

    return AppScaffold(
      title: 'Mes réservations',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.receipt_long_outlined, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Historique', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        '$activeCount active(s) • $cancelledCount annulée(s)',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LogisticsPage())),
                  child: const Text('Nouveau'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.event_busy_outlined),
                      title: Text('Aucune réservation'),
                      subtitle: Text('Réserve un camion depuis Logistique.'),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LogisticsPage())),
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: const Text('Voir les camions disponibles'),
                    ),
                  ],
                ),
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
                title: Text(r.truckName),
                subtitle: Text(
                  '${df.format(r.startAt)} • ${r.durationHours}h • ${r.type == 'ride' ? 'Course rapide' : '${r.inventory.length} objet(s)'}\n${r.pickup} → ${r.dropoff}',
                ),
                isThreeLine: true,
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${r.priceTotal.toStringAsFixed(0)} \$', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: r.status == 'Annulée' ? theme.colorScheme.errorContainer : theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        r.status,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: r.status == 'Annulée' ? theme.colorScheme.onErrorContainer : theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ReservationDetailsPage(reservation: r)),
                ),
                onLongPress: r.status == 'Annulée'
                    ? null
                    : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Annuler ?'),
                            content: const Text('Annuler cette réservation ?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Non')),
                              FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Oui')),
                            ],
                          ),
                        );
                        if (!context.mounted) return;
                        if (ok == true) {
                          await context.read<ReservationsStore>().cancel(r.id);
                        }
                      },
              ),
            ),
        ],
      ),
    );
  }
}

class ReservationDetailsPage extends StatelessWidget {
  const ReservationDetailsPage({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('dd/MM/yyyy • HH:mm');

    return AppScaffold(
      title: 'Détails',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: theme.colorScheme.primaryContainer,
                  ),
                  child: Icon(Icons.local_shipping, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reservation.truckName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        reservation.status,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${reservation.priceTotal.toStringAsFixed(0)} \$',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _DetailRow(title: 'Date & heure', value: df.format(reservation.startAt)),
          _DetailRow(title: 'Durée', value: '${reservation.durationHours}h'),
          _DetailRow(title: 'Départ', value: reservation.pickup),
          _DetailRow(title: 'Arrivée', value: reservation.dropoff),
          _DetailRow(
            title: 'Type',
            value: reservation.type == 'ride' ? 'Course rapide' : 'Réservation',
          ),
          const SizedBox(height: 12),
          Text('Inventaire', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (reservation.type == 'ride')
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.flash_on_outlined),
                title: Text('Course rapide'),
                subtitle: Text('Pas d\'inventaire requis.'),
              ),
            ),
          if (reservation.type != 'ride' && reservation.inventory.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.checklist_outlined),
                title: Text('Aucun objet'),
                subtitle: Text('Inventaire vide.'),
              ),
            ),
          if (reservation.type != 'ride' && reservation.inventory.isNotEmpty)
            for (final it in reservation.inventory)
              Card(
                elevation: 0,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Text(
                      it.quantity.toString(),
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.onSecondaryContainer),
                    ),
                  ),
                  title: Text(it.name),
                  subtitle: Text(it.description == null || it.description!.trim().isEmpty ? '—' : it.description!),
                  trailing: it.photoPaths.isEmpty ? null : Text('${it.photoPaths.length} photo(s)'),
                ),
              ),
          const SizedBox(height: 14),
          if (reservation.status != 'Annulée')
            FilledButton.tonalIcon(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Annuler ?'),
                    content: const Text('Annuler cette réservation ?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Non')),
                      FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Oui')),
                    ],
                  ),
                );
                if (!context.mounted) return;
                if (ok == true) {
                  await context.read<ReservationsStore>().cancel(reservation.id);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Annuler la réservation'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
