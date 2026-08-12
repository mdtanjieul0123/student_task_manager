import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'priority_chip.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;

  const TaskCard({
    Key? key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompleted = task.isCompleted;
    final isOverdue = task.isOverdue;

    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isCompleted
                ? (isDark ? Colors.grey.shade800 : Colors.grey.shade100)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: checkbox, title, and actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Checkbox
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: Checkbox(
                        value: isCompleted,
                        onChanged: (_) => onToggleComplete(),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        activeColor: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Title and details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: isCompleted
                                  ? theme.textTheme.bodyLarge?.color
                                      ?.withOpacity(0.6)
                                  : null,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.subject,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isCompleted
                                  ? theme.textTheme.bodyLarge?.color
                                      ?.withOpacity(0.6)
                                  : null,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Action buttons
                    Column(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: onEdit,
                          color: theme.colorScheme.primary,
                          tooltip: 'Edit Task',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 20,
                        ),
                        const SizedBox(height: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: onDelete,
                          color: theme.colorScheme.error,
                          tooltip: 'Delete Task',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 20,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Bottom row: due date, priority, status
                Row(
                  children: [
                    // Due date
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isOverdue && !isCompleted
                            ? Colors.red.withOpacity(0.15)
                            : isCompleted
                                ? theme.colorScheme.primary.withOpacity(0.1)
                                : theme.colorScheme.secondary.withOpacity(0.1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: isOverdue && !isCompleted
                                ? Colors.red
                                : isCompleted
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            task.formattedDueDate,
                            style: TextStyle(
                              fontSize: 12,
                              color: isOverdue && !isCompleted
                                  ? Colors.red
                                  : isCompleted
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.secondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Priority chip
                    PriorityChip(priority: task.priority),

                    const SizedBox(width: 8),

                    // Status chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isCompleted
                            ? theme.colorScheme.primary.withOpacity(0.15)
                            : Colors.orange.withOpacity(0.15),
                      ),
                      child: Text(
                        isCompleted ? 'Completed' : 'Pending',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isCompleted
                              ? theme.colorScheme.primary
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
