import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import '../api/api_client.dart';
import '../api/auth_interceptor.dart';
import '../utils/secure_storage_service.dart';
import '../utils/biometric_service.dart';
import '../utils/sync_manager.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/dashboard/cubit/dashboard_cubit.dart';
import '../../features/transactions/cubit/transactions_cubit.dart';
import '../../features/budgets/cubit/budgets_cubit.dart';
import '../../features/goals/cubit/goals_cubit.dart';
import '../../features/profile/cubit/profile_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Core services
  const secureStorage = FlutterSecureStorage();
  final storageService = SecureStorageService(storage: secureStorage);
  getIt.registerSingleton<SecureStorageService>(storageService);

  // Dio
  final dio = createDioClient();
  getIt.registerSingleton<Dio>(dio);

  // Auth repository
  final authRepository = AuthRepositoryImpl(dio: dio);
  getIt.registerSingleton<AuthRepository>(authRepository);

  // Auth cubit
  final authCubit = AuthCubit(
    authRepository: authRepository,
    storageService: storageService,
  );
  getIt.registerSingleton<AuthCubit>(authCubit);

  // Auth interceptor
  final authInterceptor = AuthInterceptor(dio, secureStorage, authCubit);
  dio.interceptors.insert(0, authInterceptor);

  // Biometric service
  final biometricService = BiometricService(storage: storageService);
  getIt.registerSingleton<BiometricService>(biometricService);

  // Sync manager
  final syncManager = SyncManager();
  getIt.registerSingleton<SyncManager>(syncManager);

  // Feature cubits
  getIt.registerFactory<DashboardCubit>(() => DashboardCubit(dio: dio));
  getIt.registerFactory<TransactionsCubit>(() => TransactionsCubit(dio: dio));
  getIt.registerFactory<BudgetsCubit>(() => BudgetsCubit(dio: dio));
  getIt.registerFactory<GoalsCubit>(() => GoalsCubit(dio: dio));
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(dio: dio));
}
