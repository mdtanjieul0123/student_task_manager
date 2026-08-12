import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../models/task_model.dart';
import '../core/utils/error_handler.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<TaskModel> _tasks = [];
  List<TaskModel> _filteredTasks = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  TaskPriority? _priorityFilter;
  bool? _statusFilter;
  SortOption _sortOption = SortOption.createdDate;
  bool _sortAscending = false;

  // Getters
  List<TaskModel> get tasks => _filteredTasks;
  List<TaskModel> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  TaskPriority? get priorityFilter => _priorityFilter;
  bool? get statusFilter => _statusFilter;
  SortOption get sortOption => _sortOption;
  bool get sortAscending => _sortAscending;

  // Statistics
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => _tasks.where((t) => !t.isCompleted).length;
  int get overdueTasks => _tasks.where((t) => t.isOverdue).length;

  // Constructor - initializes with real-time listener
  TaskProvider() {
    _loadTasks();
  }

  // Load tasks with real-time stream
  void _loadTasks() {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _taskService.getTasksStream().listen(
        (tasks) {
          _tasks = tasks;
          _applyFiltersAndSearch();
          _isLoading = false;
          notifyListeners();
        },
        onError: (error) {
          _error = ErrorHandler.getErrorMessage(error);
          _isLoading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  // Apply all filters, search, and sorting
  void _applyFiltersAndSearch() {
    var filtered = List<TaskModel>.from(_tasks);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((task) =>
              task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              task.description
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              task.subject.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Apply priority filter
    if (_priorityFilter != null) {
      filtered =
          filtered.where((task) => task.priority == _priorityFilter).toList();
    }

    // Apply status filter
    if (_statusFilter != null) {
      filtered =
          filtered.where((task) => task.isCompleted == _statusFilter).toList();
    }

    // Apply sorting
    _applySorting(filtered);

    _filteredTasks = filtered;
    notifyListeners();
  }

  // Apply sorting to the filtered list
  void _applySorting(List<TaskModel> list) {
    switch (_sortOption) {
      case SortOption.dueDate:
        list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        break;
      case SortOption.priority:
        list.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
      case SortOption.title:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.createdDate:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }

    if (_sortAscending == false) {
      list = list.reversed.toList();
    }
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    _applyFiltersAndSearch();
  }

  // Set priority filter
  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    _applyFiltersAndSearch();
  }

  // Set status filter
  void setStatusFilter(bool? status) {
    _statusFilter = status;
    _applyFiltersAndSearch();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _priorityFilter = null;
    _statusFilter = null;
    _applyFiltersAndSearch();
  }

  // Set sort option
  void setSortOption(SortOption option, {bool ascending = false}) {
    _sortOption = option;
    _sortAscending = ascending;
    _applyFiltersAndSearch();
  }

  // Toggle sort direction
  void toggleSortDirection() {
    _sortAscending = !_sortAscending;
    _applyFiltersAndSearch();
  }

  // Add task
  Future<bool> addTask(TaskModel task) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _taskService.addTask(task);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update task
  Future<bool> updateTask(TaskModel task) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _taskService.updateTask(task);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete task
  Future<bool> deleteTask(String taskId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _taskService.deleteTask(taskId);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle task completion
  Future<bool> toggleTaskCompletion(String taskId) async {
    try {
      final task = _tasks.firstWhere((t) => t.id == taskId);
      final newStatus = !task.isCompleted;

      _isLoading = true;
      _error = null;
      notifyListeners();

      await _taskService.toggleTaskCompletion(taskId, newStatus);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get task by ID
  TaskModel? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh tasks (force reload)
  void refreshTasks() {
    _loadTasks();
  }

  // Get statistics as a map
  Map<String, int> getStatistics() {
    return {
      'total': totalTasks,
      'completed': completedTasks,
      'pending': pendingTasks,
      'overdue': overdueTasks,
    };
  }
}

// Enum for sorting options
enum SortOption {
  dueDate,
  priority,
  title,
  createdDate,
}

// Extension to get display name for sort options
extension SortOptionExtension on SortOption {
  String get displayName {
    switch (this) {
      case SortOption.dueDate:
        return 'Due Date';
      case SortOption.priority:
        return 'Priority';
      case SortOption.title:
        return 'Title';
      case SortOption.createdDate:
        return 'Created Date';
    }
  }
}
