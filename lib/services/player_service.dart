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
  bool autoplayNext = true;
  String? playbackError;

  Future<void> init() async {
    if (_initialized) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    final preferences = await SharedPreferences.getInstance();
    autoplayNext = preferences.getBool('settings_autoplay_next') ?? true;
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
    player.playerStateStream.listen((_) => notifyListeners());
    player.positionStream.listen((_) => notifyListeners());
    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed && autoplayNext) {
        next();
      } else {
        notifyListeners();
      }
    });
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
      final currentIndex = queue.isEmpty ? 0 : queue.indexWhere((track) => track.id == t.id).clamp(0, queue.length - 1).toInt();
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
    notifyListeners();
    try {
      if (t.isRemote) {
        await player.setUrl(t.remoteStreamUrl!);
      } else {
        await player.setFilePath(t.filePath);
      }
      await player.play();
    } catch (e) {
      playbackError = t.isRemote
          ? 'Could not stream this track. Check your connection or try again.'
          : 'This audio file could not be played.';
      debugPrint('Playback error: $e');
      notifyListeners();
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
    notifyListeners();
  }

  Future<void> toggle() async {
    if (current == null) return;
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
    notifyListeners();
  }

  Future<void> seek(Duration d) => player.seek(d);

  Future<void> next() async {
    if (queue.isEmpty) return;
    if (index < queue.length - 1) {
      index++;
      await playTrack(queue[index]);
    }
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
    if (_initialized) unawaited(audioHandler.disposeHandler());
    player.dispose();
    super.dispose();
  }
}
