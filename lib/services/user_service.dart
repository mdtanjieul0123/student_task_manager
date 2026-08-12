import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get reference to a specific user document
  DocumentReference<Map<String, dynamic>> _getUserDocument(String userId) {
    return _firestore.collection(AppConstants.usersCollection).doc(userId);
  }

  // Get current user's document reference
  DocumentReference<Map<String, dynamic>> _getCurrentUserDocument() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw Exception('User not authenticated');
    }
    return _getUserDocument(userId);
  }

  // Create user profile after successful registration
  Future<void> createUserProfile(UserModel user) async {
    try {
      print('💾 UserService: Creating user profile for user ID: ${user.id}');
      await _getUserDocument(user.id).set(user.toMap());
      print('✅ UserService: User profile created successfully');
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException creating profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error creating profile: $e');
      rethrow;
    }
  }

  // Get user profile by ID
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      print('📖 UserService: Getting user profile for user ID: $userId');
      final doc = await _getUserDocument(userId).get();
      if (doc.exists) {
        print('✅ UserService: User profile found');
        return UserModel.fromMap(doc.id, doc.data()!);
      }
      print('⚠️  UserService: No user profile found');
      return null;
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException getting profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error getting profile: $e');
      rethrow;
    }
  }

  // Get current user's profile
  Future<UserModel?> getCurrentUserProfile() async {
    try {
      print('📖 UserService: Getting current user profile');
      final doc = await _getCurrentUserDocument().get();
      if (doc.exists) {
        print('✅ UserService: Current user profile found');
        return UserModel.fromMap(doc.id, doc.data()!);
      }
      print('⚠️  UserService: No current user profile found');
      return null;
    } on FirebaseException catch (e) {
      print(
          '❌ UserService: FirebaseException getting current profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error getting current profile: $e');
      rethrow;
    }
  }

  // Update user name
  Future<void> updateUserName(String userId, String name) async {
    try {
      print('✏️  UserService: Updating user name for user ID: $userId');
      await _getUserDocument(userId).update({
        'name': name.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ UserService: User name updated successfully');
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException updating name: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error updating name: $e');
      rethrow;
    }
  }

  // Update profile image URL
  Future<void> updateProfileImage(String userId, String imageUrl) async {
    try {
      print('🖼️  UserService: Updating profile image for user ID: $userId');
      await _getUserDocument(userId).update({
        'profileImage': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ UserService: Profile image updated successfully');
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException updating image: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error updating image: $e');
      rethrow;
    }
  }

  // Update both name and profile image in one operation
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? profileImage,
  }) async {
    try {
      print('✏️  UserService: Updating user profile for user ID: $userId');
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (name != null && name.trim().isNotEmpty) {
        updates['name'] = name.trim();
      }

      if (profileImage != null) {
        updates['profileImage'] = profileImage;
      }

      await _getUserDocument(userId).update(updates);
      print('✅ UserService: User profile updated successfully');
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException updating profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error updating profile: $e');
      rethrow;
    }
  }

  // Delete user profile (use with caution)
  Future<void> deleteUserProfile(String userId) async {
    try {
      print('🗑️  UserService: Deleting user profile for user ID: $userId');
      await _getUserDocument(userId).delete();
      print('✅ UserService: User profile deleted successfully');
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException deleting profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error deleting profile: $e');
      rethrow;
    }
  }

  // Check if user profile exists
  Future<bool> userProfileExists(String userId) async {
    try {
      print(
          '🔍 UserService: Checking if user profile exists for user ID: $userId');
      final doc = await _getUserDocument(userId).get();
      final exists = doc.exists;
      print('✅ UserService: Profile exists: $exists');
      return exists;
    } on FirebaseException catch (e) {
      print('❌ UserService: FirebaseException checking profile: ${e.code}');
      rethrow;
    } catch (e) {
      print('❌ UserService: Unexpected error checking profile: $e');
      rethrow;
    }
  }
}
