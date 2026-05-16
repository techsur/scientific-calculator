import '../../calculator/domain/angle_mode.dart';

class HistoryItem {
  const HistoryItem({
    required this.id,
    required this.expression,
    required this.result,
    required this.timestamp,
    required this.angleMode,
  });

  final String id;
  final String expression;
  final String result;
  final DateTime timestamp;
  final AngleMode angleMode;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'angleMode': angleMode.name,
    };
  }

  factory HistoryItem.fromMap(Map<dynamic, dynamic> map) {
    return HistoryItem(
      id: map['id'] as String,
      expression: map['expression'] as String,
      result: map['result'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      angleMode: AngleMode.values.byName(map['angleMode'] as String),
    );
  }
}
