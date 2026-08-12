import 'package:flutter/material.dart';
import '../models/task_model.dart';

class PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const PriorityChip({
    Key? key,
    required this.priority,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    Color textColor;

    switch (priority) {
      case TaskPriority.high:
        chipColor = Colors.red.withOpacity(0.15);
        textColor = Colors.red;
        break;
      case TaskPriority.medium:
        chipColor = Colors.orange.withOpacity(0.15);
        textColor = Colors.orange;
        break;
      case TaskPriority.low:
        chipColor = Colors.green.withOpacity(0.15);
        textColor = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: chipColor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getPriorityIcon(priority),
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            priority.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.arrow_upward;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.low:
        return Icons.arrow_downward;
    }
  }
}
