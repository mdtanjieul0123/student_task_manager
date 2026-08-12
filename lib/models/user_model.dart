import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.createdAt,
    required this.updatedAt,
  });

  // Named constructor for creating a new user (without id, createdAt, updatedAt)
  factory UserModel.newUser({
    required String name,
    required String email,
    String? profileImage,
  }) {
    final now = DateTime.now();
    return UserModel(
      id: '', // Will be set to Firebase Auth UID
      name: name,
      email: email,
      profileImage: profileImage,
      createdAt: now,
      updatedAt: now,
    );
  }

  // fromMap: Creates a UserModel from Firestore data
  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] as String,
      email: map['email'] as String,
      profileImage: map['profileImage'] as String?,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // toMap: Converts UserModel to Firestore data
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // copyWith: Creates a copy of the user with optional new values
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Getter for display name (returns name or 'User' if empty)
  String get displayName => name.isNotEmpty ? name : 'User';

  // Getter for initials (useful for avatar fallback)
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  // Check if user has a profile image
  bool get hasProfileImage => profileImage != null && profileImage!.isNotEmpty;
}
