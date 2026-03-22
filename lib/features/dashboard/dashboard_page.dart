import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_store.dart';
import '../admin/admin_page.dart';
import '../logistics/logistics_page.dart';
import '../notifications/notifications_page.dart';
import '../notifications/notifications_store.dart';
import '../reservations/reservations_page.dart';
import '../settings/settings_page.dart';
import 'moving_article_details_page.dart';
import '../reservations/my_reservations_missions_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _suggestedMovingArticles = <({String title, String subtitle, String imageUrl, String description, IconData icon})>[
    (
      title: 'Cartons',
      subtitle: 'Double cannelure',
      imageUrl: 'https://images.unsplash.com/photo-1585675100414-1a6e1e6bcd9a?auto=format&fit=crop&w=1400&q=60',
      description: 'Prépare plusieurs tailles (S/M/L). Les cartons double cannelure protègent mieux les objets fragiles et se déforment moins pendant le transport.',
      icon: Icons.inventory_2_outlined,
    ),
    (
      title: 'Film étirable',
      subtitle: 'Protection rapide',
      imageUrl: 'https://images.unsplash.com/photo-1616627986805-5e6f27bb1e76?auto=format&fit=crop&w=1400&q=60',
      description: 'Idéal pour regrouper des objets, protéger les tissus et éviter les rayures. Utilise-le aussi pour sécuriser les tiroirs et les portes d’armoires.',
      icon: Icons.layers_outlined,
    ),
    (
      title: 'Housses',
      subtitle: 'Matelas / canapé',
      imageUrl: 'https://images.unsplash.com/photo-1616047006789-b7af5afb8dbd?auto=format&fit=crop&w=1400&q=60',
      description: 'Les housses protègent de la poussière et des frottements. Indispensable pour matelas, canapé et textiles clairs, surtout en saison humide.',
      icon: Icons.bed_outlined,
    ),
    (
      title: 'Adhésif',
      subtitle: 'Large + solide',
      imageUrl: 'https://images.unsplash.com/photo-1586864387789-628af9feed72?auto=format&fit=crop&w=1400&q=60',
      description: 'Prends un adhésif large et résistant. Fais un double croisement au fond des cartons et renforce les coins si les objets sont lourds.',
      icon: Icons.construction_outlined,
    ),
    (
      title: 'Couvertures',
      subtitle: 'Anti-rayures',
      imageUrl: 'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?auto=format&fit=crop&w=1400&q=60',
      description: 'Les couvertures de déménagement protègent les meubles et l’électroménager. Ajoute des sangles pour éviter que ça glisse dans le camion.',
      icon: Icons.checkroom_outlined,
    ),
    (
      title: 'Diable',
      subtitle: 'Objets lourds',
      imageUrl: 'https://images.unsplash.com/photo-1581092921461-39b21c10b014?auto=format&fit=crop&w=1400&q=60',
      description: 'Un diable te fait gagner du temps et protège ton dos. Parfait pour frigo, machine à laver, cartons lourds. Pense aux sangles.',
      icon: Icons.handyman_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = context.watch<AuthStore>().email;
    final unread = context.watch<NotificationsInboxStore>().unreadCount;
    final name = _displayName(email);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text('Accueil', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
                  child: Ink(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bonjour,', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                _TopIcon(
                  icon: Icons.notifications_none_outlined,
                  badge: unread,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage())),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _BalanceCard(
              onGetCard: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminPage())),
            ),
            const SizedBox(height: 16),
            Text('Actions rapides', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Camions',
                    subtitle: 'Voir les camions proches',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LogisticsPage())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'Mes réservations',
                    subtitle: 'Voir l’historique',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReservationsPage())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _WideActionCard(
              icon: Icons.history,
              title: 'Historique',
              subtitle: 'Voir l’historique complet',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReservationsPage())),
            ),
            const SizedBox(height: 14),
            Text('Articles proposés', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _suggestedMovingArticles.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final a = _suggestedMovingArticles[i];
                  return _SuggestedMoveArticleCard(
                    title: a.title,
                    subtitle: a.subtitle,
                    icon: a.icon,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MovingArticleDetailsPage(
                            title: a.title,
                            subtitle: a.subtitle,
                            imageUrl: a.imageUrl,
                            description: a.description,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Text('Raccourcis', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickAction(
                  icon: Icons.qr_code_scanner,
                  label: 'Scanner QR',
                  onTap: () => _showHint(context, 'Ouvre Inventaire > Scanner QR.'),
                ),
                _QuickAction(
                  icon: Icons.mic,
                  label: 'Dictée',
                  onTap: () => _showHint(context, 'Ouvre un carton puis Ajouter par dictée.'),
                ),
                _QuickAction(
                  icon: Icons.notifications_active_outlined,
                  label: 'Rappels',
                  onTap: () => _showHint(context, 'Phase suivante: notifications locales.'),
                ),
                _QuickAction(
                  icon: Icons.draw_outlined,
                  label: 'Signature',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminPage())),
                ),
                _QuickAction(
                  icon: Icons.receipt_long_outlined,
                  label: 'Réservations',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyReservationsMissionsPage())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static void _showHint(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  static String _displayName(String? email) {
    final e = (email ?? '').trim();
    if (e.isEmpty) return 'Utilisateur';
    final at = e.indexOf('@');
    if (at <= 0) return e;
    final raw = e.substring(0, at).trim();
    if (raw.isEmpty) return e;
    return raw[0].toUpperCase() + raw.substring(1);
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.onGetCard});

  final VoidCallback onGetCard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFFE6951A),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Solde', style: theme.textTheme.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.92), fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text('0 FC', style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('1 USD ≈ 2 450 FC', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.92))),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: onGetCard,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: const Text('Obtenir une carte'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer, size: 20),
              ),
              const SizedBox(height: 10),
              Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideActionCard extends StatelessWidget {
  const _WideActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _TopIcon extends StatelessWidget {
  const _TopIcon({required this.icon, required this.badge, required this.onTap});

  final IconData icon;
  final int? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: Icon(icon, size: 20)),
            if (badge != null && badge! > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.colorScheme.surface, width: 2),
                  ),
                  child: Text(
                    badge! > 99 ? '99+' : badge.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onError, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SuggestedMoveArticleCard extends StatelessWidget {
  const _SuggestedMoveArticleCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 170,
      child: Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerHighest,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: theme.colorScheme.primaryContainer,
                  ),
                  child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
