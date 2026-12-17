import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/user_profile.dart';

abstract class UserRepository {
  Future<void> saveProfile(UserProfile profile);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> saveProfile(UserProfile profile) =>
      _db.collection('users').doc(profile.uid).set(profile.toMap(), SetOptions(merge: true));
}
