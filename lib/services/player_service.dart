import 'dart:async';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/models.dart';

class PlayerService extends ChangeNotifier {
  static final PlayerService instance = PlayerService();

  final AudioPlayer player = AudioPlayer();
  Track? current;
  List<Track> queue = [];
  int index = 0;
  String? error;
  bool _initialized = false;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  DateTime _lastPositionNotify = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (e) {
      debugPrint('LX Music audio session failed: $e');
    }
    _subscriptions.add(player.playerStateStream.listen((_) => notifyListeners()));
    _subscriptions.add(player.positionStream.listen((_) {
      final now = DateTime.now();
      if (now.difference(_lastPositionNotify).inMilliseconds >= 250) {
        _lastPositionNotify = now;
        notifyListeners();
      }
    }));
    _subscriptions.add(player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        player.pause();
      }
    }));
    _subscriptions.add(player.playbackEventStream.listen((_) {}, onError: (Object e, StackTrace st) {
      error = 'Playback failed.';
      debugPrint('LX Music playback stream error: $e');
      notifyListeners();
    }));
  }

  Future<void> playTrack(Track t, {List<Track>? list, int? at}) async {
    if (list != null) {
      queue = List.from(list);
      final found = at ?? queue.indexWhere((x) => x.id == t.id);
      index = found >= 0 ? found : 0;
    }
    current = t;
    error = null;
    notifyListeners();
    try {
      if (!await File(t.filePath).exists()) {
        error = 'Audio file is no longer available on this device.';
        notifyListeners();
        return;
      }
      await player.setFilePath(t.filePath);
      await player.play();
      error = null;
    } catch (e) {
      error = 'Could not play "${t.title}". The file may be unsupported or missing.';
      debugPrint('LX Music playback error: $e');
    }
    notifyListeners();
  }

  Future<void> toggle() async {
    if (current == null) return;
    try {
      if (player.playing) {
        await player.pause();
      } else {
        await player.play();
      }
      error = null;
    } catch (e) {
      error = 'Playback could not be resumed.';
      debugPrint('LX Music toggle error: $e');
    }
    notifyListeners();
  }

  Future<void> seek(Duration d) async {
    final max = duration;
    if (max <= Duration.zero) return;
    try {
      await player.seek(d < Duration.zero ? Duration.zero : (d > max ? max : d));
    } catch (e) {
      debugPrint('LX Music seek error: $e');
    }
  }

  Future<void> next() async {
    if (queue.isEmpty) return;
    if (index < queue.length - 1) {
      index++;
      await playTrack(queue[index]);
    } else {
      await player.pause();
      await player.seek(Duration.zero);
      notifyListeners();
    }
  }

  Future<void> prev() async {
    if (queue.isEmpty) return;
    if (player.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (index > 0) {
      index--;
      await playTrack(queue[index]);
    } else {
      await seek(Duration.zero);
    }
  }

  Duration get position => player.position;
  Duration get duration => player.duration ?? Duration.zero;
  bool get playing => player.playing;
  bool get hasNext => queue.isNotEmpty && index < queue.length - 1;
  bool get hasPrevious => queue.isNotEmpty && index > 0;

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    player.dispose();
    super.dispose();
  }
}
