import 'package:dio/dio.dart';
import '../models/auth_result.dart';
import '../models/user_model.dart';
import '../../../core/constants/api_endpoints.dart';

class RegisterFormData {
  final String email;
  final String password;
  final String fullName;
  final String? currencyCode;

  const RegisterFormData({
    required this.email,
    required this.password,
    required this.fullName,
    this.currencyCode,
  });
}

abstract class AuthRepository {
  Future<AuthResult> login(String email, String password);
  Future<AuthResult> register(RegisterFormData data);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;

  AuthRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<AuthResult> login(String email, String password) async {
    try {
      final response = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        return AuthSuccess(
          user: UserModel.fromJson(data['user']),
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
      }

      return AuthFailure(
        message: response.data['message'] ?? 'Login failed',
      );
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Network error occurred';
      return AuthFailure(message: message);
    } catch (e) {
      return AuthFailure(message: 'An unexpected error occurred');
    }
  }

  @override
  Future<AuthResult> register(RegisterFormData data) async {
    try {
      final response = await _dio.post(ApiEndpoints.register, data: {
        'email': data.email,
        'password': data.password,
        'full_name': data.fullName,
        if (data.currencyCode != null) 'currency_code': data.currencyCode,
      });

      if (response.statusCode == 201 && response.data['success'] == true) {
        final resData = response.data['data'];
        return AuthSuccess(
          user: UserModel.fromJson(resData['user']),
          accessToken: resData['access_token'] as String,
          refreshToken: resData['refresh_token'] as String,
        );
      }

      return AuthFailure(
        message: response.data['message'] ?? 'Registration failed',
      );
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Network error occurred';
      return AuthFailure(message: message);
    } catch (e) {
      return AuthFailure(message: 'An unexpected error occurred');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Logout should succeed even if the API call fails
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      if (response.statusCode == 200 && response.data['success'] == true) {
        return UserModel.fromJson(response.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
