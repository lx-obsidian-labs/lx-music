import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Bridges just_audio to Android's media session and notification controls.
class LxAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer player;
  final Future<void> Function(int index) onSkipToQueueItem;
  StreamSubscription<PlaybackEvent>? _eventSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;

  LxAudioHandler(this.player, {required this.onSkipToQueueItem}) {
    _eventSubscription = player.playbackEventStream.listen(_broadcastState);
    _stateSubscription = player.playerStateStream.listen((_) => _broadcastState());
  }

  MediaItem mediaItemFor({
    required String id,
    required String title,
    required String artist,
    required Duration duration,
    String? artworkPath,
  }) {
    Uri? artUri;
    if (artworkPath != null && artworkPath.isNotEmpty) {
      final uri = Uri.tryParse(artworkPath);
      if (uri != null && (uri.hasScheme || artworkPath.startsWith('/'))) {
        artUri = uri.hasScheme ? uri : Uri.file(artworkPath);
      }
    }
    return MediaItem(
      id: id,
      title: title,
      artist: artist,
      duration: duration > Duration.zero ? duration : null,
      artUri: artUri,
      album: 'LX Music',
    );
  }

  Future<void> publishTrack(MediaItem item, List<MediaItem> items, int index) async {
    mediaItem.add(item);
    queue.add(items);
    playbackState.add(playbackState.value.copyWith(
      queueIndex: index,
      controls: const [
        MediaControl.skipToPrevious,
        MediaControl.pause,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {MediaAction.seek},
    ));
  }

  void _broadcastState([PlaybackEvent? event]) {
    final playing = player.playing;
    final controls = <MediaControl>[
      MediaControl.skipToPrevious,
      if (playing) MediaControl.pause else MediaControl.play,
      MediaControl.skipToNext,
      MediaControl.stop,
    ];
    playbackState.add(playbackState.value.copyWith(
      controls: controls,
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: switch (player.processingState) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      },
      playing: playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: event?.currentIndex ?? playbackState.value.queueIndex,
    ));
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    final i = playbackState.value.queueIndex ?? 0;
    if (i + 1 < queue.value.length) {
      await skipToQueueItem(i + 1);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    final i = playbackState.value.queueIndex ?? 0;
    if (i > 0) {
      await skipToQueueItem(i - 1);
    } else {
      await player.seek(Duration.zero);
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    final item = queue.value[index];
    mediaItem.add(item);
    playbackState.add(playbackState.value.copyWith(queueIndex: index));
    await onSkipToQueueItem(index);
  }

  @override
  // Keep the media service alive if Android removes the app task from recents.
  @override
  Future<void> onTaskRemoved() async {}

  Future<void> disposeHandler() async {
    await _eventSubscription?.cancel();
    await _stateSubscription?.cancel();
  }
}
