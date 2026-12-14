import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/theme_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _pushStatus;
  bool _pushBusy = false;

  Future<void> _registerPush() async {
    setState(() {
      _pushBusy = true;
      _pushStatus = null;
    });
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.register();
      final token = await messaging.onRegistered.first
          .timeout(const Duration(seconds: 10));
      if (mounted) setState(() => _pushStatus = token);
    } catch (e) {
      if (mounted) setState(() => _pushStatus = 'Push not configured: $e');
    } finally {
      if (mounted) setState(() => _pushBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Theme'),
            trailing: DropdownButton<ThemeMode>(
              value: theme.mode,
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: (m) {
                if (m != null) theme.setMode(m);
              },
            ),
          ),
          SwitchListTile(
            title: const Text('High contrast'),
            value: theme.highContrast,
            onChanged: theme.setHighContrast,
          ),
          ListTile(
            title: const Text('Text size'),
            subtitle: Slider(
              value: theme.textScale,
              min: 0.8,
              max: 1.6,
              divisions: 8,
              label: theme.textScale.toStringAsFixed(1),
              onChanged: theme.setTextScale,
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Push notifications'),
            subtitle: Text(_pushStatus ?? 'Not registered'),
            trailing: FilledButton(
              onPressed: _pushBusy ? null : _registerPush,
              child: _pushBusy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Register'),
            ),
          ),
        ],
      ),
    );
  }
}
