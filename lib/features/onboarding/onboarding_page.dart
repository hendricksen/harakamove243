import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'onboarding_store.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  static const _slides = <({String title, String subtitle, String imageUrl, IconData icon})>[
    (
      title: 'Déménage en toute confiance',
      subtitle: 'Trouve un camion rapidement et planifie ton trajet en quelques minutes.',
      imageUrl:
          'https://images.unsplash.com/photo-1603721999048-1e2b4a8e1a21?auto=format&fit=crop&w=1400&q=60',
      icon: Icons.local_shipping_outlined,
    ),
    (
      title: 'Réservation simple',
      subtitle: 'Réserve un camion, ajoute tes infos et suis l’état de la mission.',
      imageUrl:
          'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1400&q=60',
      icon: Icons.calendar_month_outlined,
    ),
    (
      title: 'Chat instantané',
      subtitle: 'Discute avec le chauffeur, partage les détails et gagne du temps.',
      imageUrl:
          'https://images.unsplash.com/photo-1521791136064-7986c2920216?auto=format&fit=crop&w=1400&q=60',
      icon: Icons.chat_bubble_outline,
    ),
    (
      title: 'Inventaire & check-list',
      subtitle: 'Gère cartons, objets et rappels pour un déménagement sans stress.',
      imageUrl:
          'https://images.unsplash.com/photo-1604328698692-f76ea9498e76?auto=format&fit=crop&w=1400&q=60',
      icon: Icons.inventory_2_outlined,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<OnboardingStore>().markSeen();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  s.imageUrl,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    final expected = progress.expectedTotalBytes;
                                    final loaded = progress.cumulativeBytesLoaded;
                                    final value = expected == null ? null : loaded / expected;
                                    return ColoredBox(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      child: Center(
                                        child: SizedBox(
                                          width: 34,
                                          height: 34,
                                          child: CircularProgressIndicator(value: value, strokeWidth: 3),
                                        ),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return ColoredBox(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      child: const Center(
                                        child: Icon(Icons.image_not_supported_outlined, size: 44),
                                      ),
                                    );
                                  },
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.55),
                                        Colors.black.withValues(alpha: 0.10),
                                      ],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.20),
                                            borderRadius: BorderRadius.circular(18),
                                            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                                          ),
                                          child: Icon(s.icon, color: Colors.white),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.title,
                                                style: theme.textTheme.titleLarge?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                s.subtitle,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: Colors.white.withValues(alpha: 0.92),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_slides.length, (d) {
                            final active = d == _index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: active ? 18 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _finish,
                    child: const Text('Passer'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      if (_index < _slides.length - 1) {
                        await _controller.nextPage(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                        );
                        return;
                      }
                      await _finish();
                    },
                    child: Text(_index < _slides.length - 1 ? 'Suivant' : 'Commencer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
