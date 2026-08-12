import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';
import '../core/utils/error_handler.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final StorageService _storageService = StorageService();

  User? _user;
  UserModel? _userProfile;
  bool _isLoading = false;
  String? _error;

  AuthProvider() {
    _initAuthListener();
  }

  // Getters
  User? get user => _user;
  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String? get userId => _user?.uid;
  String get userName => _userProfile?.displayName ?? 'User';
  String get userEmail => _userProfile?.email ?? _user?.email ?? '';

  // Initialize auth state listener
  void _initAuthListener() {
    _authService.authStateChanges.listen(
      (User? user) async {
        print('🔄 Auth state changed: user=${user?.email ?? "null"}');
        _user = user;
        if (user != null) {
          await _loadUserProfile(user.uid);
        } else {
          _userProfile = null;
        }
        notifyListeners();
      },
      onError: (error) {
        print('❌ Auth state listener error: $error');
        _error = ErrorHandler.getErrorMessage(error);
        notifyListeners();
      },
    );
  }

  // Load user profile from Firestore
  Future<void> _loadUserProfile(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final profile = await _userService.getUserProfile(userId);
      _userProfile = profile;

      // If profile doesn't exist, create one (fallback)
      if (profile == null && _user != null) {
        await _createUserProfile();
      }
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create user profile (used when profile doesn't exist)
  Future<void> _createUserProfile() async {
    if (_user == null) return;

    try {
      final newUser = UserModel.newUser(
        name: _user!.displayName ?? _user!.email?.split('@').first ?? 'User',
        email: _user!.email ?? '',
      );

      await _userService.createUserProfile(
        newUser.copyWith(id: _user!.uid),
      );

      // Reload profile
      await _loadUserProfile(_user!.uid);
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      notifyListeners();
    }
  }

  // Sign up
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('📝 Starting sign up for email: $email');

      // Create auth user
      print('🔐 Creating Firebase auth user...');
      final userCredential = await _authService.signUp(
        email: email,
        password: password,
      );
      print('✅ Auth user created: ${userCredential.user?.uid}');

      // Create user profile
      print('👤 Creating user profile in Firestore...');
      final user = UserModel.newUser(
        name: name.trim(),
        email: email.trim(),
      );

      await _userService.createUserProfile(
        user.copyWith(id: userCredential.user!.uid),
      );
      print('✅ User profile created in Firestore');

      // Reload user profile
      print('🔄 Loading user profile...');
      await _loadUserProfile(userCredential.user!.uid);
      print('✅ Sign up completed successfully');

      return true;
    } catch (e, stackTrace) {
      print('❌ Sign up error: $e');
      print('Stack trace: $stackTrace');
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔐 Starting login for email: $email');

      await _authService.login(
        email: email,
        password: password,
      );

      print('✅ Login successful');

      // Profile will be loaded by auth state listener
      return true;
    } catch (e, stackTrace) {
      print('❌ Login error: $e');
      print('Stack trace: $stackTrace');
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.logout();
      _user = null;
      _userProfile = null;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Reset password
  Future<bool> resetPassword({required String email}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    String? name,
    String? profileImage,
  }) async {
    if (_user == null || _userProfile == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Update in Firestore
      await _userService.updateUserProfile(
        userId: _user!.uid,
        name: name,
        profileImage: profileImage,
      );

      // Reload profile
      await _loadUserProfile(_user!.uid);
      return true;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage(File imageFile) async {
    if (_user == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return null;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Upload to Firebase Storage
      final imageUrl = await _storageService.uploadProfileImage(imageFile);

      // Update profile with new image URL
      await updateUserProfile(profileImage: imageUrl);

      return imageUrl;
    } catch (e) {
      _error = ErrorHandler.getErrorMessage(e);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get user profile image URL with fallback
  String getProfileImageUrl() {
    return _userProfile?.profileImage ?? '';
  }

  // Check if user has profile image
  bool get hasProfileImage => _userProfile?.hasProfileImage ?? false;
}
