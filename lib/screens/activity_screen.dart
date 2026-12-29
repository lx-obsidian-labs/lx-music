import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late Future<List<Map<String, Object?>>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().notifications();
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().notifications());
  }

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
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: () async {
              await app.markNotificationsRead();
              if (mounted) _reload();
            },
            icon: const Icon(Icons.done_all),
          ),
          IconButton(tooltip: 'Refresh', onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _future,
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: LXColors.danger, size: 40),
                    const SizedBox(height: 12),
                    const Text('Could not load activity.', style: TextStyle(color: LXColors.text)),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _reload, child: const Text('Retry')),
                  ],
                ),
              ),
            );
          }
          final items = s.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 56, color: LXColors.muted),
                    const SizedBox(height: 12),
                    const Text('No activity yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: LXColors.text)),
                    const SizedBox(height: 6),
                    const Text(
                      'Uploads, scan results, likes, follows, and comments will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: LXColors.muted),
                    ),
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
              final unread = (n['read_flag'] as int?) == 0;
              return ListTile(
                leading: Icon(_iconForType(type), color: unread ? LXColors.electricBlue : LXColors.muted),
                title: Text(
                  (n['message'] as String?) ?? '',
                  style: TextStyle(fontWeight: unread ? FontWeight.w700 : FontWeight.w500, color: LXColors.text),
                ),
                subtitle: Text(
                  when.isEmpty ? (type ?? 'activity') : '${type ?? 'activity'}  ·  $when',
                  style: const TextStyle(color: LXColors.muted),
                ),
                trailing: unread ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: LXColors.electricBlue, shape: BoxShape.circle)) : null,
              );
            },
          );
        },
      ),
    );
  }
}
