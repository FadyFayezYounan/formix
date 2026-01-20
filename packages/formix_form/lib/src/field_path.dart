/// Identifies a field location within a form model.
class FieldPath {
  /// Creates a field path from [segments].
  const FieldPath(this.segments);

  /// Parses a dotted path (e.g., "user.address.street").
  factory FieldPath.parse(String path) {
    if (path.trim().isEmpty) {
      return const FieldPath([]);
    }
    final parts = path.split('.');
    return FieldPath(parts);
  }

  /// Path segments.
  final List<String> segments;

  /// Returns a new path by appending [segment].
  FieldPath child(String segment) => FieldPath([...segments, segment]);

  @override
  String toString() => segments.join('.');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldPath && _listEquals(segments, other.segments);

  @override
  int get hashCode => Object.hashAll(segments);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
