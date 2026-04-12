import 'package:uuid/uuid.dart';

class FocusSessionModel {
  final String id;
  final int durationMinutes;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool completed;
  final DateTime createdAt;

  FocusSessionModel({
    String? id,
    required this.durationMinutes,
    required this.startedAt,
    this.endedAt,
    this.completed = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  FocusSessionModel copyWith({
    String? id,
    int? durationMinutes,
    DateTime? startedAt,
    DateTime? endedAt,
    bool? completed,
    DateTime? createdAt,
  }) {
    return FocusSessionModel(
      id: id ?? this.id,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'duration_minutes': durationMinutes,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'completed': completed,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FocusSessionModel.fromMap(Map<String, dynamic> map) {
    return FocusSessionModel(
      id: map['id'] as String,
      durationMinutes: map['duration_minutes'] as int,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: map['ended_at'] != null
          ? DateTime.parse(map['ended_at'] as String)
          : null,
      completed: map['completed'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  String toString() =>
      'FocusSessionModel(id: $id, duration: ${durationMinutes}m, completed: $completed)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FocusSessionModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
