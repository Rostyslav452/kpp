import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseAnalytics? analytics})
      : _auth = auth ?? FirebaseAuth.instance,
        _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAuth _auth;
  final FirebaseAnalytics _analytics;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await credential.user?.updateDisplayName(name.trim());
        await credential.user?.reload();
        await _analytics.logSignUp(signUpMethod: 'password');
      });

  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
        await _analytics.logLogin(loginMethod: 'password');
      });

  Future<void> sendPasswordReset({required String email}) => _guard(() async {
        await _auth.sendPasswordResetEmail(email: email.trim());
        await _analytics.logEvent(name: 'password_reset_requested');
      });

  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> updateProfile({String? name, String? photoUrl}) => _guard(() async {
        final user = _requireUser();
        if (name != null && name.trim() != user.displayName) {
          await user.updateDisplayName(name.trim());
        }
        if (photoUrl != null && photoUrl != user.photoURL) {
          await user.updatePhotoURL(photoUrl);
        }
        await user.reload();
        await _analytics.logEvent(name: 'profile_updated');
      });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guard(() async {
        final user = _requireUser();
        try {
          await user.updatePassword(newPassword);
        } on FirebaseAuthException catch (e) {
          if (e.code != 'requires-recent-login') rethrow;
          final credential = EmailAuthProvider.credential(
            email: user.email!,
            password: currentPassword,
          );
          await user.reauthenticateWithCredential(credential);
          await user.updatePassword(newPassword);
        }
        await _analytics.logEvent(name: 'password_changed');
      });

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Your session has expired. Please sign in again.');
    return user;
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  String _messageFor(String code) => switch (code) {
        'invalid-email' => 'The email address is not valid.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Could not sign in. Check your email and password.',
        'user-disabled' => 'This account has been disabled.',
        'email-already-in-use' => 'An account with this email already exists.',
        'weak-password' => 'The password is too weak. Use at least 8 characters.',
        'too-many-requests' => 'Too many attempts. Please wait a bit and try again.',
        'network-request-failed' => 'No connection. Check your internet and try again.',
        'requires-recent-login' =>
          'For security, please sign out and sign in again, then retry.',
        _ => 'Something went wrong. Please try again.',
      };
}

final authRepository = AuthRepository();
