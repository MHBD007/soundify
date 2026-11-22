import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../player/data/player_controller.dart';
import '../data/playlist_repository.dart';
import 'playlist_dialog.dart';

/// Tracks of one playlist: play all, rename/delete the playlist, remove tracks.
class PlaylistDetailPage extends ConsumerWidget {
  const PlaylistDetailPage({super.key, required this.id});

  final int id;

  Future<void> _removeTrack(BuildContext context, WidgetRef ref, String trackId) async {
    try {
      await ref.read(playlistRepositoryProvider).removeTrack(id, trackId);
      ref.invalidate(playlistDetailProvider(id));
      ref.invalidate(playlistsProvider);
    } catch (e) {
      if (context.mounted) {
        showSnack(context, e is ApiException ? e.message : 'حذف آهنگ انجام نشد.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(playlistDetailProvider(id));
    final pl = value.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(pl?.name ?? 'پلی‌لیست'),
        actions: [
          if (pl != null) ...[
            if (pl.tracks.isNotEmpty)
              IconButton(
                tooltip: 'پخش همه',
                icon: const Icon(Icons.play_circle_fill_rounded),
                onPressed: () =>
                    ref.read(playerControllerProvider.notifier).playQueue(pl.tracks, 0),
              ),
            IconButton(
              tooltip: 'ویرایش',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showPlaylistFormDialog(context, playlist: pl),
            ),
            IconButton(
              tooltip: 'حذف پلی‌لیست',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final deleted = await confirmDeletePlaylist(context, pl);
                if (deleted && context.mounted) context.pop();
              },
            ),
          ],
        ],
      ),
      body: AsyncValueView<Playlist>(
        value: value,
        onRetry: () => ref.invalidate(playlistDetailProvider(id)),
        isEmpty: (p) => p.tracks.isEmpty,
        emptyMessage: 'این پلی‌لیست خالی است.\nاز منوی هر آهنگ آن را اضافه کنید.',
        data: (p) => ListView.builder(
          itemCount: p.tracks.length,
          itemBuilder: (_, i) => TrackTile(
            track: p.tracks[i],
            queue: p.tracks,
            index: i,
            onRemove: () => _removeTrack(context, ref, p.tracks[i].id),
          ),
        ),
      ),
    );
  }
}
