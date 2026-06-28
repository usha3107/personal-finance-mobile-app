import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:fintrack/features/auth/cubit/auth_cubit.dart';
import 'package:fintrack/features/auth/cubit/auth_state.dart';
import 'package:fintrack/features/auth/data/auth_repository.dart';
import 'package:fintrack/features/auth/models/auth_result.dart';
import 'package:fintrack/features/auth/models/user_model.dart';
import 'package:fintrack/core/utils/secure_storage_service.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockSecureStorageService mockSecureStorageService;
  late AuthCubit authCubit;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockSecureStorageService = MockSecureStorageService();
    
    // Stub common storage calls
    when(() => mockSecureStorageService.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => mockSecureStorageService.saveRefreshToken(any())).thenAnswer((_) async {});
    when(() => mockSecureStorageService.clearAll()).thenAnswer((_) async {});

    authCubit = AuthCubit(
      authRepository: mockAuthRepository,
      storageService: mockSecureStorageService,
    );
  });

  tearDown(() {
    authCubit.close();
  });

  group('AuthCubit', () {
    const testUser = UserModel(
      id: 'user-123',
      email: 'test@example.com',
      fullName: 'Test User',
      currencyCode: 'USD',
    );

    test('initial state has isAuthenticated as false and user as null', () {
      expect(authCubit.state.isAuthenticated, false);
      expect(authCubit.state.user, null);
      expect(authCubit.state.isLoading, false);
      expect(authCubit.state.errorMessage, null);
    });

    blocTest<AuthCubit, AuthState>(
      'login emits a state with isLoading: true followed by a state with isAuthenticated: true on success',
      build: () {
        when(() => mockAuthRepository.login('test@example.com', 'Password123!'))
            .thenAnswer((_) async => const AuthSuccess(
                  user: testUser,
                  accessToken: 'access-token-123',
                  refreshToken: 'refresh-token-123',
                ));
        return authCubit;
      },
      act: (cubit) => cubit.login('test@example.com', 'Password123!'),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          user: testUser,
          accessToken: 'access-token-123',
          refreshToken: 'refresh-token-123',
          isAuthenticated: true,
          isLoading: false,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'login emits a state with isLoading: true followed by a state with a non-null errorMessage on API failure',
      build: () {
        when(() => mockAuthRepository.login('test@example.com', 'wrong-pass'))
            .thenAnswer((_) async => const AuthFailure(
                  message: 'Invalid credentials',
                ));
        return authCubit;
      },
      act: (cubit) => cubit.login('test@example.com', 'wrong-pass'),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          errorMessage: 'Invalid credentials',
          isAuthenticated: false,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'logout emits a state with isAuthenticated: false and user as null',
      build: () {
        when(() => mockAuthRepository.logout()).thenAnswer((_) async {});
        return authCubit;
      },
      act: (cubit) => cubit.logout(),
      expect: () => [
        const AuthState(), // default state is unauthenticated and user is null
      ],
    );
  });
}
