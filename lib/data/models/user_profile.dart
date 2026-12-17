import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.avatarUrl,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? avatarUrl;

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'email': email,
        'avatarUrl': avatarUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
