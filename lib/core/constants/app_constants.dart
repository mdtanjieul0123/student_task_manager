class AppConstants {
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String tasksSubcollection = 'tasks';

  // App Configuration
  static const String appName = 'Student Task Manager';
  static const String appVersion = '1.0.0';

  // Error Messages
  static const String genericError = 'An error occurred. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String noInternetError =
      'No internet connection. Please check your network.';

  // Success Messages
  static const String loginSuccess = 'Login successful';
  static const String signupSuccess = 'Account created successfully';
  static const String taskCreated = 'Task created successfully';
  static const String taskUpdated = 'Task updated successfully';
  static const String taskDeleted = 'Task deleted successfully';

  // Validation Messages
  static const String emptyNameError = 'Name cannot be empty';
  static const String emptyEmailError = 'Email cannot be empty';
  static const String invalidEmailError = 'Please enter a valid email';
  static const String emptyPasswordError = 'Password cannot be empty';
  static const String weakPasswordError =
      'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';
  static const String emptyTaskTitle = 'Task title cannot be empty';
  static const String emptySubject = 'Subject cannot be empty';
  static const String emptyDescription = 'Description cannot be empty';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double defaultElevation = 2.0;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 300);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 500);
  static const Duration longAnimationDuration = Duration(milliseconds: 800);
}
