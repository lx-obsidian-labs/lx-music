import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/player_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'comments_sheet.dart';

class PlayerScreen extends StatefulWidget {
  final Track track;
  const PlayerScreen({super.key, required this.track});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  bool _scrubbing = false;
  double _scrubValue = 0;
  Future<bool>? _likedFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _likedFuture ??= context.read<AppState>().isLiked(widget.track);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerService>();
    final app = context.read<AppState>();
    final t = p.current ?? widget.track;
    final pos = p.position;
    final dur = p.duration;
    final hasDuration = dur.inMilliseconds > 0;
    final value = hasDuration ? (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0) : 0.0;
    final sliderValue = _scrubbing ? _scrubValue : (value.isNaN ? 0.0 : value);

    return Scaffold(
      backgroundColor: LXColors.obsidian,
      appBar: AppBar(
        title: const Text('Now playing'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (p.error != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: LXColors.danger.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LXColors.danger.withValues(alpha: 0.5)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: LXColors.danger),
                        const SizedBox(width: 10),
                        Expanded(child: Text(p.error!, style: const TextStyle(color: LXColors.text, fontSize: 13))),
                      ]),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Center(
                    child: SizedBox(
                      width: 260,
                      height: 260,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: const LinearGradient(
                              colors: [LXColors.electricBlue, LXColors.electricIndigo],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: LXColors.electricBlue.withValues(alpha: 0.28),
                                blurRadius: 36,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.album_rounded, size: 130, color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    t.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: LXColors.text),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(t.artistName, style: const TextStyle(color: LXColors.muted, fontSize: 16)),
                  const SizedBox(height: 24),
                  Slider(
                    value: sliderValue,
                    activeColor: LXColors.electricBlue,
                    inactiveColor: LXColors.surface3,
                    onChanged: hasDuration
                        ? (v) => setState(() {
                              _scrubbing = true;
                              _scrubValue = v;
                            })
                        : null,
                    onChangeEnd: hasDuration
                        ? (v) {
                            setState(() => _scrubbing = false);
                            p.seek(Duration(milliseconds: (dur.inMilliseconds * v).toInt()));
                          }
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_fmt(pos), style: const TextStyle(color: LXColors.muted, fontSize: 12)),
                        Text(_fmt(dur), style: const TextStyle(color: LXColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 34,
                        tooltip: 'Previous',
                        onPressed: p.hasPrevious || (pos.inSeconds > 3 && p.current != null) ? p.prev : null,
                        icon: const Icon(Icons.skip_previous_rounded),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: const BoxDecoration(color: LXColors.primaryButton, shape: BoxShape.circle),
                        child: IconButton(
                          iconSize: 38,
                          tooltip: p.playing ? 'Pause' : 'Play',
                          onPressed: p.toggle,
                          icon: Icon(p.playing ? Icons.pause : Icons.play_arrow, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        iconSize: 34,
                        tooltip: 'Next',
                        onPressed: p.hasNext ? p.next : null,
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FutureBuilder<bool>(
                        future: _likedFuture,
                        builder: (context, s) => TextButton.icon(
                          onPressed: () async {
                            await app.toggleLike(t);
                            if (!mounted) return;
                            setState(() => _likedFuture = app.isLiked(t));
                          },
                          icon: Icon(
                            s.data == true ? Icons.favorite : Icons.favorite_border,
                            color: s.data == true ? LXColors.danger : LXColors.muted,
                          ),
                          label: Text(s.data == true ? 'Liked' : 'Like'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: LXColors.surface,
                          builder: (_) => ChangeNotifierProvider.value(
                            value: app,
                            child: CommentsSheet(track: t),
                          ),
                        ),
                        icon: const Icon(Icons.mode_comment_outlined, color: LXColors.muted),
                        label: const Text('Comments'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
