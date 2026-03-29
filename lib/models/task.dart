import 'package:uuid/uuid.dart';

enum TaskStatus {
  todo('To-Do'),
  inProgress('In Progress'),
  done('Done');

  final String label;
  const TaskStatus(this.label);

  factory TaskStatus.fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.label == value,
      orElse: () => TaskStatus.todo,
    );
  }
}

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final String? blockedById;
  final String? recurrence; // e.g. 'daily', 'weekly'
  final int sortOrder;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedById,
    this.recurrence,
    this.sortOrder = 0,
  }) : id = id ?? const Uuid().v4();

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedById,
    bool clearBlockedBy = false,
    String? recurrence,
    bool clearRecurrence = false,
    int? sortOrder,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedBy ? null : (blockedById ?? this.blockedById),
      recurrence: clearRecurrence ? null : (recurrence ?? this.recurrence),
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedById': blockedById,
      'recurrence': recurrence,
      'sortOrder': sortOrder,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: TaskStatus.fromString(json['status'] as String),
      blockedById: json['blockedById'] as String?,
      recurrence: json['recurrence'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }
}
