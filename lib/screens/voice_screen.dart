import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final _speech = SpeechToText();
  bool _available = false;
  bool _listening = false;
  String _text = 'Tap the mic and speak';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await _speech.initialize();
    if (mounted) setState(() => _available = ok);
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() {
      _text = '';
      _listening = true;
    });
    await _speech.listen(
      onResult: (r) {
        if (mounted) setState(() => _text = r.recognizedWords);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice control')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _listening ? Icons.mic : Icons.mic_none,
              size: 64,
              color: _listening ? Theme.of(context).colorScheme.error : null,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_text, textAlign: TextAlign.center),
            ),
            FilledButton(
              onPressed: _available ? _toggle : null,
              child: Text(_listening ? 'Stop' : 'Start listening'),
            ),
            if (!_available)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text('Speech recognition is not available'),
              ),
          ],
        ),
      ),
    );
  }
}
