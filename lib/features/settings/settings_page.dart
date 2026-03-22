import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../auth/auth_store.dart';
import '../notifications/notifications_page.dart';
import '../notifications/notifications_store.dart';
import '../ratings/ratings_page.dart';
import '../ratings/ratings_store.dart';
import '../reservations/my_reservations_missions_page.dart';
import '../reservations/reservations_store.dart';
import '../../ui/pages/info_page.dart';
import 'account_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthStore>();
    final inbox = context.watch<NotificationsInboxStore>();
    final ratings = context.watch<RatingsStore>();
    final reservations = context.watch<ReservationsStore>();

    return AppScaffold(
      title: 'Paramètres',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountSettingsPage())),
            child: Ink(
              padding: const EdgeInsets.all(16),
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
                        Text('Compte', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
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
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Général', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('Paramètres du compte'),
              subtitle: const Text('Profil, session, sécurité (MVP).'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountSettingsPage())),
            ),
          ),
          Card(
            elevation: 0,
            child: SwitchListTile.adaptive(
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (_) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const InfoPage(
                      title: 'Mode sombre',
                      subtitle: 'MVP: suit le thème système. Préférence utilisateur à ajouter.',
                      icon: Icons.dark_mode_outlined,
                    ),
                  ),
                );
              },
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode sombre'),
              subtitle: const Text('MVP: suit le thème système.'),
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.language_outlined),
              title: const Text('Langue'),
              subtitle: const Text('Français'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'Langue',
                    subtitle: 'MVP: Français. Sélecteur de langue à ajouter.',
                    icon: Icons.language_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Activité', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.notifications_none_outlined),
              title: const Text('Notifications'),
              subtitle: Text('${inbox.unreadCount} non lue(s)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage())),
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Réservations'),
              subtitle: Text('${reservations.items.length} au total'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyReservationsMissionsPage())),
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('Étoiles'),
              subtitle: Text('${ratings.items.length} note(s)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RatingsPage())),
            ),
          ),
          const SizedBox(height: 14),
          Text('Données', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.cloud_off_outlined),
              title: const Text('Mode hors-ligne'),
              subtitle: const Text('Hive local (inventaire, réservations, inbox).'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'Mode hors-ligne',
                    subtitle: 'Données stockées localement (Hive). Sync cloud à ajouter.',
                    icon: Icons.cloud_off_outlined,
                  ),
                ),
              ),
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Nettoyer le cache (MVP)'),
              subtitle: const Text('À brancher: suppression contrôlée.'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoPage(
                    title: 'Nettoyer le cache',
                    subtitle: 'MVP: nettoyage contrôlé à implémenter.',
                    icon: Icons.delete_outline,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('À propos', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Haraka Move'),
              subtitle: Text('Version MVP'),
            ),
          ),
        ],
      ),
    );
  }
}
