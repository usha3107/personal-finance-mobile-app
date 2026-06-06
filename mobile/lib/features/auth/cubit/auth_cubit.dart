import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_repository.dart';
import '../models/auth_result.dart';
import '../../../core/utils/secure_storage_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final SecureStorageService _storageService;

  AuthCubit({
    required AuthRepository authRepository,
    required SecureStorageService storageService,
  })  : _authRepository = authRepository,
        _storageService = storageService,
        super(const AuthState());

  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await _authRepository.login(email, password);

    switch (result) {
      case AuthSuccess(:final user, :final accessToken, :final refreshToken):
        await _storageService.saveAccessToken(accessToken);
        await _storageService.saveRefreshToken(refreshToken);
        emit(state.copyWith(
          user: user,
          accessToken: accessToken,
          refreshToken: refreshToken,
          isAuthenticated: true,
          isLoading: false,
        ));
      case AuthFailure(:final message):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: message,
          isAuthenticated: false,
        ));
    }
  }

  Future<void> register(RegisterFormData data) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await _authRepository.register(data);

    switch (result) {
      case AuthSuccess(:final user, :final accessToken, :final refreshToken):
        await _storageService.saveAccessToken(accessToken);
        await _storageService.saveRefreshToken(refreshToken);
        emit(state.copyWith(
          user: user,
          accessToken: accessToken,
          refreshToken: refreshToken,
          isAuthenticated: true,
          isLoading: false,
        ));
      case AuthFailure(:final message):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: message,
          isAuthenticated: false,
        ));
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    await _storageService.clearAll();
    emit(const AuthState());
  }

  Future<void> checkAuthStatus() async {
    final accessToken = await _storageService.getAccessToken();
    final refreshToken = await _storageService.getRefreshToken();

    if (accessToken != null && refreshToken != null) {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(state.copyWith(
          user: user,
          accessToken: accessToken,
          refreshToken: refreshToken,
          isAuthenticated: true,
        ));
      } else {
        await _storageService.clearAll();
        emit(const AuthState());
      }
    }
  }
}
