import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import 'inventory_store.dart';
import 'voice_parser.dart';

class VoiceAddPage extends StatefulWidget {
  const VoiceAddPage({super.key, this.cartonCode});

  final String? cartonCode;

  @override
  State<VoiceAddPage> createState() => _VoiceAddPageState();
}

class _VoiceAddPageState extends State<VoiceAddPage> {
  final stt.SpeechToText _stt = stt.SpeechToText();
  bool _available = false;
  bool _listening = false;
  String _text = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await _stt.initialize();
    if (!mounted) return;
    setState(() => _available = ok);
  }

  Future<void> _toggle() async {
    if (!_available) return;

    if (_listening) {
      await _stt.stop();
      if (!mounted) return;
      setState(() => _listening = false);
      return;
    }

    setState(() => _listening = true);
    await _stt.listen(
      localeId: 'fr_FR',
      onResult: (r) {
        if (!mounted) return;
        setState(() => _text = r.recognizedWords);
      },
    );
  }

  @override
  void dispose() {
    _stt.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Dictée vocale',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                _available
                    ? (_text.isEmpty ? 'Dis par exemple: "Ajouter trois chaises en bois dans Salon".' : _text)
                    : "La reconnaissance vocale n'est pas disponible (permission / service).",
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _available ? _toggle : null,
              icon: Icon(_listening ? Icons.stop : Icons.mic),
              label: Text(_listening ? 'Stop' : 'Parler'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: _text.isEmpty
                  ? null
                  : () async {
                      final item = VoiceParser.parse(_text);
                      if (item == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Je n\'ai pas compris. Essaie une phrase plus simple.')),
                        );
                        return;
                      }

                      final code = widget.cartonCode;
                      if (code == null || code.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Aucun carton sélectionné. Ouvre un carton puis ajoute.')),
                        );
                        return;
                      }

                      await context.read<InventoryStore>().addItem(cartonCode: code, item: item);
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter à l’inventaire'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ),
      ),
    );
  }
}
