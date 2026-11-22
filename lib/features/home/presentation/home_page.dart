import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../player/data/player_controller.dart';
import '../data/track_repository.dart';

/// Home: horizontal "featured" shelf + the full catalog list.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allTracksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Soundify')),
      body: AsyncValueView<Paged<Track>>(
        value: all,
        onRetry: () {
          ref.invalidate(allTracksProvider);
          ref.invalidate(featuredTracksProvider);
        },
        isEmpty: (p) => p.results.isEmpty,
        emptyMessage: 'هنوز آهنگی در کاتالوگ نیست',
        data: (p) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(featuredTracksProvider);
            ref.invalidate(allTracksProvider);
            await ref.read(allTracksProvider.future);
          },
          child: ListView(
            children: [
              const _SectionTitle('منتخب‌ها'),
              const _FeaturedShelf(),
              const _SectionTitle('همه آهنگ‌ها'),
              for (var i = 0; i < p.results.length; i++)
                TrackTile(track: p.results[i], queue: p.results, index: i),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );
}

class _FeaturedShelf extends ConsumerWidget {
  const _FeaturedShelf();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 210,
      child: AsyncValueView<Paged<Track>>(
        value: ref.watch(featuredTracksProvider),
        onRetry: () => ref.invalidate(featuredTracksProvider),
        isEmpty: (p) => p.results.isEmpty,
        emptyMessage: 'آهنگ منتخبی وجود ندارد',
        data: (p) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: p.results.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final t = p.results[i];
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ref.read(playerControllerProvider.notifier).playQueue(p.results, i),
              child: SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CoverImage(url: t.coverUrl, size: 140, radius: 14),
                    const SizedBox(height: 8),
                    Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(t.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
