import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 AuthService: Creating user with email: $email');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print(
          '✅ AuthService: User created successfully: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('❌ AuthService: FirebaseAuthException during sign up: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ AuthService: Unexpected error during sign up: $e');
      rethrow;
    }
  }

  // Login with email and password
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 AuthService: Signing in with email: $email');
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('✅ AuthService: Sign in successful: ${userCredential.user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('❌ AuthService: FirebaseAuthException during login: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ AuthService: Unexpected error during login: $e');
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      print('🚪 AuthService: Logging out');
      await _auth.signOut();
      print('✅ AuthService: Logged out successfully');
    } on FirebaseAuthException catch (e) {
      print('❌ AuthService: FirebaseAuthException during logout: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ AuthService: Unexpected error during logout: $e');
      rethrow;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      print('📧 AuthService: Sending password reset email to: $email');
      await _auth.sendPasswordResetEmail(email: email.trim());
      print('✅ AuthService: Password reset email sent');
    } on FirebaseAuthException catch (e) {
      print(
          '❌ AuthService: FirebaseAuthException during password reset: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ AuthService: Unexpected error during password reset: $e');
      rethrow;
    }
  }

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Get user's email
  String? get userEmail => _auth.currentUser?.email;

  // Get user's display name (from Firebase Auth, though we use Firestore for profile)
  String? get userDisplayName => _auth.currentUser?.displayName;

  // Refresh user token (useful for session management)
  Future<void> refreshUser() async {
    await _auth.currentUser?.reload();
  }
}
