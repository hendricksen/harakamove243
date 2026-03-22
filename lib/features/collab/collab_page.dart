import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../auth/auth_store.dart';
import 'chat_store.dart';
import 'chat_thread_page.dart';
import 'new_chat_page.dart';

class CollabPage extends StatelessWidget {
  const CollabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final threads = context.watch<ChatStore>().threads;
    final df = DateFormat('dd/MM • HH:mm');

    return AppScaffold(
      title: 'Collaboration',
      actions: [
        IconButton(
          tooltip: 'Nouveau chat',
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NewChatPage())),
          icon: const Icon(Icons.add_comment_outlined),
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
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Projet partagé', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('MVP local. Ensuite: sync multi-utilisateurs (Firebase/Supabase).', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Text('Chauffeurs contactés', style: theme.textTheme.titleMedium)),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NewChatPage())),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Nouveau'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (threads.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.forum_outlined),
                title: Text('Aucune discussion'),
                subtitle: Text('Démarre un chat avec un chauffeur depuis Logistique.'),
              ),
            ),
          for (final t in threads)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(Icons.local_shipping, color: theme.colorScheme.onPrimaryContainer),
                ),
                title: Text(t.truckName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  t.lastMessage == null ? '—' : t.lastMessage!.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(df.format(t.updatedAt), style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ChatThreadPage(threadId: t.id)),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest,
            child: const ListTile(
              leading: Icon(Icons.call_outlined),
              title: Text('Appels intégrés (VoIP)'),
              subtitle: Text('À brancher: Twilio/Agora/Jitsi (selon choix).'),
            ),
          ),
        ],
      ),
    );
  }
}
