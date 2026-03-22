import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'inventory_store.dart';

class MovingListPage extends StatefulWidget {
  const MovingListPage({super.key});

  @override
  State<MovingListPage> createState() => _MovingListPageState();
}

class _MovingListPageState extends State<MovingListPage> {
  final Map<String, bool> _checked = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartons = context.watch<InventoryStore>().cartons;

    final Map<String, _AggItem> aggregated = {};
    for (final c in cartons) {
      for (final it in c.items) {
        final key = it.name.trim().toLowerCase();
        if (key.isEmpty) continue;

        final displayName = it.name.trim();
        final qty = it.quantity;

        final existing = aggregated[key];
        if (existing == null) {
          aggregated[key] = _AggItem(name: displayName, totalQty: qty);
        } else {
          aggregated[key] = _AggItem(name: existing.name, totalQty: existing.totalQty + qty);
        }
      }
    }

    final items = aggregated.entries.toList()
      ..sort((a, b) {
        final cmpQty = b.value.totalQty.compareTo(a.value.totalQty);
        if (cmpQty != 0) return cmpQty;
        return a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase());
      });

    final totalCount = items.length;
    final doneCount = items.where((e) => _checked[e.key] == true).length;

    return AppScaffold(
      title: 'Liste déménagement',
      actions: [
        IconButton(
          tooltip: 'Tout décocher',
          onPressed: totalCount == 0
              ? null
              : () {
                  setState(() {
                    _checked.clear();
                  });
                },
          icon: const Icon(Icons.refresh),
        ),
      ],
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
                  child: Icon(Icons.list_alt_outlined, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Checklist objets', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        '$doneCount / $totalCount cochés',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (totalCount > 0)
                  Text(
                    '${((doneCount / totalCount) * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.inbox_outlined),
                title: Text('Liste vide'),
                subtitle: Text('Ajoute des objets dans Inventaire (cartons) pour générer la liste.'),
              ),
            ),
          for (final e in items)
            Card(
              elevation: 0,
              child: CheckboxListTile(
                value: _checked[e.key] == true,
                onChanged: (v) => setState(() => _checked[e.key] = v ?? false),
                secondary: CircleAvatar(
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: Text(
                    e.value.totalQty.toString(),
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.onSecondaryContainer),
                  ),
                ),
                title: Text(e.value.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text('Quantité: ${e.value.totalQty}'),
                controlAffinity: ListTileControlAffinity.trailing,
              ),
            ),
        ],
      ),
    );
  }
}

class _AggItem {
  const _AggItem({required this.name, required this.totalQty});

  final String name;
  final int totalQty;
}
