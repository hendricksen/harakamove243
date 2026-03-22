import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'notifications_store.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inbox = context.watch<NotificationsInboxStore>();
    final df = DateFormat('dd/MM • HH:mm');

    return AppScaffold(
      title: 'Notifications',
      actions: [
        IconButton(
          tooltip: 'Tout marquer comme lu',
          onPressed: inbox.items.isEmpty ? null : () => context.read<NotificationsInboxStore>().markAllRead(),
          icon: const Icon(Icons.done_all),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (inbox.items.isEmpty)
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const ListTile(
                leading: Icon(Icons.notifications_none_outlined),
                title: Text('Aucune notification'),
                subtitle: Text('Les nouvelles missions apparaîtront ici.'),
              ),
            ),
          for (final n in inbox.items)
            Card(
              elevation: 0,
              color: n.read ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.secondaryContainer,
              child: ListTile(
                leading: Icon(n.read ? Icons.notifications_outlined : Icons.notifications_active_outlined),
                title: Text(n.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text('${n.body}\n${df.format(n.createdAt)}'),
                isThreeLine: true,
                onTap: () => context.read<NotificationsInboxStore>().markRead(n.id),
              ),
            ),
        ],
      ),
    );
  }
}
