import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

class CommentsSheet extends StatefulWidget {
  final Track track;
  const CommentsSheet({super.key, required this.track});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final ctrl = TextEditingController();
  late Future<List<Comment>> _future;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().comments(widget.track);
  }

  void _reload() {
    setState(() => _future = context.read<AppState>().comments(widget.track));
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = ctrl.text.trim();
    if (text.isEmpty || sending) return;
    setState(() => sending = true);
    final ok = await context.read<AppState>().addComment(widget.track, text);
    if (!mounted) return;
    if (ok) {
      ctrl.clear();
      _reload();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not post comment. Please try again.')),
      );
    }
    setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height - keyboard - 24;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SizedBox(
          height: (maxHeight < 360 ? maxHeight : 360.0).toDouble(),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: LXColors.border, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 12),
              const Text('Comments', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: LXColors.text)),
              const SizedBox(height: 4),
              Text(widget.track.title, style: const TextStyle(color: LXColors.muted, fontSize: 12)),
              const Divider(height: 16),
              Expanded(
                child: FutureBuilder<List<Comment>>(
                  future: _future,
                  builder: (c, s) {
                    if (s.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (s.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Could not load comments.', style: TextStyle(color: LXColors.danger)),
                            TextButton(onPressed: _reload, child: const Text('Retry')),
                          ],
                        ),
                      );
                    }
                    final items = s.data ?? [];
                    if (items.isEmpty) {
                      return const Center(
                        child: Text('No comments yet. Start the conversation.', style: TextStyle(color: LXColors.muted)),
                      );
                    }
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (c, i) {
                        final m = items[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: LXColors.surface2,
                            child: Text(
                              m.username.isNotEmpty ? m.username[0].toUpperCase() : '?',
                              style: const TextStyle(color: LXColors.muted),
                            ),
                          ),
                          title: Text(m.username, style: const TextStyle(fontWeight: FontWeight.w700, color: LXColors.text)),
                          subtitle: Text(m.text, style: const TextStyle(color: LXColors.muted)),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment...',
                          counterText: '',
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: sending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.send_rounded, color: LXColors.electricBlue),
                      onPressed: sending ? null : _send,
                      tooltip: 'Send comment',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
