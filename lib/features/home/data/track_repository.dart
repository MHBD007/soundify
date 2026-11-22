import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/track.dart';

/// Catalog endpoints: featured list, all tracks and live search (`?q=`).
class TrackRepository {
  TrackRepository(this._dio);

  final Dio _dio;

  Future<Paged<Track>> featured({int page = 1, int pageSize = ApiConstants.pageSize}) =>
      guardApi(() async {
        final res = await _dio.get(ApiConstants.featuredTracks,
            queryParameters: {'page': page, 'page_size': pageSize});
        return Paged.fromJson(res.data, Track.fromJson);
      });

  /// All tracks. With [query] the server searches title, artist and album.
  Future<Paged<Track>> tracks({
    String? query,
    int page = 1,
    int pageSize = ApiConstants.pageSize,
  }) =>
      guardApi(() async {
        final res = await _dio.get(ApiConstants.tracks, queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          'page': page,
          'page_size': pageSize,
        });
        return Paged.fromJson(res.data, Track.fromJson);
      });
}

final trackRepositoryProvider =
    Provider<TrackRepository>((ref) => TrackRepository(ref.watch(dioProvider)));

final featuredTracksProvider = FutureProvider.autoDispose<Paged<Track>>(
  (ref) => ref.watch(trackRepositoryProvider).featured(),
);

final allTracksProvider = FutureProvider.autoDispose<Paged<Track>>(
  (ref) => ref.watch(trackRepositoryProvider).tracks(),
);

/// Search results for one (already debounced) query string.
final searchResultsProvider = FutureProvider.autoDispose.family<Paged<Track>, String>(
  (ref, query) => ref.watch(trackRepositoryProvider).tracks(query: query),
);
