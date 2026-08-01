import 'dart:async';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final _authStateController = StreamController<bool>.broadcast();
  bool _isLoggedIn = false;

  @override
  Stream<bool> get authStateChanges async* {
    yield _isLoggedIn;
    yield* _authStateController.stream;
  }

  String? _currentUserRole;

  @override
  String? get currentUserRole => _currentUserRole;

  @override
  Future<bool> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Accept any non-empty credentials for simulation
    if (email.isNotEmpty && password.length >= 6) {
      _isLoggedIn = true;
      _currentUserRole = email.contains('petugas') ? 'petugas' : 'admin';
      _authStateController.add(true);
      return true;
    }
    return false;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoggedIn = false;
    _authStateController.add(false);
  }
}
