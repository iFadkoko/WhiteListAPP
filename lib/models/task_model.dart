import 'package:uuid/uuid.dart';

enum TaskPriority { low, medium, high }

class TaskModel {
  final String id;
  final String eventId; // FK to EventModel
  final String title;
  final String? description;
  final bool isCompleted;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    String? id,
    required this.eventId,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  TaskModel copyWith({
    String? id,
    String? eventId,
    String? title,
    String? description,
    bool? isCompleted,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_id': eventId,
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'priority': priority.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      eventId: map['event_id'] as String? ?? '',
      title: map['title'] as String,
      description: map['description'] as String?,
      isCompleted: map['is_completed'] as bool? ?? false,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == (map['priority'] as String? ?? 'medium'),
        orElse: () => TaskPriority.medium,
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  String toString() => 'TaskModel(id: $id, eventId: $eventId, title: $title)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TaskModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
