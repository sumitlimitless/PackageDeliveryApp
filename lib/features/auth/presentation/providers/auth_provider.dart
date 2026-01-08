
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/features/auth/data/models/user_model.dart';
import 'package:myapp/features/auth/data/repositories/auth_repository.dart';
import 'package:myapp/features/auth/data/repositories/user_repository.dart';

abstract class AuthState {}

class Authenticated extends AuthState {
  final UserModel user;
  Authenticated(this.user);
}

class Unauthenticated extends AuthState {}

class AuthLoading extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  AuthState _authState = AuthLoading();

  AuthProvider(this._authRepository, this._userRepository) {
    _authRepository.authStateChanges.listen((user) async {
      if (user == null) {
        _authState = Unauthenticated();
      } else {
        try {
          var userModel = await _userRepository.getUser(user.uid);

          // Self-healing: If user exists in Auth but not in Firestore, create a profile.
          if (userModel == null) {
            final name = user.displayName ?? user.email?.split('@').first ?? 'User';
            const role = 'user'; // Default role
            await _userRepository.createUser(user.uid, name, user.email!, role);
            // Fetch the newly created user model
            userModel = await _userRepository.getUser(user.uid);
          }

          if (userModel != null) {
            _authState = Authenticated(userModel);
          } else {
            // If it's still null, there's a problem creating the user profile.
            _authState = AuthError('Failed to create or fetch user data.');
          }
        } catch (e) {
          _authState = AuthError('Failed to fetch user data: $e');
        }
      }
      notifyListeners();
    });
  }

  AuthState get authState => _authState;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String role = 'user', // Default role is 'user'
  }) async {
    _authState = AuthLoading();
    notifyListeners();
    try {
      await _authRepository.signUp(name: name, email: email, password: password, role: role);
    } on FirebaseAuthException catch (e) {
      _authState = AuthError(e.message ?? 'An unknown error occurred.');
      notifyListeners();
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _authState = AuthLoading();
    notifyListeners();
    try {
      await _authRepository.signIn(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      _authState = AuthError(e.message ?? 'An unknown error occurred.');
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}
