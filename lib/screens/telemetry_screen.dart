import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../widgets/notice_bar.dart';

class TelemetryScreen extends StatefulWidget {
  const TelemetryScreen({super.key});

  @override
  State<TelemetryScreen> createState() => _TelemetryScreenState();
}

class _TelemetryScreenState extends State<TelemetryScreen> {
  static const _interval = Duration(seconds: 10);

  List<dynamic> _items = const [];
  bool _loading = true;
  String? _notice;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(_interval, (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _notice = null;
      });
    }
    final r = await CacheService.instance
        .refresh('telemetry', context.read<ApiService>().telemetry);
    if (!mounted) return;
    setState(() {
      if (r.value != null) _items = r.value!;
      _notice = r.message;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Telemetry'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notice != null) NoticeBar(_notice!),
                Expanded(
                  child: _items.isEmpty
                      ? const Center(child: Text('No telemetry yet'))
                      : ListView.builder(
                          itemCount: _items.length,
                          itemBuilder: (ctx, i) {
                            final item = _items[i];
                            final m = item is Map ? item : const {};
                            return ListTile(
                              leading: const Icon(Icons.sensors),
                              title: Text(m['name']?.toString() ?? 'Sensor $i'),
                              subtitle: Text(m['value']?.toString() ?? ''),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
