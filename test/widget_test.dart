import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/utils/helpers.dart';
import 'package:soundify/core/utils/validators.dart';
import 'package:soundify/shared/models/json_utils.dart';
import 'package:soundify/shared/models/track.dart';

void main() {
  test('formatDuration prints m:ss', () {
    expect(formatDuration(const Duration(minutes: 3, seconds: 5)), '3:05');
    expect(formatDuration(Duration.zero), '0:00');
  });

  test('email validator', () {
    expect(Validators.email('user@example.com'), isNull);
    expect(Validators.email('not-an-email'), isNotNull);
    expect(Validators.email(''), isNotNull);
  });

  test('password needs at least 8 characters', () {
    expect(Validators.password('12345678'), isNull);
    expect(Validators.password('1234567'), isNotNull);
  });

  test('Track.fromJson reads server fields', () {
    final t = Track.fromJson({
      'id': 'T-1',
      'title': 'Song',
      'artist': 'Artist',
      'duration': 185,
      'cover_url': 'https://x/c.jpg',
      'stream_url': 'https://x/s',
    });
    expect(t.id, 'T-1');
    expect(t.duration, const Duration(seconds: 185));
    expect(t.coverUrl, 'https://x/c.jpg');
  });

  test('Paged.fromJson reads results and next', () {
    final p = Paged<Track>.fromJson({
      'count': 2,
      'next': 'https://x/next',
      'results': [
        {'id': 'a', 'title': 'A', 'artist': 'X'},
        {'id': 'b', 'title': 'B', 'artist': 'Y'},
      ],
    }, Track.fromJson);
    expect(p.count, 2);
    expect(p.hasNext, isTrue);
    expect(p.results.length, 2);
  });
}
