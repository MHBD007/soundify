import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/json_utils.dart';
import '../../../shared/models/playlist.dart';

/// Playlist CRUD + add/remove track (all endpoints need a token).
class PlaylistRepository {
  PlaylistRepository(this._dio);

  final Dio _dio;

  Future<Paged<Playlist>> list({int page = 1, int pageSize = 50}) => guardApi(() async {
        final res = await _dio.get(ApiConstants.playlists,
            queryParameters: {'page': page, 'page_size': pageSize});
        return Paged.fromJson(res.data, Playlist.fromJson);
      });

  /// Detail includes the `tracks` list.
  Future<Playlist> detail(int id) => guardApi(() async {
        final res = await _dio.get(ApiConstants.playlist('$id'));
        return Playlist.fromJson(res.data as Map<String, dynamic>);
      });

  Future<Playlist> create({
    required String name,
    String? description,
    bool isPublic = false,
  }) =>
      guardApi(() async {
        final res = await _dio.post(ApiConstants.playlists, data: {
          'name': name,
          if (description != null && description.isNotEmpty) 'description': description,
          'is_public': isPublic,
        });
        return Playlist.fromJson(res.data as Map<String, dynamic>);
      });

  /// PATCH: send only the fields that changed.
  Future<Playlist> update(int id, {String? name, String? description, bool? isPublic}) =>
      guardApi(() async {
        final res = await _dio.patch(ApiConstants.playlist('$id'), data: {
          'name': ?name,
          'description': ?description,
          'is_public': ?isPublic,
        });
        return Playlist.fromJson(res.data as Map<String, dynamic>);
      });

  Future<void> delete(int id) => guardApi(() => _dio.delete(ApiConstants.playlist('$id')));

  Future<void> addTrack(int playlistId, String trackId) => guardApi(() => _dio.post(
        ApiConstants.playlistTracks('$playlistId'),
        data: {'track_id': trackId},
      ));

  Future<void> removeTrack(int playlistId, String trackId) =>
      guardApi(() => _dio.delete(ApiConstants.playlistTrack('$playlistId', trackId)));
}

final playlistRepositoryProvider =
    Provider<PlaylistRepository>((ref) => PlaylistRepository(ref.watch(dioProvider)));

final playlistsProvider = FutureProvider.autoDispose<Paged<Playlist>>(
  (ref) => ref.watch(playlistRepositoryProvider).list(),
);

final playlistDetailProvider = FutureProvider.autoDispose.family<Playlist, int>(
  (ref, id) => ref.watch(playlistRepositoryProvider).detail(id),
);
