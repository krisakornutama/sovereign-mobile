import 'package:material_ui/material_ui.dart';

/// Thin banner above a list for offline or error messages.
class NoticeBar extends StatelessWidget {
  const NoticeBar(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
    );
  }
}
