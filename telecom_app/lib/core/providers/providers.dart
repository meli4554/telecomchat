import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telecom_app/core/network/auth_interceptor.dart';
import 'package:telecom_app/core/network/dio_client.dart';
import 'package:telecom_app/core/network/error_interceptor.dart';

/// SharedPreferences - initialized in bootstrap
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup');
});

/// Connectivity
final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

/// Auth Interceptor
final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthInterceptor(prefs: prefs);
});

/// Error Interceptor
final errorInterceptorProvider = Provider<ErrorInterceptor>((ref) {
  return ErrorInterceptor();
});

/// Dio Client
final dioClientProvider = Provider<DioClient>((ref) {
  final authInterceptor = ref.watch(authInterceptorProvider);
  final errorInterceptor = ref.watch(errorInterceptorProvider);
  return DioClient(
    authInterceptor: authInterceptor,
    errorInterceptor: errorInterceptor,
  );
});

/// Connectivity stream
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.onConnectivityChanged;
});
