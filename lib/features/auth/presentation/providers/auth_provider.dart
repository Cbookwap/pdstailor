import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/features/auth/data/auth_service.dart';

// State
class AuthState {
  final User? user;
  final String? role;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.role,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null;
  bool get isAdmin => role == 'admin';
  bool get isGuest => role == 'guest';

  AuthState copyWith({
    User? user,
    String? role,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      role: role ?? this.role,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Clear error if not provided
    );
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController();
});

class AuthController extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthController()
      : _authService = AuthService(),
        super(AuthState(isLoading: true)) {
    _init();
  }

  Future<void> _init() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final profile = await _authService.getUserProfile();
        state = AuthState(
          user: user,
          role: profile?['role'] ?? 'customer',
          isLoading: false,
        );
      } else {
        state = AuthState(isLoading: false);
      }
    } catch (e) {
      state = AuthState(isLoading: false, error: e.toString());
    }
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authService.signIn(email: email, password: password);
      if (response.user != null) {
        final profile = await _authService.getUserProfile();
        state = AuthState(
          user: response.user,
          role: profile?['role'] ?? 'customer',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> signUp(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Check if this is the default admin email
      final role = email == 'peculiardigitals@gmail.com' ? 'admin' : 'customer';
      
      final response = await _authService.signUp(
        email: email,
        password: password,
        fullName: name,
        role: role,
      );
      
      if (response.user != null) {
        // Auto sign in or wait for confirmation? Supabase defaults to auto sign in if email confirm is off.
        // If email confirm is on, user is null in session usually?
        // Let's assume email confirm is off for now or handle session.
        
        state = AuthState(
          user: response.user,
          role: role,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = AuthState(isLoading: false);
  }

  void setGuestMode() {
    state = AuthState(
      user: User(
        id: 'guest',
        appMetadata: {},
        userMetadata: {},
        aud: 'guest',
        createdAt: DateTime.now().toIso8601String(),
      ),
      role: 'guest', // Treat guest as admin for dev, or specific guest role
      isLoading: false,
    );
  }
}
