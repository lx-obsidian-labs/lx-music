import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  IconData _iconForType(String? type) {
    switch (type) {
      case 'upload':
        return Icons.cloud_done_outlined;
      case 'like':
        return Icons.favorite_border;
      case 'follow':
        return Icons.person_add_alt_1;
      case 'comment':
        return Icons.mode_comment_outlined;
      default:
        return Icons.bolt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: app.notifications(),
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = s.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 56, color: LXColors.muted),
                    const SizedBox(height: 12),
                    Text('No activity yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: LXColors.textMuted)),
                    const SizedBox(height: 6),
                    Text('Uploads, scan results, likes, follows, and comments will appear here.', textAlign: TextAlign.center, style: TextStyle(color: LXColors.muted)),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: LXColors.border),
            itemBuilder: (c, i) {
              final n = items[i];
              final type = n['type'] as String?;
              final created = (n['created_at'] as String?) ?? '';
              final when = created.length >= 16 ? created.substring(0, 16).replaceFirst('T', ' ') : created;
              return ListTile(
                leading: Icon(_iconForType(type), color: LXColors.electricBlue),
                title: Text((n['message'] as String?) ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: LXColors.text)),
                subtitle: Text(when.isEmpty ? (type ?? 'activity') : '${type ?? 'activity'} · $when', style: const TextStyle(color: LXColors.muted)),
              );
            },
          );
        },
      ),
    );
  }
}