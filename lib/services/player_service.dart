import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class PlayerService extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();
  Track? current;
  List<Track> queue = [];
  int index = 0;
  bool _initialized = false;
  bool autoplayNext = true;
  String? playbackError;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    final preferences = await SharedPreferences.getInstance();
    autoplayNext = preferences.getBool('settings_autoplay_next') ?? true;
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
    player.dispose();
    super.dispose();
  }
}
