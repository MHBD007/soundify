import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/loading_button.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/equalizer_bars.dart';
import '../../library/data/favorites_repository.dart';
import '../data/player_controller.dart';

/// Full-screen player: big cover, equalizer, seek bar, transport controls.
class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({super.key});

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  double? _dragMs; // while the user drags the slider

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(playerControllerProvider);
    final track = s.current;
    final controller = ref.read(playerControllerProvider.notifier);

    if (track == null) {
      return Scaffold(
        appBar: AppBar(leading: const CloseButton()),
        body: const Center(child: Text('پخشی در جریان نیست')),
      );
    }

    final position = ref.watch(positionProvider).value ?? Duration.zero;
    var total = ref.watch(durationProvider).value ?? track.duration;
    if (total == Duration.zero) total = track.duration;
    final maxMs = math.max(total.inMilliseconds, 1).toDouble();
    final posMs = (_dragMs ?? position.inMilliseconds.toDouble()).clamp(0.0, maxMs);
    final isFav = ref.watch(favoriteIdsProvider).value?.contains(track.id) ?? track.isFavorite;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => context.pop(),
        ),
        title: const Text('در حال پخش'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              CoverImage(url: track.coverUrl, size: math.min(width - 48, 320), radius: 20),
              const SizedBox(height: 24),
              EqualizerBars(active: s.playing),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.redAccent : null),
                    onPressed: () async {
                      try {
                        await ref.read(favoriteIdsProvider.notifier).toggle(track);
                      } catch (e) {
                        if (context.mounted) {
                          showSnack(context,
                              e is ApiException ? e.message : 'ذخیره علاقه‌مندی انجام نشد.');
                        }
                      }
                    },
                  ),
                ],
              ),
              Slider(
                value: posMs,
                max: maxMs,
                onChanged: (v) => setState(() => _dragMs = v),
                onChangeEnd: (v) async {
                  await controller.seek(Duration(milliseconds: v.round()));
                  if (mounted) setState(() => _dragMs = null);
                },
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatDuration(Duration(milliseconds: posMs.round()))),
                      Text(formatDuration(total)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Transport buttons keep the usual left-to-right media order.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 44,
                      icon: const Icon(Icons.skip_previous_rounded),
                      onPressed: controller.previous,
                    ),
                    const SizedBox(width: 12),
                    s.loading
                        ? const SizedBox(
                            width: 72,
                            height: 72,
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : IconButton.filled(
                            iconSize: 48,
                            icon: Icon(s.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            onPressed: controller.togglePlay,
                          ),
                    const SizedBox(width: 12),
                    IconButton(
                      iconSize: 44,
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: s.hasNext ? controller.next : null,
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
