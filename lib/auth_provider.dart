// providers/auth_provider.dart
// Demonstrates: ChangeNotifier, State Management (Week 12/13), Firebase Auth (Week 11)

import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  String? _errorMessage;

  // Getters
  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    // In production: listen to Firebase auth state changes
    // FirebaseAuth.instance.authStateChanges().listen((firebaseUser) {
    //   if (firebaseUser == null) {
    //     _status = AuthStatus.unauthenticated;
    //   } else {
    //     _user = UserModel.fromFirebaseUser(firebaseUser);
    //     _status = AuthStatus.authenticated;
    //   }
    //   notifyListeners();
    // });

    // Demo: simulate initialization delay
    await Future.delayed(const Duration(milliseconds: 500));
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading();
      _clearError();

      // Simulate network call
      await Future.delayed(const Duration(seconds: 1));

      // Firebase Auth (uncomment in production):
      // final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      //   email: email,
      //   password: password,
      // );

      // Demo: validate simple credentials
      if (email.isEmpty || password.length < 6) {
        _setError('Invalid email or password.');
        return false;
      }

      _user = UserModel(
        uid: 'demo_uid_${email.hashCode}',
        name: email.split('@').first.replaceAll('.', ' '),
        email: email,
        createdAt: DateTime.now(),
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(_parseFirebaseError(e.toString()));
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _setLoading();
      _clearError();

      await Future.delayed(const Duration(seconds: 1));

      // Firebase Auth (uncomment in production):
      // final credential = await FirebaseAuth.instance
      //     .createUserWithEmailAndPassword(email: email, password: password);
      // await credential.user?.updateDisplayName(name);

      if (name.isEmpty || email.isEmpty || password.length < 6) {
        _setError('Please fill all fields correctly.');
        return false;
      }

      _user = UserModel(
        uid: 'demo_uid_${email.hashCode}',
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(_parseFirebaseError(e.toString()));
      return false;
    }
  }

  Future<void> signOut() async {
    // await FirebaseAuth.instance.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> updateProfile({String? name, String? phone}) async {
    if (_user == null) return false;
    try {
      _user = _user!.copyWith(name: name, phone: phone);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  String _parseFirebaseError(String error) {
    if (error.contains('user-not-found')) return 'No account found with this email.';
    if (error.contains('wrong-password')) return 'Incorrect password.';
    if (error.contains('email-already-in-use')) return 'Email already registered.';
    if (error.contains('weak-password')) return 'Password is too weak.';
    if (error.contains('invalid-email')) return 'Invalid email address.';
    return 'Authentication failed. Please try again.';
  }
}
