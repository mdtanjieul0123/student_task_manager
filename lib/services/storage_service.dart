import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/utils/error_handler.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Upload profile image
  Future<String> uploadProfileImage(File imageFile) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Generate a unique filename with timestamp
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('profile_images/$userId/$fileName');

      // Upload the file
      final uploadTask = await ref.putFile(imageFile);

      // Get the download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Delete profile image
  Future<void> deleteProfileImage() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // List all files in the user's folder
      final listResult =
          await _storage.ref().child('profile_images/$userId').listAll();

      // Delete all files in the folder
      for (final item in listResult.items) {
        await item.delete();
      }
    } on FirebaseException catch (e) {
      // Don't throw if no files exist
      if (e.code != 'storage/object-not-found') {
        throw ErrorHandler.getErrorMessage(e);
      }
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Delete a specific profile image by URL
  Future<void> deleteProfileImageByUrl(String imageUrl) async {
    try {
      // Extract path from URL
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'storage/object-not-found') {
        throw ErrorHandler.getErrorMessage(e);
      }
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Get the download URL for the current user's profile image
  Future<String?> getProfileImageUrl() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return null;
      }

      final listResult =
          await _storage.ref().child('profile_images/$userId').listAll();

      if (listResult.items.isNotEmpty) {
        // Get the most recent file (assuming the last one is the latest)
        final latestFile = listResult.items.last;
        return await latestFile.getDownloadURL();
      }
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'storage/object-not-found') {
        return null;
      }
      throw ErrorHandler.getErrorMessage(e);
    } catch (e) {
      throw ErrorHandler.getErrorMessage(e);
    }
  }

  // Compress image before upload (optional optimization)
  // Note: You'd need to add a package like flutter_image_compress for this
  // We're keeping it simple for now
}
