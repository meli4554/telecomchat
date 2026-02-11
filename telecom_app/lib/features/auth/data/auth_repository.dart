import 'package:telecom_app/core/constants/api_endpoints.dart';
import 'package:telecom_app/core/network/auth_interceptor.dart';
import 'package:telecom_app/core/network/dio_client.dart';

class AuthRepository {
  final DioClient _client;
  final AuthInterceptor _authInterceptor;

  AuthRepository({
    required DioClient client,
    required AuthInterceptor authInterceptor,
  })  : _client = client,
        _authInterceptor = authInterceptor;

  bool get isAuthenticated => _authInterceptor.isAuthenticated;

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required String state,
    required String specialty,
    String? company,
  }) async {
    final response = await _client.post(
      ApiEndpoints.register,
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'city': city,
        'state': state,
        'specialty': specialty,
        if (company != null && company.isNotEmpty) 'company': company,
      },
    );

    final data = response.data as Map<String, dynamic>;
    await _authInterceptor.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );
    return data['user'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = response.data as Map<String, dynamic>;
    await _authInterceptor.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );
    return data['user'] as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _authInterceptor.clearTokens();
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _client.get(ApiEndpoints.me);
    return response.data as Map<String, dynamic>;
  }
}
