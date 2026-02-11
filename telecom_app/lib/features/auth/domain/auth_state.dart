import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telecom_app/core/errors/exceptions.dart';
import 'package:telecom_app/core/network/auth_interceptor.dart';
import 'package:telecom_app/core/providers/providers.dart';
import 'package:telecom_app/features/auth/data/auth_repository.dart';

// Auth state
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final Map<String, dynamic>? user;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    Map<String, dynamic>? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error,
    );
  }
}

// Auth Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  final authInterceptor = ref.watch(authInterceptorProvider);
  return AuthRepository(client: client, authInterceptor: authInterceptor);
});

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final AuthInterceptor _authInterceptor;

  AuthNotifier({
    required AuthRepository repository,
    required AuthInterceptor authInterceptor,
  })  : _repository = repository,
        _authInterceptor = authInterceptor,
        super(const AuthState(isLoading: true)) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    if (!_authInterceptor.isAuthenticated) {
      state = const AuthState(isLoading: false, isAuthenticated: false);
      return;
    }

    try {
      final user = await _repository.getMe();
      state = AuthState(
        isLoading: false,
        isAuthenticated: true,
        user: user,
      );
    } catch (_) {
      state = const AuthState(isLoading: false, isAuthenticated: false);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.login(email: email, password: password);
      state = AuthState(
        isLoading: false,
        isAuthenticated: true,
        user: user,
      );
      return true;
    } on ServerException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Algo deu errado. Tente novamente.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required String state_,
    required String specialty,
    String? company,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        city: city,
        state: state_,
        specialty: specialty,
        company: company,
      );
      state = AuthState(
        isLoading: false,
        isAuthenticated: true,
        user: user,
      );
      return true;
    } on ServerException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      debugPrint('Register error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Algo deu errado. Tente novamente.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(isLoading: false, isAuthenticated: false);
  }
}

// Auth Notifier provider
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final authInterceptor = ref.watch(authInterceptorProvider);
  return AuthNotifier(
    repository: repository,
    authInterceptor: authInterceptor,
  );
});
