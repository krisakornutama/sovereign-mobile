import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../widgets/notice_bar.dart';

class CrisisScreen extends StatefulWidget {
  const CrisisScreen({super.key});

  @override
  State<CrisisScreen> createState() => _CrisisScreenState();
}

class _CrisisScreenState extends State<CrisisScreen> {
  List<dynamic> _modes = const [];
  bool _loading = true;
  bool _busy = false;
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
        .refresh('crisis_modes', context.read<ApiService>().crisisModes);
    if (!mounted) return;
    setState(() {
      _modes = r.value ?? const [];
      _notice = r.message;
      _loading = false;
    });
  }

  Future<void> _activate(String id, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activate crisis mode?'),
        content: Text('This will activate \"$label\". Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Activate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().activateCrisis(id);
      messenger.showSnackBar(SnackBar(content: Text('Activated $label')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crisis mode'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_notice != null) NoticeBar(_notice!),
                Expanded(
                  child: _modes.isEmpty
                      ? const Center(child: Text('No crisis modes'))
                      : ListView.builder(
                          itemCount: _modes.length,
                          itemBuilder: (ctx, i) {
                            final mode = _modes[i];
                            final m = mode is Map ? mode : const {};
                            final id = m['mode']?.toString() ??
                                m['id']?.toString() ??
                                '$i';
                            final label = m['name']?.toString() ?? id;
                            return ListTile(
                              leading:
                                  const Icon(Icons.warning, color: Colors.red),
                              title: Text(label),
                              trailing: FilledButton(
                                onPressed: _busy
                                    ? null
                                    : () => _activate(id, label),
                                child: const Text('Activate'),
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
