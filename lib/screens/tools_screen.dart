import 'package:material_ui/material_ui.dart';

import 'crisis_screen.dart';
import 'energy_screen.dart';
import 'location_screen.dart';
import 'photo_screen.dart';
import 'reminders_screen.dart';
import 'scan_screen.dart';
import 'settings_screen.dart';
import 'voice_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  static final _items = [
    ('Crisis mode', Icons.warning_amber, const CrisisScreen()),
    ('Energy insights', Icons.bolt, const EnergyScreen()),
    ('Reminders', Icons.checklist, const RemindersScreen()),
    ('Scan code', Icons.qr_code_scanner, const ScanScreen()),
    ('Photo capture', Icons.photo_camera, const PhotoScreen()),
    ('Location', Icons.location_on, const LocationScreen()),
    ('Voice control', Icons.mic, const VoiceScreen()),
    ('Settings', Icons.settings, const SettingsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (ctx, i) {
          final (title, icon, screen) = _items[i];
          return ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen)),
          );
        },
      ),
    );
  }
}
