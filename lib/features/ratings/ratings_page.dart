import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../reservations/reservations_store.dart';
import 'ratings_store.dart';

class RatingsPage extends StatelessWidget {
  const RatingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = context.watch<RatingsStore>();
    final df = DateFormat('dd/MM • HH:mm');

    return AppScaffold(
      title: 'Étoiles',
      actions: [
        IconButton(
          tooltip: 'Noter',
          onPressed: () => _rate(context),
          icon: const Icon(Icons.star_rate_outlined),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (store.items.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.star_border_outlined),
                title: Text('Aucune note'),
                subtitle: Text('Tu peux noter un camion après une mission.'),
              ),
            ),
          for (final r in store.items)
            Card(
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.star),
                title: Text(r.targetLabel),
                subtitle: Text('${'★' * r.stars}${'☆' * (5 - r.stars)}\n${r.comment ?? ''}${r.comment == null ? '' : '\n'}${df.format(r.createdAt)}'),
                isThreeLine: true,
              ),
            ),
        ],
      ),
    );
  }

  static Future<void> _rate(BuildContext context) async {
    final reservations = context.read<ReservationsStore>().items;
    if (reservations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune réservation trouvée.')));
      return;
    }

    String selectedId = reservations.first.id;
    int stars = 5;
    final comment = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Donner une note'),
          content: StatefulBuilder(
            builder: (ctx, setState) {
              final selected = reservations.firstWhere((e) => e.id == selectedId);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedId,
                    items: reservations
                        .map((r) => DropdownMenuItem(value: r.id, child: Text('${r.truckName} • ${r.pickup} → ${r.dropoff}')))
                        .toList(),
                    onChanged: (v) => setState(() => selectedId = v ?? selectedId),
                    decoration: const InputDecoration(labelText: 'Mission'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(5, (i) {
                      final v = i + 1;
                      return IconButton(
                        onPressed: () => setState(() => stars = v),
                        icon: Icon(v <= stars ? Icons.star : Icons.star_border),
                      );
                    }),
                  ),
                  TextField(controller: comment, decoration: const InputDecoration(labelText: 'Commentaire (optionnel)')),
                  const SizedBox(height: 6),
                  Text('Sélection: ${selected.truckName}', style: Theme.of(ctx).textTheme.bodySmall),
                ],
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('OK')),
          ],
        );
      },
    );

    comment.dispose();

    if (ok != true) return;
    if (!context.mounted) return;

    final selected = reservations.firstWhere((e) => e.id == selectedId);
    await context.read<RatingsStore>().add(
          targetId: selected.truckId,
          targetLabel: selected.truckName,
          stars: stars,
          comment: comment.text,
        );
  }
}
