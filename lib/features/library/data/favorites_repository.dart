import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/track.dart';

/// Favorites endpoints (all need a token).
class FavoritesRepository {
  FavoritesRepository(this._dio);

  final Dio _dio;

  Future<Paged<Track>> list({int page = 1, int pageSize = 50}) => guardApi(() async {
        final res = await _dio.get(ApiConstants.favorites,
            queryParameters: {'page': page, 'page_size': pageSize});
        return Paged.fromJson(res.data, Track.fromJson);
      });

  Future<void> add(String trackId) =>
      guardApi(() => _dio.post(ApiConstants.favorites, data: {'track_id': trackId}));

  Future<void> remove(String trackId) =>
      guardApi(() => _dio.delete(ApiConstants.favorite(trackId)));
}

final favoritesRepositoryProvider =
    Provider<FavoritesRepository>((ref) => FavoritesRepository(ref.watch(dioProvider)));

/// The favorites tab list (every item is a favorite by definition).
final favoritesProvider = FutureProvider.autoDispose<Paged<Track>>(
  (ref) => ref.watch(favoritesRepositoryProvider).list(),
);

/// Set of favorite track ids = single source of truth for every heart icon.
/// [toggle] updates the UI at once and rolls back if the server refuses.
class FavoriteIdsController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final repo = ref.read(favoritesRepositoryProvider);
    final ids = <String>{};
    var page = 1;
    while (true) {
      final res = await repo.list(page: page, pageSize: 50);
      ids.addAll(res.results.map((t) => t.id));
      if (!res.hasNext || page >= 20) break;
      page++;
    }
    return ids;
  }

  bool isFavorite(String id) => state.value?.contains(id) ?? false;

  Future<void> toggle(Track track) async {
    final before = {...?state.value};
    final wasFav = before.contains(track.id);
    final after = {...before};
    wasFav ? after.remove(track.id) : after.add(track.id);
    state = AsyncData(after); // instant UI
    try {
      final repo = ref.read(favoritesRepositoryProvider);
      wasFav ? await repo.remove(track.id) : await repo.add(track.id);
      ref.invalidate(favoritesProvider); // refresh the Library tab
    } catch (_) {
      state = AsyncData(before); // roll back
      rethrow;
    }
  }
}

final favoriteIdsProvider =
    AsyncNotifierProvider<FavoriteIdsController, Set<String>>(FavoriteIdsController.new);
