import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_store.dart';
import '../logistics/trucks_store.dart';
import '../../ui/pages/info_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  bool _driver = false;
  final Set<String> _selectedTruckIds = {};

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _socialLogin(String provider) async {
    final p = provider.trim().toLowerCase();
    if (p.isEmpty) return;

    final alias = p.replaceAll(' ', '_');
    _email.text = 'user_$alias@social.local';
    _password.text = 'social';
    await _submit();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await context.read<AuthStore>().login(
            email: _email.text,
            password: _password.text,
            role: _driver ? 'driver' : 'client',
            driverTruckIds: _selectedTruckIds.toList(),
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trucks = context.watch<TrucksStore>().visible;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.tertiary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.14),
                    Colors.black.withValues(alpha: 0.28),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Icon(Icons.local_shipping, color: theme.colorScheme.onPrimaryContainer),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Haraka Move', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 2),
                                        Text('Connexion', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: false, icon: Icon(Icons.person_outline), label: Text('Client')),
                                  ButtonSegment(value: true, icon: Icon(Icons.local_shipping_outlined), label: Text('Chauffeur')),
                                ],
                                selected: {_driver},
                                onSelectionChanged: (v) => setState(() {
                                  _driver = v.first;
                                  if (!_driver) _selectedTruckIds.clear();
                                }),
                                showSelectedIcon: false,
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.alternate_email),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _password,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: 'Mot de passe',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                  ),
                                ),
                              ),
                              if (_driver) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text('Mes camions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Sélectionne un ou plusieurs camions.',
                                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 10),
                                      for (final t in trucks)
                                        CheckboxListTile(
                                          contentPadding: EdgeInsets.zero,
                                          value: _selectedTruckIds.contains(t.id),
                                          onChanged: (v) => setState(() {
                                            if (v == true) {
                                              _selectedTruckIds.add(t.id);
                                            } else {
                                              _selectedTruckIds.remove(t.id);
                                            }
                                          }),
                                          title: Text(t.name),
                                          subtitle: Text('${t.brand} • ${t.plate} • ${t.capacityM3.toStringAsFixed(0)} m³'),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              FilledButton(
                                onPressed: _loading ? null : _submit,
                                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                                child: _loading
                                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Se connecter'),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      'Ou continuer avec',
                                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _loading ? null : () => _socialLogin('google'),
                                    icon: const Icon(Icons.g_mobiledata),
                                    label: const Text('Google'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _loading ? null : () => _socialLogin('instagram'),
                                    icon: const Icon(Icons.camera_alt_outlined),
                                    label: const Text('Instagram'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _loading ? null : () => _socialLogin('facebook'),
                                    icon: const Icon(Icons.facebook),
                                    label: const Text('Facebook'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _loading ? null : () => _socialLogin('x'),
                                    icon: const Icon(Icons.close),
                                    label: const Text('X'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const InfoPage(
                                            title: 'Face/Touch ID',
                                            subtitle: 'MVP: biométrie à brancher (local_auth).',
                                            icon: Icons.fingerprint,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.fingerprint),
                                      label: const Text('Face/Touch ID'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'MVP local (hors-ligne). Plus tard: comptes + sync.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
