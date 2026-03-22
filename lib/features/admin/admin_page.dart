import 'package:flutter/material.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'signature_page.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Admin',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.secondaryContainer,
                  theme.colorScheme.tertiaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Documents & Paiements', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('MVP local. Ensuite: paiement + signature + push.', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignaturePage())),
                        icon: const Icon(Icons.draw_outlined),
                        label: const Text('Signer'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('À brancher: Stripe + Apple Pay / Google Pay.')),
                          );
                        },
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Payer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest,
            child: const ListTile(
              leading: Icon(Icons.notifications_active_outlined),
              title: Text('Notifications'),
              subtitle: Text('MVP: notifications locales; ensuite: Push (FCM/APNs).'),
            ),
          ),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest,
            child: const ListTile(
              leading: Icon(Icons.cloud_off_outlined),
              title: Text('Mode hors-ligne'),
              subtitle: Text('Stockage local Hive/SQLite; sync plus tard.'),
            ),
          ),
        ],
      ),
    );
  }
}
