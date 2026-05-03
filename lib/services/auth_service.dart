import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

// True on Linux/macOS desktop where firebase_auth has no plugin and we run
// the app as a UI-only vibe-coding preview.
final bool _isDesktopPreview =
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS);

class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() {
    if (_isDesktopPreview) {
      return Future<void>.value();
    }
    return _auth.signOut();
  }

  static User? get currentUser => _isDesktopPreview ? null : _auth.currentUser;

  static Stream<User?> get authStateChanges => _isDesktopPreview
      ? const Stream<User?>.empty()
      : _auth.authStateChanges();
}

class AuthChangeNotifier extends ChangeNotifier {
  AuthChangeNotifier() {
    AuthService.authStateChanges.listen((_) {
      notifyListeners();
    });
  }
}
