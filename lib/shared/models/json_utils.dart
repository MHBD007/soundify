/// Server list envelope (OpenAPI `Paginated*`):
/// `{"count": 42, "next": "<url>|null", "previous": "<url>|null", "results": [...]}`
class Paged<T> {
  const Paged({
    required this.count,
    required this.results,
    this.hasNext = false,
  });

  final int count;
  final List<T> results;
  final bool hasNext;

  static const empty = Paged<Never>(count: 0, results: []);

  factory Paged.fromJson(dynamic json, T Function(Map<String, dynamic>) fromItem) {
    final map = json as Map<String, dynamic>;
    final raw = (map['results'] as List?) ?? const [];
    return Paged<T>(
      count: (map['count'] as num?)?.toInt() ?? raw.length,
      hasNext: map['next'] != null,
      results: raw.whereType<Map<String, dynamic>>().map(fromItem).toList(),
    );
  }
}
