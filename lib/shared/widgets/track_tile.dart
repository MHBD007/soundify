import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/loading_button.dart';
import '../../features/library/data/favorites_repository.dart';
import '../../features/player/data/player_controller.dart';
import '../models/track.dart';
import 'add_to_playlist_sheet.dart';
import 'cover_image.dart';

/// One row of a track list: cover, title, artist/album, duration, heart and a
/// menu. Tapping it plays [queue] starting at [index].
class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.queue,
    required this.index,
    this.onRemove,
  });

  final Track track;
  final List<Track> queue;
  final int index;

  /// When set, the menu gets a "remove from playlist" item.
  final VoidCallback? onRemove;

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(favoriteIdsProvider.notifier).toggle(track);
    } catch (e) {
      if (context.mounted) {
        showSnack(context, e is ApiException ? e.message : 'ذخیره علاقه‌مندی انجام نشد.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoriteIdsProvider).value?.contains(track.id) ?? track.isFavorite;
    final isCurrent = ref.watch(playerControllerProvider.select((s) => s.current?.id)) == track.id;
    final primary = Theme.of(context).colorScheme.primary;
    final album = track.album;
    return ListTile(
      leading: CoverImage(url: track.coverUrl),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: isCurrent ? TextStyle(color: primary, fontWeight: FontWeight.bold) : null,
      ),
      subtitle: Text(
        (album != null && album.isNotEmpty) ? '${track.artist} • $album' : track.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatDuration(track.duration), style: Theme.of(context).textTheme.bodySmall),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: isFav ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.redAccent : null),
            onPressed: () => _toggleFavorite(context, ref),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'add') showAddToPlaylistSheet(context, track);
              if (v == 'remove') onRemove?.call();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'add', child: Text('افزودن به پلی‌لیست')),
              if (onRemove != null)
                const PopupMenuItem(value: 'remove', child: Text('حذف از این پلی‌لیست')),
            ],
          ),
        ],
      ),
      onTap: () => ref.read(playerControllerProvider.notifier).playQueue(queue, index),
    );
  }
}
