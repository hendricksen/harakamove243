import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../logistics/trucks_store.dart';
import 'chat_store.dart';
import 'chat_thread_page.dart';

class NewChatPage extends StatelessWidget {
  const NewChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trucks = context.watch<TrucksStore>().visible;

    return AppScaffold(
      title: 'Nouveau chat',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.chat_bubble_outline),
              title: Text('Choisir un chauffeur'),
              subtitle: Text('Démarrer une conversation avant de réserver.'),
            ),
          ),
          const SizedBox(height: 12),
          for (final t in trucks)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(Icons.local_shipping, color: theme.colorScheme.onPrimaryContainer),
                ),
                title: Text(t.name),
                subtitle: Text('${t.brand} • ${t.plate} • ${t.capacityM3.toStringAsFixed(0)} m³'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final thread = await context.read<ChatStore>().openThread(truckId: t.id, truckName: t.name);
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => ChatThreadPage(threadId: thread.id)),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
