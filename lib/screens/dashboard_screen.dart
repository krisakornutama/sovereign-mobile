import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../state/auth_state.dart';
import '../widgets/notice_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _health;
  List<dynamic> _alerts = const [];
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
    final api = context.read<ApiService>();
    final cache = CacheService.instance;
    final health = await cache.refresh('health', api.health);
    final alerts = await cache.refresh('alerts', api.alerts);
    final devices = await cache.refresh('devices', api.devices);
    if (!mounted) return;
    setState(() {
      _health = health.value;
      _alerts = alerts.value ?? const [];
      _devices = devices.value ?? const [];
      _notice = health.message ?? alerts.message ?? devices.message;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthState>().logout(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notice != null) NoticeBar(_notice!),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.favorite),
                          title: const Text('System health'),
                          subtitle: Text(
                            _health?['status']?.toString() ??
                                (_health == null ? 'Unknown' : 'Reachable'),
                          ),
                        ),
                      ),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.warning_amber),
                          title: const Text('Active alerts'),
                          subtitle: Text('${_alerts.length}'),
                        ),
                      ),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.devices),
                          title: const Text('Devices'),
                          subtitle: Text('${_devices.length}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
