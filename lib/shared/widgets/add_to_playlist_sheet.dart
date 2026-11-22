import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/loading_button.dart';
import '../../features/library/data/playlist_repository.dart';
import '../models/json_utils.dart';
import '../models/playlist.dart';
import '../models/track.dart';

/// Bottom sheet: pick one of the user's playlists and add [track] to it.
Future<void> showAddToPlaylistSheet(BuildContext context, Track track) {
  final container = ProviderScope.containerOf(context);
  final messenger = context;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => Consumer(
      builder: (_, ref, _) {
        final value = ref.watch(playlistsProvider);
        return SafeArea(
          child: SizedBox(
            height: 360,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('افزودن به پلی‌لیست',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Expanded(
                  child: AsyncValueView<Paged<Playlist>>(
                    value: value,
                    onRetry: () => ref.invalidate(playlistsProvider),
                    isEmpty: (p) => p.results.isEmpty,
                    emptyMessage: 'هنوز پلی‌لیستی نساخته‌اید.\nاز تب کتابخانه یکی بسازید.',
                    data: (p) => ListView(
                      children: [
                        for (final pl in p.results)
                          ListTile(
                            leading: const Icon(Icons.queue_music_rounded),
                            title: Text(pl.name),
                            subtitle: Text('${pl.trackCount} آهنگ'),
                            onTap: () async {
                              Navigator.pop(sheetContext);
                              String msg;
                              try {
                                await container
                                    .read(playlistRepositoryProvider)
                                    .addTrack(pl.id, track.id);
                                container.invalidate(playlistsProvider);
                                container.invalidate(playlistDetailProvider(pl.id));
                                msg = 'به «${pl.name}» اضافه شد.';
                              } on ApiException catch (e) {
                                msg = e.message;
                              } catch (_) {
                                msg = 'افزودن انجام نشد.';
                              }
                              if (messenger.mounted) showSnack(messenger, msg);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
