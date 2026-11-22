import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../shared/models/track.dart';

/// UI state of the player (what the mini player / full player show).
class NowPlaying {
  const NowPlaying({
    this.queue = const [],
    this.index = 0,
    this.playing = false,
    this.loading = false,
    this.error,
  });

  final List<Track> queue;
  final int index;
  final bool playing;
  final bool loading;
  final String? error;

  Track? get current => (index >= 0 && index < queue.length) ? queue[index] : null;
  bool get hasTrack => current != null;
  bool get hasNext => index < queue.length - 1;
  bool get hasPrevious => index > 0;

  NowPlaying copyWith({
    List<Track>? queue,
    int? index,
    bool? playing,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      NowPlaying(
        queue: queue ?? this.queue,
        index: index ?? this.index,
        playing: playing ?? this.playing,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

/// One AudioPlayer for the whole app. `just_audio_background` (initialised in
/// main.dart) turns it into a foreground service with a media notification.
final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

class PlayerController extends Notifier<NowPlaying> {
  AudioPlayer get _player => ref.read(audioPlayerProvider);

  @override
  NowPlaying build() {
    final player = ref.read(audioPlayerProvider);
    final subs = <StreamSubscription<dynamic>>[
      // Auto-advance to the next track is done by just_audio; we only mirror the index.
      player.currentIndexStream.listen((i) {
        if (i != null) state = state.copyWith(index: i);
      }),
      player.playerStateStream.listen((s) {
        final busy = s.processingState == ProcessingState.loading ||
            s.processingState == ProcessingState.buffering;
        state = state.copyWith(playing: s.playing, loading: busy);
      }),
      player.playbackEventStream.listen(
        (_) {},
        onError: (Object e, StackTrace _) =>
            state = state.copyWith(error: 'پخش آهنگ با خطا مواجه شد.', loading: false),
      ),
    ];
    ref.onDispose(() {
      for (final s in subs) {
        s.cancel();
      }
    });
    return const NowPlaying();
  }

  /// Plays [tracks] starting at [startIndex]; Next/Previous walk this queue.
  Future<void> playQueue(List<Track> tracks, int startIndex) async {
    if (tracks.isEmpty) return;
    state = NowPlaying(queue: tracks, index: startIndex, loading: true);
    try {
      await _player.setAudioSources(
        [for (final t in tracks) _sourceFor(t)],
        initialIndex: startIndex,
      );
      unawaited(_player.play());
    } catch (_) {
      state = state.copyWith(loading: false, playing: false, error: 'اتصال به سرور پخش برقرار نشد.');
    }
  }

  AudioSource _sourceFor(Track t) => AudioSource.uri(
        Uri.parse(t.playUrl),
        // shown in the notification bar and on the lock screen
        tag: MediaItem(
          id: t.id,
          title: t.title,
          artist: t.artist,
          album: t.album,
          duration: t.duration == Duration.zero ? null : t.duration,
          artUri: t.coverUrl == null ? null : Uri.tryParse(t.coverUrl!),
        ),
      );

  Future<void> togglePlay() => state.playing ? _player.pause() : _player.play();
  Future<void> next() => _player.seekToNext();
  Future<void> previous() => _player.seekToPrevious();
  Future<void> seek(Duration position) => _player.seek(position);
}

final playerControllerProvider =
    NotifierProvider<PlayerController, NowPlaying>(PlayerController.new);

/// Live playback position / total duration for the seek bar.
final positionProvider =
    StreamProvider<Duration>((ref) => ref.watch(audioPlayerProvider).positionStream);

final durationProvider =
    StreamProvider<Duration?>((ref) => ref.watch(audioPlayerProvider).durationStream);
