//lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';

class AuthState {
  final bool isLoading;
  final bool isLoggedIn;
  final String? token;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isLoggedIn = false,
    this.token,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? token,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      token: token ?? this.token,
      error: error,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  AuthState _state = const AuthState();
  AuthState get state => _state;

  final Future<Map<String, dynamic>> Function({
    required String email,
    required String password,
  })
  loginFn;

  final Future<Map<String, dynamic>> Function({
    required String name,
    required String email,
    required String password,
  })
  signupFn;

  AuthProvider({required this.loginFn, required this.signupFn});

  Future<void> login(String email, String password) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();
    try {
      final data = await loginFn(email: email, password: password);
      final token = data['token'] as String?;
      _state = _state.copyWith(
        isLoading: false,
        isLoggedIn: token != null,
        token: token,
      );
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<void> signup(String name, String email, String password) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();
    try {
      final data = await signupFn(name: name, email: email, password: password);
      final token = data['token'] as String?;
      _state = _state.copyWith(
        isLoading: false,
        isLoggedIn: token != null,
        token: token,
      );
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  void logout() {
    _state = const AuthState();
    notifyListeners();
  }
}
