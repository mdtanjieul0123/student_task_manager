import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';
import '../../widgets/task_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../tasks/add_task_screen.dart';
import '../tasks/edit_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  TaskPriority? _selectedPriority;
  bool? _selectedStatus;
  SortOption _selectedSort = SortOption.createdDate;
  bool _sortAscending = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taskProvider = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Filters'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 2,
        actions: [
          // Clear all filters
          if (_selectedPriority != null ||
              _selectedStatus != null ||
              _selectedSort != SortOption.createdDate ||
              _sortAscending != false)
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedPriority = null;
                  _selectedStatus = null;
                  _selectedSort = SortOption.createdDate;
                  _sortAscending = false;
                });
                taskProvider.clearFilters();
                taskProvider.setSortOption(SortOption.createdDate);
              },
              child: const Text(
                'Clear All',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Column(
              children: [
                // Priority filter
                Row(
                  children: [
                    Text(
                      'Priority:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: 'All',
                              selected: _selectedPriority == null,
                              onSelected: () {
                                setState(() {
                                  _selectedPriority = null;
                                });
                                taskProvider.setPriorityFilter(null);
                              },
                            ),
                            const SizedBox(width: 4),
                            _buildFilterChip(
                              label: 'Low',
                              selected: _selectedPriority == TaskPriority.low,
                              onSelected: () {
                                setState(() {
                                  _selectedPriority = TaskPriority.low;
                                });
                                taskProvider
                                    .setPriorityFilter(TaskPriority.low);
                              },
                              color: Colors.green,
                            ),
                            const SizedBox(width: 4),
                            _buildFilterChip(
                              label: 'Medium',
                              selected:
                                  _selectedPriority == TaskPriority.medium,
                              onSelected: () {
                                setState(() {
                                  _selectedPriority = TaskPriority.medium;
                                });
                                taskProvider
                                    .setPriorityFilter(TaskPriority.medium);
                              },
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            _buildFilterChip(
                              label: 'High',
                              selected: _selectedPriority == TaskPriority.high,
                              onSelected: () {
                                setState(() {
                                  _selectedPriority = TaskPriority.high;
                                });
                                taskProvider
                                    .setPriorityFilter(TaskPriority.high);
                              },
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Status filter
                Row(
                  children: [
                    Text(
                      'Status:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: 'All',
                              selected: _selectedStatus == null,
                              onSelected: () {
                                setState(() {
                                  _selectedStatus = null;
                                });
                                taskProvider.setStatusFilter(null);
                              },
                            ),
                            const SizedBox(width: 4),
                            _buildFilterChip(
                              label: 'Pending',
                              selected: _selectedStatus == false,
                              onSelected: () {
                                setState(() {
                                  _selectedStatus = false;
                                });
                                taskProvider.setStatusFilter(false);
                              },
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            _buildFilterChip(
                              label: 'Completed',
                              selected: _selectedStatus == true,
                              onSelected: () {
                                setState(() {
                                  _selectedStatus = true;
                                });
                                taskProvider.setStatusFilter(true);
                              },
                              color: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Sort options
                Row(
                  children: [
                    Text(
                      'Sort by:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: SortOption.values.map((sortOption) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: _buildFilterChip(
                                label: sortOption.displayName,
                                selected: _selectedSort == sortOption,
                                onSelected: () {
                                  setState(() {
                                    if (_selectedSort == sortOption) {
                                      _sortAscending = !_sortAscending;
                                    } else {
                                      _selectedSort = sortOption;
                                      _sortAscending = false;
                                    }
                                  });
                                  taskProvider.setSortOption(
                                    _selectedSort,
                                    ascending: _sortAscending,
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    // Sort direction indicator
                    if (_selectedSort != SortOption.createdDate ||
                        _sortAscending != false)
                      IconButton(
                        icon: Icon(
                          _sortAscending
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _sortAscending = !_sortAscending;
                          });
                          taskProvider.toggleSortDirection();
                        },
                        tooltip: _sortAscending ? 'Ascending' : 'Descending',
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Task count
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${taskProvider.tasks.length} tasks',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                if (taskProvider.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),

          // Task list
          Expanded(
            child: taskProvider.isLoading && taskProvider.tasks.isEmpty
                ? const LoadingWidget()
                : taskProvider.tasks.isEmpty
                    ? EmptyStateWidget(
                        title: 'No tasks found',
                        subtitle:
                            'Try adjusting your filters or add a new task',
                        icon: Icons.filter_alt_off,
                        actionText: 'Add Task',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddTaskScreen(),
                            ),
                          );
                        },
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          taskProvider.refreshTasks();
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: taskProvider.tasks.length,
                          itemBuilder: (context, index) {
                            final task = taskProvider.tasks[index];
                            return TaskCard(
                              task: task,
                              onEdit: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditTaskScreen(task: task),
                                  ),
                                );
                              },
                              onDelete: () {
                                _confirmDelete(task);
                              },
                              onToggleComplete: () {
                                taskProvider.toggleTaskCompletion(task.id);
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
      selectedColor:
          color?.withOpacity(0.2) ?? theme.colorScheme.primary.withOpacity(0.2),
      labelStyle: TextStyle(
        color: selected
            ? (color ?? theme.colorScheme.primary)
            : theme.textTheme.bodyMedium?.color,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      side: BorderSide(
        color: selected
            ? (color ?? theme.colorScheme.primary)
            : Colors.transparent,
        width: 1.5,
      ),
    );
  }

  Future<void> _confirmDelete(TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.deleteTask(task.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
