import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_google_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_facebook_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_github_usecase.dart';

class AuthProvider with ChangeNotifier {
  final LoginUseCase loginUseCase;
  final LoginWithGoogleUseCase loginWithGoogleUseCase;
  final LoginWithFacebookUseCase loginWithFacebookUseCase;
  final LoginWithGitHubUseCase loginWithGitHubUseCase;

  final bool testMode;
  final GlobalKey<NavigatorState>? navigatorKey;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  AuthProvider({
    required this.loginUseCase,
    required this.loginWithGoogleUseCase,
    required this.loginWithFacebookUseCase,
    required this.loginWithGitHubUseCase,
    this.testMode = false,
    this.navigatorKey,
  });

  Future<void> login(String email, String password) async {
    if (testMode) {
      debugPrint('AuthProvider.testMode: login short-circuited');
      _navigateToHome();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final result = await loginUseCase(email, password);
      result.fold(
        (failure) => _showError(failure.message),
        (user) => _navigateToHome(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    if (testMode) {
      debugPrint('AuthProvider.testMode: google short-circuited');
      _navigateToHome();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final result = await loginWithGoogleUseCase();
      result.fold(
        (failure) => _showError(failure.message),
        (user) => _navigateToHome(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithFacebook() async {
    if (testMode) {
      debugPrint('AuthProvider.testMode: facebook short-circuited');
      _navigateToHome();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final result = await loginWithFacebookUseCase();
      result.fold(
        (failure) => _showError(failure.message),
        (user) => _navigateToHome(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGitHub() async {
    if (testMode) {
      debugPrint('AuthProvider.testMode: github short-circuited');
      _navigateToHome();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final result = await loginWithGitHubUseCase();
      result.fold(
        (failure) => _showError(failure.message),
        (user) => _navigateToHome(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // Basic placeholder implementation so UI compiles.
    // Replace with actual usecase / repository call when available.
    try {
      // simulate network call
      await Future.delayed(const Duration(milliseconds: 200));
      // On success, you may want to update state and navigate
      _navigateToHome();
    } catch (e) {
      _showError(e.toString());
    }
    notifyListeners();
  }

  void _showError(String message) {
    debugPrint('Auth error: $message');
  }

  void _navigateToHome() {
    debugPrint('Navigate to home');
    if (navigatorKey?.currentState != null) {
      navigatorKey!.currentState!
          .pushNamedAndRemoveUntil('/home', (r) => false);
      return;
    }
    // Fallback: nothing, tests relying on widget tree checks will fail if navigation doesn't happen.
  }
}
