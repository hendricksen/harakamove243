import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../../ui/pages/info_page.dart';
import 'carton_detail_page.dart';
import 'inventory_store.dart';
import 'my_lists_page.dart';
import 'moving_list_page.dart';
import 'qr_scanner_page.dart';
import 'voice_add_page.dart';
import 'photo_gallery_page.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final cartons = store.cartons;

    final cartonsCount = cartons.length;
    final itemsCount = cartons.fold<int>(0, (sum, c) => sum + c.items.length);
    final photosCount = cartons.fold<int>(0, (sum, c) => sum + c.photoPaths.length);

    final Map<String, _AggItem> aggregated = {};
    for (final c in cartons) {
      for (final it in c.items) {
        final key = it.name.trim().toLowerCase();
        if (key.isEmpty) continue;

        final displayName = it.name.trim();
        final loc = (it.location ?? '').trim();
        final qty = it.quantity;

        final existing = aggregated[key];
        if (existing == null) {
          aggregated[key] = _AggItem(
            name: displayName,
            totalQty: qty,
            byLocation: loc.isEmpty ? {} : {loc: qty},
          );
        } else {
          final updatedByLoc = Map<String, int>.from(existing.byLocation);
          if (loc.isNotEmpty) {
            updatedByLoc[loc] = (updatedByLoc[loc] ?? 0) + qty;
          }
          aggregated[key] = _AggItem(
            name: existing.name,
            totalQty: existing.totalQty + qty,
            byLocation: updatedByLoc,
          );
        }
      }
    }

    final aggregatedList = aggregated.values.toList()
      ..sort((a, b) => b.totalQty.compareTo(a.totalQty));

    return AppScaffold(
      title: 'Inventaire',
      actions: [
        IconButton(
          tooltip: 'Liste déménagement',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyListsPage()),
            );
          },
          icon: const Icon(Icons.list_alt_outlined),
        ),
        IconButton(
          tooltip: 'Scanner QR',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const QrScannerPage()),
            );
          },
          icon: const Icon(Icons.qr_code_scanner),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _HeroCard(
            title: 'Scan instantané',
            subtitle: 'QR codes, photos, dictée vocale',
            icon: Icons.inventory_2,
            primaryAction: _PrimaryAction(
              label: 'Scanner un carton',
              icon: Icons.qr_code_scanner,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QrScannerPage())),
            ),
            secondaryAction: _PrimaryAction(
              label: 'Ajouter par dictée',
              icon: Icons.mic,
              onTap: () {
                final first = store.cartons.isEmpty ? null : store.cartons.first;
                if (first == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Scanne d’abord un carton (QR) pour ajouter des objets.')),
                  );
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VoiceAddPage(cartonCode: first.code)),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(icon: Icons.inventory_2_outlined, label: '$cartonsCount listes', subtitle: 'Cartons'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryChip(icon: Icons.checklist_outlined, label: '$itemsCount objets', subtitle: 'Ajoutés'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryChip(icon: Icons.photo_library_outlined, label: '$photosCount photos', subtitle: 'Preuves'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Inventaire complet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (aggregatedList.isEmpty)
            Card(
              elevation: 0,
              child: const ListTile(
                leading: Icon(Icons.list_alt_outlined),
                title: Text('Aucun objet'),
                subtitle: Text('Scanne un carton puis ajoute des objets (dictée / saisie).'),
              ),
            ),
          if (aggregatedList.isNotEmpty)
            ...aggregatedList.map(
              (a) => _AggItemTile(item: a),
            ),
          const SizedBox(height: 18),
          _FeatureGrid(
            tiles: [
              _FeatureTile(
                icon: Icons.camera_alt_outlined,
                title: "Reconnaissance d'image",
                subtitle: 'MVP: capture + annotation',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PhotoGalleryPage())),
              ),
              _FeatureTile(
                icon: Icons.photo_library_outlined,
                title: 'Galerie sécurisée',
                subtitle: "Photos pour l'assurance",
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PhotoGalleryPage())),
              ),
              _FeatureTile(
                icon: Icons.checklist_outlined,
                title: 'Checklist',
                subtitle: 'Préparer / charger / livrer',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MovingListPage())),
              ),
              _FeatureTile(
                icon: Icons.cloud_off_outlined,
                title: 'Mode hors-ligne',
                subtitle: 'Toujours accessible',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const InfoPage(
                      title: 'Mode hors-ligne',
                      subtitle: 'Inventaire disponible sans internet. Sync cloud à ajouter.',
                      icon: Icons.cloud_off_outlined,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Cartons', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (cartons.isEmpty)
            Card(
              elevation: 0,
              child: const ListTile(
                leading: Icon(Icons.qr_code_2),
                title: Text('Aucun carton'),
                subtitle: Text('Scanne un QR code pour créer un carton.'),
              ),
            ),
          for (final c in cartons)
            _CartonTile(
              code: c.code,
              label: c.label,
              itemsCount: c.items.length,
              photosCount: c.photoPaths.length,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CartonDetailPage(cartonCode: c.code)),
              ),
            ),
        ],
      ),
    );
  }
}

@immutable
class _AggItem {
  const _AggItem({required this.name, required this.totalQty, required this.byLocation});

  final String name;
  final int totalQty;
  final Map<String, int> byLocation;
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.label, required this.subtitle});

  final IconData icon;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: theme.colorScheme.onPrimaryContainer, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                Text(subtitle, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AggItemTile extends StatelessWidget {
  const _AggItemTile({required this.item});

  final _AggItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locs = item.byLocation.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final hasLocs = locs.isNotEmpty;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: ExpansionTile(
        collapsedIconColor: theme.colorScheme.onSurfaceVariant,
        iconColor: theme.colorScheme.onSurfaceVariant,
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(
            item.totalQty.toString(),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSecondaryContainer, fontWeight: FontWeight.w900),
          ),
        ),
        title: Text(item.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        subtitle: Text(hasLocs ? '${locs.length} pièce(s)' : '—', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        children: [
          if (!hasLocs)
            const ListTile(
              dense: true,
              leading: Icon(Icons.room_outlined),
              title: Text('Pièce non renseignée'),
            ),
          if (hasLocs)
            for (final e in locs)
              ListTile(
                dense: true,
                leading: const Icon(Icons.room_outlined),
                title: Text(e.key),
                trailing: Text('x${e.value}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
        ],
      ),
    );
  }
}

class _CartonTile extends StatelessWidget {
  const _CartonTile({
    required this.code,
    required this.label,
    required this.itemsCount,
    required this.photosCount,
    required this.onTap,
  });

  final String code;
  final String label;
  final int itemsCount;
  final int photosCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(Icons.inventory_2_outlined, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(label),
        subtitle: Text('QR: $code • $itemsCount objets • $photosCount photos'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.tiles});

  final List<_FeatureTile> tiles;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.08,
      children: tiles,
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.surfaceContainerHighest,
              theme.colorScheme.surfaceContainerHigh,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const Spacer(),
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryAction {
  const _PrimaryAction({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryAction,
    required this.secondaryAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final _PrimaryAction primaryAction;
  final _PrimaryAction secondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: primaryAction.onTap,
                  icon: Icon(primaryAction.icon),
                  label: Text(primaryAction.label),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: theme.colorScheme.primary,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: secondaryAction.onTap,
                  icon: Icon(secondaryAction.icon),
                  label: Text(secondaryAction.label),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
