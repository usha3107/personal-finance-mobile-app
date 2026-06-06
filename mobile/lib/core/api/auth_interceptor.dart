import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../constants/api_endpoints.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final FlutterSecureStorage storage;
  final AuthCubit authCubit;

  bool _isRefreshing = false;
  Completer<bool>? _refreshCompleter;

  AuthInterceptor(this.dio, this.storage, this.authCubit);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Avoid refreshing for auth endpoints
    final path = err.requestOptions.path;
    if (path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/refresh')) {
      handler.next(err);
      return;
    }

    // If already refreshing, wait for the result
    if (_isRefreshing) {
      final success = await _refreshCompleter?.future ?? false;
      if (success) {
        // Retry the original request
        final retryResponse = await _retryRequest(err.requestOptions);
        handler.resolve(retryResponse);
      } else {
        handler.next(err);
      }
      return;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<bool>();

    try {
      final refreshToken = await storage.read(key: 'refresh_token');
      if (refreshToken == null) {
        _completeRefresh(false);
        await _forceLogout();
        handler.next(err);
        return;
      }

      // Create a new Dio instance to avoid interceptor loop
      final refreshDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
      final response = await refreshDio.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final newAccessToken = response.data['data']['access_token'] as String;
        final newRefreshToken = response.data['data']['refresh_token'] as String;

        await storage.write(key: 'access_token', value: newAccessToken);
        await storage.write(key: 'refresh_token', value: newRefreshToken);

        _completeRefresh(true);

        // Retry the original request with new token
        final retryResponse = await _retryRequest(err.requestOptions);
        handler.resolve(retryResponse);
      } else {
        _completeRefresh(false);
        await _forceLogout();
        handler.next(err);
      }
    } catch (e) {
      _completeRefresh(false);
      await _forceLogout();
      handler.next(err);
    }
  }

  void _completeRefresh(bool success) {
    _isRefreshing = false;
    _refreshCompleter?.complete(success);
    _refreshCompleter = null;
  }

  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final token = await storage.read(key: 'access_token');
    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $token',
      },
    );

    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  Future<void> _forceLogout() async {
    await storage.deleteAll();
    authCubit.logout();
  }
}
