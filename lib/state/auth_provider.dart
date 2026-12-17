import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../data/models/user_profile.dart';
import '../data/storage_repository.dart';
import '../data/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository, this._users, this._storage) : _user = _repository.currentUser {
    _subscription = _repository.userChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  final UserRepository _users;
  final StorageRepository _storage;
  late final StreamSubscription<User?> _subscription;

  User? _user;
  bool _loading = false;
  String? _error;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  String get displayName => _user?.displayName ?? 'Keeper';

  Future<bool> signIn({required String email, required String password}) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() async {
        await _repository.signUp(name: name, email: email, password: password);
        await _saveUserDocument();
      });

  Future<bool> saveProfile({
    required String name,
    PickedImage? avatar,
    String currentPassword = '',
    String newPassword = '',
  }) =>
      _run(() async {
        String? photoUrl;
        if (avatar != null) {
          photoUrl = await _storage.uploadImage(folder: 'avatars', userId: _user!.uid, image: avatar);
        }
        await _repository.updateProfile(name: name, photoUrl: photoUrl);
        await _saveUserDocument();
        if (newPassword.isNotEmpty) {
          await _repository.changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
        }
      });

  Future<void> signOut() => _repository.signOut();

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> _saveUserDocument() async {
    final user = _repository.currentUser;
    if (user == null) return;
    await _users.saveProfile(UserProfile(
      uid: user.uid,
      fullName: user.displayName ?? '',
      email: user.email ?? '',
      avatarUrl: user.photoURL,
    ));
  }

  Future<bool> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Could not save changes. Check your connection and try again.';
      return false;
    } finally {
      _user = _repository.currentUser;
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
