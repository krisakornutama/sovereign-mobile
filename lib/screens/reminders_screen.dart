import 'package:material_ui/material_ui.dart';

import '../services/cache_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const _key = 'reminders';

  final _cache = CacheService.instance;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = await _cache.get(_key);
    if (!mounted || saved is! List) return;
    setState(() => _items = saved.whereType<Map>().map(Map<String, dynamic>.from).toList());
  }

  Future<void> _save() => _cache.put(_key, _items);

  Future<void> _add() async {
    final ctrl = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New reminder'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Title'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    final text = title?.trim() ?? '';
    if (text.isNotEmpty) {
      setState(() => _items.add({'title': text, 'done': false}));
      await _save();
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: _add)],
      ),
      body: _items.isEmpty
          ? const Center(child: Text('No reminders'))
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (ctx, i) {
                final item = _items[i];
                return CheckboxListTile(
                  title: Text(item['title']?.toString() ?? ''),
                  value: item['done'] == true,
                  onChanged: (v) async {
                    setState(() => item['done'] = v ?? false);
                    await _save();
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      setState(() => _items.removeAt(i));
                      await _save();
                    },
                  ),
                );
              },
            ),
    );
  }
}
