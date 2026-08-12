import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/error_handler.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get reference to user's tasks subcollection
  CollectionReference<Map<String, dynamic>> _getTasksCollection() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw Exception('User not authenticated');
    }
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.tasksSubcollection);
  }

  // Add a new task
  Future<String> addTask(TaskModel task) async {
    try {
      final docRef = _getTasksCollection().doc();
      final newTask = task.copyWith(id: docRef.id);
      await docRef.set(newTask.toMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get all tasks (real-time stream)
  Stream<List<TaskModel>> getTasksStream() {
    try {
      return _getTasksCollection()
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return TaskModel.fromMap(doc.id, doc.data());
        }).toList();
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get tasks once (for initial load or non-streaming)
  Future<List<TaskModel>> getTasksOnce() async {
    try {
      final snapshot = await _getTasksCollection()
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.id, doc.data());
      }).toList();
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Update a task
  Future<void> updateTask(TaskModel task) async {
    try {
      await _getTasksCollection().doc(task.id).update(task.toMap());
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    try {
      await _getTasksCollection().doc(taskId).delete();
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Toggle task completion status
  Future<void> toggleTaskCompletion(String taskId, bool isCompleted) async {
    try {
      await _getTasksCollection().doc(taskId).update({
        'isCompleted': isCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get a single task by ID
  Future<TaskModel?> getTaskById(String taskId) async {
    try {
      final doc = await _getTasksCollection().doc(taskId).get();
      if (doc.exists) {
        return TaskModel.fromMap(doc.id, doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Search tasks by title (case-insensitive)
  // Note: Firestore doesn't support native case-insensitive search,
  // so we use a combination of query and client-side filtering
  Stream<List<TaskModel>> searchTasks(String query) {
    try {
      // Get all tasks and filter client-side
      // For better performance with large datasets, consider using Firebase Extensions
      return _getTasksCollection().orderBy('title').snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
            .where((task) =>
                task.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get tasks with filters (priority and status)
  Stream<List<TaskModel>> getFilteredTasks({
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    try {
      var query = _getTasksCollection() as Query<Map<String, dynamic>>;

      if (priority != null) {
        query = query.where(
          'priority',
          isEqualTo: TaskModel.priorityToString(priority),
        );
      }

      if (isCompleted != null) {
        query = query.where('isCompleted', isEqualTo: isCompleted);
      }

      // Always order by createdAt descending
      query = query.orderBy('createdAt', descending: true);

      return query.snapshots().map((snapshot) {
        return snapshot.docs.map((doc) {
          return TaskModel.fromMap(doc.id, doc.data());
        }).toList();
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get task statistics
  Future<Map<String, int>> getTaskStats() async {
    try {
      final tasks = await getTasksOnce();
      final total = tasks.length;
      final completed = tasks.where((t) => t.isCompleted).length;
      final pending = total - completed;
      final overdue = tasks.where((t) => t.isOverdue).length;

      return {
        'total': total,
        'completed': completed,
        'pending': pending,
        'overdue': overdue,
      };
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Delete all tasks (use with caution - mainly for testing)
  Future<void> deleteAllTasks() async {
    try {
      final tasks = await getTasksOnce();
      for (final task in tasks) {
        await deleteTask(task.id);
      }
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }
}
