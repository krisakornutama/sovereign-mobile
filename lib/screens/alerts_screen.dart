import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../widgets/notice_bar.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<dynamic> _alerts = const [];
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
        .refresh('alerts', context.read<ApiService>().alerts);
    if (!mounted) return;
    setState(() {
      _alerts = r.value ?? const [];
      _notice = r.message;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notice != null) NoticeBar(_notice!),
                Expanded(
                  child: _alerts.isEmpty
                      ? const Center(child: Text('No alerts'))
                      : ListView.builder(
                          itemCount: _alerts.length,
                          itemBuilder: (ctx, i) {
                            final alert = _alerts[i];
                            final m = alert is Map ? alert : const {};
                            return ListTile(
                              leading: const Icon(Icons.warning_amber),
                              title: Text(m['title']?.toString() ??
                                  m['message']?.toString() ??
                                  'Alert'),
                              subtitle: Text(m['createdAt']?.toString() ?? ''),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
