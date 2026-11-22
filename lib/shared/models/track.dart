import '../../core/constants/api_constants.dart';

/// `Track` / `FavoriteTrack` / `PlaylistTrack` from the OpenAPI schema.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.coverUrl,
    this.duration = Duration.zero,
    this.streamUrl = '',
    this.isFavorite = false,
  });

  /// String id such as `T-GSYNW2VM3LVEQNIHGLU54T3Z5F6X7MHY`.
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? coverUrl;
  final Duration duration;

  /// Direct audio bytes (server supports HTTP 206 partial content).
  final String streamUrl;
  final bool isFavorite;

  /// The URL to hand to the audio player.
  String get playUrl => streamUrl.isNotEmpty ? streamUrl : ApiConstants.trackStream(id);

  Track copyWith({bool? isFavorite}) => Track(
        id: id,
        title: title,
        artist: artist,
        album: album,
        coverUrl: coverUrl,
        duration: duration,
        streamUrl: streamUrl,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  factory Track.fromJson(Map<String, dynamic> json) => Track(
        id: '${json['id']}',
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? 'نامشخص',
        album: json['album'] as String?,
        coverUrl: json['cover_url'] as String?,
        // OpenAPI: "Duration in seconds"
        duration: Duration(seconds: (json['duration'] as num?)?.round() ?? 0),
        streamUrl: json['stream_url'] as String? ?? '',
        isFavorite: json['is_favorite'] as bool? ?? false,
      );
}
