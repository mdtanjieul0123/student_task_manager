import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum TaskPriority {
  low,
  medium,
  high,
}

extension TaskPriorityExtension on TaskPriority {
  String get displayName {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Private constructor used internally
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  // Named constructor for creating a new task (without id, createdAt, updatedAt)
  factory TaskModel.newTask({
    required String title,
    required String description,
    required String subject,
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
    bool isCompleted = false,
  }) {
    final now = DateTime.now();
    return TaskModel(
      id: '', // Will be set by Firestore
      title: title,
      description: description,
      subject: subject,
      dueDate: dueDate,
      priority: priority,
      isCompleted: isCompleted,
      createdAt: now,
      updatedAt: now,
    );
  }

  // fromMap: Creates a TaskModel from Firestore data
  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    return TaskModel(
      id: id,
      title: map['title'] as String,
      description: map['description'] as String,
      subject: map['subject'] as String,
      dueDate: (map['dueDate'] as Timestamp).toDate(),
      priority: _priorityFromString(map['priority'] as String),
      isCompleted: map['isCompleted'] as bool,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // toMap: Converts TaskModel to Firestore data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'subject': subject,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priorityToString(priority),
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // copyWith: Creates a copy of the task with optional new values
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Helper method to toggle completion status
  TaskModel toggleCompletion() {
    return copyWith(
      isCompleted: !isCompleted,
      updatedAt: DateTime.now(),
    );
  }

  // Static helper to convert priority to string for Firestore
  static String priorityToString(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'low';
      case TaskPriority.medium:
        return 'medium';
      case TaskPriority.high:
        return 'high';
    }
  }

  // Static helper to convert string from Firestore to TaskPriority enum
  static TaskPriority _priorityFromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return TaskPriority.low;
      case 'high':
        return TaskPriority.high;
      case 'medium':
      default:
        return TaskPriority.medium;
    }
  }

  // Getters for UI display
  String get priorityDisplay {
    switch (priority) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  String get formattedDueDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (dueDateOnly == today) {
      return 'Today';
    } else if (dueDateOnly == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (dueDateOnly == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else if (dueDateOnly.isBefore(today)) {
      return 'Overdue';
    } else {
      // Use intl package for formatting
      return _formatDate(dueDate);
    }
  }

  // Helper to format date using intl
  String _formatDate(DateTime date) {
    // Simple fallback if intl is not used
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Check if task is overdue
  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDateOnly.isBefore(today) && !isCompleted;
  }

  // Encapsulation: private fields with public getters
  // (Already using final fields, so they are immutable - good for value objects)
}
