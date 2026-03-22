import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../../ui/pages/info_page.dart';
import '../auth/auth_store.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthStore>();

    return AppScaffold(
      title: 'Compte',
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
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: theme.colorScheme.primary,
                  ),
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profil', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        auth.email ?? 'Local session',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        auth.role == 'driver'
                            ? 'Rôle: Chauffeur • ${auth.driverTruckIds.length} camion(s)'
                            : 'Rôle: Client',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text('Sécurité', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Changer le mot de passe'),
              subtitle: const Text('MVP: à brancher (backend).'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'Changer le mot de passe',
                    subtitle: 'Nécessite un backend / comptes utilisateurs.',
                    icon: Icons.lock_outline,
                  ),
                ),
              ),
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Vérification du compte'),
              subtitle: const Text('MVP: à brancher.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'Vérification du compte',
                    subtitle: 'MVP: vérification (KYC/Email/SMS) à ajouter.',
                    icon: Icons.verified_user_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Session', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Déconnexion'),
              subtitle: const Text('Fermer la session actuelle.'),
              onTap: () => context.read<AuthStore>().logout(),
            ),
          ),
        ],
      ),
    );
  }
}
