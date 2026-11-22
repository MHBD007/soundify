import 'track.dart';

/// `Playlist` (list item) and `PlaylistDetail` (has `tracks`).
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.isPublic = false,
    this.trackCount = 0,
    this.tracks = const [],
  });

  /// Playlists use integer ids (tracks use string ids).
  final int id;
  final String name;
  final String? description;
  final bool isPublic;
  final int trackCount;

  /// Filled only by `GET /playlists/{id}`.
  final List<Track> tracks;

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final raw = json['tracks'];
    final tracks = raw is List
        ? raw.whereType<Map<String, dynamic>>().map(Track.fromJson).toList()
        : <Track>[];
    return Playlist(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      isPublic: json['is_public'] as bool? ?? false,
      trackCount: (json['track_count'] as num?)?.toInt() ?? tracks.length,
      tracks: tracks,
    );
  }
}
