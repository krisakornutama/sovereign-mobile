import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  String? _code;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan code')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                if (_code != null || capture.barcodes.isEmpty) return;
                final value = capture.barcodes.first.rawValue;
                if (value != null) setState(() => _code = value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _code == null ? 'Point the camera at a code' : 'Scanned: $_code',
            ),
          ),
          if (_code != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton(
                onPressed: () => setState(() => _code = null),
                child: const Text('Scan again'),
              ),
            ),
        ],
      ),
    );
  }
}
