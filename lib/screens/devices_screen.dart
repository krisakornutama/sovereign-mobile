import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../widgets/notice_bar.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<dynamic> _devices = const [];
  bool _loading = true;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _notice = null;
    });
    final r = await CacheService.instance
        .refresh('devices', context.read<ApiService>().devices);
    if (!mounted) return;
    setState(() {
      _devices = r.value ?? const [];
      _notice = r.message;
      _loading = false;
    });
  }

  Future<void> _toggle(String id, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().toggleRelay(id, on);
      await _load();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notice != null) NoticeBar(_notice!),
                Expanded(
                  child: _devices.isEmpty
                      ? const Center(child: Text('No devices'))
                      : ListView.builder(
                          itemCount: _devices.length,
                          itemBuilder: (ctx, i) {
                            final device = _devices[i];
                            final m = device is Map ? device : const {};
                            final id = m['id']?.toString() ?? '$i';
                            return ListTile(
                              leading: const Icon(Icons.device_hub),
                              title: Text(m['name']?.toString() ?? 'Device $i'),
                              trailing: Switch(
                                value: m['state'] == true || m['on'] == true,
                                onChanged: (v) => _toggle(id, v),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
