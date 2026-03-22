import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'carton_detail_page.dart';
import 'inventory_store.dart';

class MyListsPage extends StatelessWidget {
  const MyListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartons = context.watch<InventoryStore>().cartons;

    return AppScaffold(
      title: 'Mes listes',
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
                      Text('Toutes mes listes', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        '${cartons.length} liste(s)',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (cartons.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.qr_code_2),
                title: Text('Aucune liste'),
                subtitle: Text('Scanne un QR code pour créer une liste (carton).'),
              ),
            ),
          for (final c in cartons)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: ExpansionTile(
                collapsedIconColor: theme.colorScheme.onSurfaceVariant,
                iconColor: theme.colorScheme.onSurfaceVariant,
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: Text(
                    c.items.length.toString(),
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.onSecondaryContainer),
                  ),
                ),
                title: Text(c.label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                subtitle: Text('QR: ${c.code}'),
                trailing: IconButton(
                  tooltip: 'Ouvrir',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CartonDetailPage(cartonCode: c.code)),
                  ),
                  icon: const Icon(Icons.chevron_right),
                ),
                children: [
                  if (c.items.isEmpty)
                    const ListTile(
                      dense: true,
                      leading: Icon(Icons.event_busy_outlined),
                      title: Text('Aucun article'),
                      subtitle: Text('Ajoute des objets à cette liste.'),
                    ),
                  for (final it in c.items)
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        radius: 16,
                        child: Text(
                          it.quantity.toString(),
                          style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.onPrimaryContainer),
                        ),
                      ),
                      title: Text(it.name),
                      subtitle: Text((it.location ?? '').trim().isEmpty ? '—' : 'Pièce: ${it.location}'),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
