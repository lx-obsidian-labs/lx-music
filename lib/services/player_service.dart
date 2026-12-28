import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'lx_audio_handler.dart';

class PlayerService extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();
  late LxAudioHandler audioHandler;
  Track? current;
  List<Track> queue = [];
  int index = 0;
  bool _initialized = false;
  bool _disposed = false;
  Future<void>? _initFuture;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool autoplayNext = true;
  bool shuffleEnabled = false;
  int repeatMode = 0;
  double playbackSpeed = 1.0;
  Timer? _sleepTimer;
  DateTime? sleepTimerEndsAt;
  String? playbackError;
  Future<void> Function(Track track)? onTrackStarted;

  Future<void> init() {
    if (_initialized) return Future<void>.value();
    return _initFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      final preferences = await SharedPreferences.getInstance();
      autoplayNext = preferences.getBool('settings_autoplay_next') ?? true;
      shuffleEnabled = preferences.getBool('settings_shuffle') ?? false;
      repeatMode = (preferences.getInt('settings_repeat_mode') ?? 0).clamp(0, 2).toInt();
      playbackSpeed = (preferences.getDouble('settings_playback_speed') ?? 1.0).clamp(0.5, 2.0).toDouble();
      await player.setSpeed(playbackSpeed);
      audioHandler = await AudioService.init<LxAudioHandler>(
        builder: () => LxAudioHandler(player, onSkipToQueueItem: _playQueueIndex),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.lxobsidianlabs.lx_music.audio',
          androidNotificationChannelName: 'LX Music playback',
          androidNotificationOngoing: true,
          androidShowNotificationBadge: false,
        ),
      );
      _initialized = true;
      _subscriptions.add(player.playerStateStream.listen((_) => _notify()));
      _subscriptions.add(player.positionStream.listen((_) => _notify()));
      _subscriptions.add(player.processingStateStream.listen((state) {
        if (state == ProcessingState.completed) {
          if (repeatMode == 2 && current != null) {
            player.seek(Duration.zero).then((_) => player.play());
          } else if (autoplayNext || repeatMode == 1) {
            next();
          } else {
            _notify();
          }
        } else {
          _notify();
        }
      }));
      _notify();
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> playTrack(Track t, {List<Track>? list, int? at}) async {
    if (list != null) {
      queue = List.from(list);
      final found = at ?? queue.indexWhere((x) => x.id == t.id);
      index = found >= 0 ? found : 0;
    }
    current = t;
    playbackError = null;
    if (_initialized) {
      final items = queue.map((track) => audioHandler.mediaItemFor(
        id: track.id,
        title: track.title,
        artist: track.artistName,
        duration: Duration(milliseconds: track.durationMs),
        artworkPath: track.artworkPath,
      )).toList(growable: false);
      final currentIndex = queue.isEmpty ? 0 : index.clamp(0, queue.length - 1);
      await audioHandler.publishTrack(
        audioHandler.mediaItemFor(
          id: t.id,
          title: t.title,
          artist: t.artistName,
          duration: Duration(milliseconds: t.durationMs),
          artworkPath: t.artworkPath,
        ),
        items.isEmpty ? [audioHandler.mediaItemFor(id: t.id, title: t.title, artist: t.artistName, duration: Duration(milliseconds: t.durationMs), artworkPath: t.artworkPath)] : items,
        currentIndex,
      );
    }
    _notify();
    try {
      if (t.isRemote) {
        await player.setUrl(t.remoteStreamUrl!);
      } else {
        await player.setFilePath(t.filePath);
      }
      await player.play();
      await onTrackStarted?.call(t);
    } catch (e) {
      playbackError = t.isRemote
          ? 'Could not stream this track. Check your connection or try again.'
          : 'This audio file could not be played.';
      debugPrint('Playback error: $e');
      _notify();
    }
  }

  Future<void> _playQueueIndex(int nextIndex) async {
    if (nextIndex < 0 || nextIndex >= queue.length) return;
    index = nextIndex;
    await playTrack(queue[index]);
  }

  Future<void> setAutoplayNext(bool enabled) async {
    autoplayNext = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('settings_autoplay_next', enabled);
    _notify();
  }

  Future<void> toggle() async {
    if (current == null) return;
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
    _notify();
  }

  Future<void> seek(Duration d) => player.seek(d);

  Future<void> next() async {
    if (queue.isEmpty) return;
    if (shuffleEnabled && queue.length > 1) {
      final choices = List<int>.generate(queue.length, (i) => i)..remove(index);
      choices.shuffle();
      index = choices.first;
      await playTrack(queue[index]);
      return;
    }
    if (index < queue.length - 1) {
      index++;
      await playTrack(queue[index]);
    } else if (repeatMode == 1) {
      index = 0;
      await playTrack(queue[index]);
    }
  }

  Future<void> toggleShuffle() async {
    shuffleEnabled = !shuffleEnabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('settings_shuffle', shuffleEnabled);
    _notify();
  }

  Future<void> cycleRepeatMode() async {
    repeatMode = (repeatMode + 1) % 3;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('settings_repeat_mode', repeatMode);
    _notify();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    final normalized = speed.clamp(0.5, 2.0).toDouble();
    playbackSpeed = normalized;
    await player.setSpeed(normalized);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble('settings_playback_speed', normalized);
    _notify();
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepTimerEndsAt = null;
    if (duration != null) {
      sleepTimerEndsAt = DateTime.now().add(duration);
      _sleepTimer = Timer(duration, () async {
        await player.pause();
        sleepTimerEndsAt = null;
        _notify();
      });
    }
    _notify();
  }

  String get sleepTimerLabel {
    if (sleepTimerEndsAt == null) return 'Sleep timer';
    return 'Sleep timer active';
  }

  Future<void> _publishQueue() async {
    if (!_initialized || current == null) return;
    final items = queue.map((track) => audioHandler.mediaItemFor(
      id: track.id,
      title: track.title,
      artist: track.artistName,
      duration: Duration(milliseconds: track.durationMs),
      artworkPath: track.artworkPath,
    )).toList(growable: false);
    final active = audioHandler.mediaItemFor(
      id: current!.id,
      title: current!.title,
      artist: current!.artistName,
      duration: Duration(milliseconds: current!.durationMs),
      artworkPath: current!.artworkPath,
    );
    await audioHandler.publishTrack(active, items.isEmpty ? [active] : items,
        queue.isEmpty ? 0 : index.clamp(0, queue.length - 1));
  }

  Future<void> moveQueueItem(int from, int to) async {
    if (from < 0 || from >= queue.length || to < 0 || to > queue.length) return;
    var target = to;
    if (target > from) target--;
    if (target < 0 || target >= queue.length || target == from) return;
    final activeId = current?.id;
    final moved = queue.removeAt(from);
    queue.insert(target, moved);
    if (activeId != null) {
      index = queue.indexWhere((track) => track.id == activeId);
    }
    await _publishQueue();
    _notify();
  }

  Future<void> removeQueueItem(int removeIndex) async {
    if (removeIndex < 0 || removeIndex >= queue.length) return;
    final removingCurrent = removeIndex == index;
    queue.removeAt(removeIndex);
    if (queue.isEmpty) {
      index = 0;
      await player.pause();
      current = null;
      playbackError = null;
      if (_initialized) await audioHandler.stop();
      _notify();
      return;
    }
    if (removingCurrent) {
      index = removeIndex.clamp(0, queue.length - 1);
      await playTrack(queue[index], list: queue, at: index);
      return;
    }
    if (removeIndex < index) index--;
    await _publishQueue();
    _notify();
  }

  Future<void> clearUpcoming() async {
    final active = current;
    queue = active == null ? <Track>[] : <Track>[active];
    index = 0;
    await _publishQueue();
    _notify();
  }

  Future<void> prev() async {
    if (queue.isEmpty) return;
    if (player.position.inSeconds > 3) {
      await player.seek(Duration.zero);
      return;
    }
    if (index > 0) {
      index--;
      await playTrack(queue[index]);
    }
  }

  Duration get position => player.position;
  Duration get duration => player.duration ?? Duration.zero;
  bool get playing => player.playing;

  @override
  void dispose() {
    _disposed = true;
    _sleepTimer?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    if (_initialized) unawaited(audioHandler.disposeHandler());
    unawaited(player.dispose());
    super.dispose();
  }
}
