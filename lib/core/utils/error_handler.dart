import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class ErrorHandler {
  /// Returns a user-friendly error message based on the exception type.
  static String getErrorMessage(dynamic exception) {
    print('❌ ERROR: $exception');
    print('   Type: ${exception.runtimeType}');

    // Handle string errors (if any exception was already converted)
    if (exception is String) {
      print('   String error: $exception');
      if (exception.isNotEmpty && !exception.startsWith('Exception:')) {
        return exception;
      }
      return exception.replaceAll('Exception: ', '');
    }

    if (exception is FirebaseAuthException) {
      return _getFirebaseAuthErrorMessage(exception);
    }

    if (exception is FirebaseException) {
      return _getFirebaseErrorMessage(exception);
    }

    if (exception is FormatException) {
      return 'Invalid data format. Please try again.';
    }

    if (exception is TimeoutException) {
      return 'Request timed out. Please check your internet connection.';
    }

    if (exception is Exception) {
      final msg = exception.toString();
      print('   Exception message: $msg');
      if (msg.contains('PERMISSION_DENIED')) {
        return 'You do not have permission to perform this action.';
      }
      if (msg.contains('UNAVAILABLE')) {
        return 'Service temporarily unavailable. Please try again.';
      }
      if (msg.contains('UNAUTHENTICATED')) {
        return 'Your session has expired. Please log in again.';
      }
      if (msg.contains('INVALID_ARGUMENT')) {
        return 'Invalid input provided. Please check your data.';
      }
      if (msg.contains('NOT_FOUND')) {
        return 'Resource not found. Please try again.';
      }
      if (msg.contains('already in use')) {
        return 'This email is already registered. Please log in instead.';
      }
      if (msg.contains('not authenticated')) {
        return 'You must be logged in to perform this action.';
      }
      return msg.replaceAll('Exception: ', '');
    }

    return 'An unexpected error occurred. Please try again later.';
  }

  /// Handles Firebase Authentication-specific errors
  static String _getFirebaseAuthErrorMessage(FirebaseAuthException e) {
    print('   FirebaseAuthException code: ${e.code}');
    print('   Message: ${e.message}');

    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address. Please sign up.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already registered. Please log in instead.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address. Please check and try again.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Please contact support.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'account-exists-with-different-credential':
        return 'This email is associated with a different sign-in method.';
      case 'requires-recent-login':
        return 'Please log in again to complete this action.';
      case 'provider-already-linked':
        return 'This account is already linked to this provider.';
      case 'invalid-verification-code':
        return 'Invalid verification code. Please try again.';
      case 'invalid-verification-id':
        return 'Verification session expired. Please try again.';
      case 'missing-client-identifier':
        return 'Client identifier is missing. Please contact support.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      default:
        return 'Authentication error: ${e.message ?? e.code}';
    }
  }

  /// Handles Firebase-specific errors (Firestore, Storage, etc.)
  static String _getFirebaseErrorMessage(FirebaseException e) {
    print('   FirebaseException code: ${e.code}');
    print('   Message: ${e.message}');

    switch (e.code) {
      case 'permission-denied':
        return 'You do not have permission to perform this action.';
      case 'not-found':
        return 'The requested resource was not found.';
      case 'already-exists':
        return 'The resource already exists.';
      case 'invalid-argument':
        return 'Invalid argument provided. Please check your input.';
      case 'unavailable':
        return 'Service is temporarily unavailable. Please try again.';
      case 'internal':
        return 'An internal error occurred. Please try again.';
      case 'failed-precondition':
        return 'Operation cannot be completed. Please try again.';
      case 'aborted':
        return 'Operation was aborted. Please try again.';
      case 'out-of-range':
        return 'Data is out of valid range.';
      case 'unauthenticated':
        return 'You must be logged in to perform this action.';
      case 'deadline-exceeded':
        return 'Request took too long. Please try again.';
      default:
        return 'An error occurred: ${e.message ?? e.code}';
    }
  }
}
