import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/track_tile.dart';
import '../data/favorites_repository.dart';
import '../data/playlist_repository.dart';
import 'playlist_dialog.dart';

/// Library: tab 1 = the user's playlists (CRUD), tab 2 = favorites.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('کتابخانه'),
          bottom: const TabBar(tabs: [Tab(text: 'پلی‌لیست‌ها'), Tab(text: 'علاقه‌مندی‌ها')]),
        ),
        body: const TabBarView(children: [_PlaylistsTab(), _FavoritesTab()]),
      ),
    );
  }
}

class _PlaylistsTab extends ConsumerWidget {
  const _PlaylistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPlaylistFormDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('پلی‌لیست جدید'),
      ),
      body: AsyncValueView<Paged<Playlist>>(
        value: ref.watch(playlistsProvider),
        onRetry: () => ref.invalidate(playlistsProvider),
        isEmpty: (p) => p.results.isEmpty,
        emptyMessage: 'هنوز پلی‌لیستی نساخته‌اید',
        data: (p) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(playlistsProvider);
            await ref.read(playlistsProvider.future);
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: p.results.length,
            itemBuilder: (_, i) {
              final pl = p.results[i];
              return ListTile(
                leading: const Icon(Icons.queue_music_rounded, size: 32),
                title: Text(pl.name),
                subtitle: Text(
                  (pl.description != null && pl.description!.isNotEmpty)
                      ? '${pl.trackCount} آهنگ • ${pl.description}'
                      : '${pl.trackCount} آهنگ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') showPlaylistFormDialog(context, playlist: pl);
                    if (v == 'delete') confirmDeletePlaylist(context, pl);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                    PopupMenuItem(value: 'delete', child: Text('حذف')),
                  ],
                ),
                onTap: () => context.push('/library/playlist/${pl.id}'),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<Paged<Track>>(
      value: ref.watch(favoritesProvider),
      onRetry: () => ref.invalidate(favoritesProvider),
      isEmpty: (p) => p.results.isEmpty,
      emptyMessage: 'هنوز آهنگی را لایک نکرده‌اید',
      data: (p) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(favoritesProvider);
          await ref.read(favoritesProvider.future);
        },
        child: ListView.builder(
          itemCount: p.results.length,
          itemBuilder: (_, i) => TrackTile(track: p.results[i], queue: p.results, index: i),
        ),
      ),
    );
  }
}
