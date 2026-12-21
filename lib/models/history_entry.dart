/// One completed calculation kept in the history list.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.createdAt,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String? ?? '',
      expression: json['expression'] as String? ?? '',
      result: (json['result'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Unique id (microseconds since epoch at creation time).
  final String id;

  /// The expression exactly as the user typed it (display symbols).
  final String expression;

  /// The numeric result.
  final double result;

  /// When the calculation was completed.
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'expression': expression,
    'result': result,
    'createdAt': createdAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is HistoryEntry &&
      other.id == id &&
      other.expression == expression &&
      other.result == result &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, expression, result, createdAt);

  @override
  String toString() => 'HistoryEntry($expression = $result)';
}
