/// All API addresses in one place.
///
/// Verified against the server's OpenAPI schema (`docs/openapi.json`,
/// served at https://soundify.easyfound.ir/schema).
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://soundify.easyfound.ir/api/v1';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Server allows 1..50 items per page.
  static const int pageSize = 20;

  // ---- Auth (no token) ----
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String otpRequest = '/auth/otp/request';
  static const String otpVerify = '/auth/otp/verify';
  static const String resetRequest = '/auth/password/reset/request';
  static const String resetConfirm = '/auth/password/reset/confirm';
  static const String tokenRefresh = '/auth/token/refresh';

  // ---- Auth (token) ----
  static const String logout = '/auth/logout';

  // ---- User (token) ----
  static const String me = '/users/me';

  // ---- Tracks (token is optional: it only fills `is_favorite`) ----
  static const String tracks = '/tracks'; // ?q= &artist= &ordering= &page= &page_size=
  static const String featuredTracks = '/tracks/featured';

  /// Fallback only: every track also carries its own `stream_url`.
  static String trackStream(String id) => '$baseUrl/tracks/$id/stream';

  // ---- Playlists (token) ----
  static const String playlists = '/playlists';
  static String playlist(String id) => '/playlists/$id';
  static String playlistTracks(String id) => '/playlists/$id/tracks';
  static String playlistTrack(String id, String trackId) =>
      '/playlists/$id/tracks/$trackId';

  // ---- Favorites (token) ----
  static const String favorites = '/favorites';
  static String favorite(String trackId) => '/favorites/$trackId';
}
