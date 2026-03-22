import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'inventory_store.dart';
import 'voice_add_page.dart';

class CartonDetailPage extends StatelessWidget {
  const CartonDetailPage({super.key, required this.cartonCode});

  final String cartonCode;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final carton = store.findByCode(cartonCode);

    if (carton == null) {
      return const AppScaffold(
        title: 'Carton',
        child: Center(child: Text('Carton introuvable.')),
      );
    }

    return AppScaffold(
      title: '${carton.label} • ${carton.code}',
      actions: [
        IconButton(
          tooltip: 'Ajouter par dictée',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => VoiceAddPage(cartonCode: carton.code)),
          ),
          icon: const Icon(Icons.mic),
        ),
        IconButton(
          tooltip: 'Photo',
          onPressed: () async {
            final picker = ImagePicker();
            final x = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
            if (x == null) return;
            if (!context.mounted) return;
            await context.read<InventoryStore>().addPhotoPath(cartonCode: carton.code, path: x.path);
          },
          icon: const Icon(Icons.add_a_photo_outlined),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _SectionTitle(title: 'Photos'),
          const SizedBox(height: 10),
          if (carton.photoPaths.isEmpty)
            const _EmptyCard(text: "Aucune photo pour l’instant."),
          if (carton.photoPaths.isNotEmpty)
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: carton.photoPaths.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final path = carton.photoPaths[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: AspectRatio(
                      aspectRatio: 1.2,
                      child: Image.file(File(path), fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(child: _SectionTitle(title: 'Objets')),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VoiceAddPage(cartonCode: carton.code)),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (carton.items.isEmpty)
            const _EmptyCard(text: "Aucun objet dans ce carton."),
          for (final item in carton.items)
            Card(
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.category_outlined),
                title: Text(item.name),
                subtitle: Text('${item.quantity} • ${item.location ?? '—'}'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(text),
      ),
    );
  }
}
