import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/goal_model.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/goals_dao.dart';
import '../../../core/di/injection.dart';

class GoalsState extends Equatable {
  final List<GoalModel> goals;
  final bool isLoading;
  final String? errorMessage;

  const GoalsState({this.goals = const [], this.isLoading = false, this.errorMessage});

  GoalsState copyWith({List<GoalModel>? goals, bool? isLoading, String? errorMessage, bool clearError = false}) {
    return GoalsState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [goals, isLoading, errorMessage];
}

class GoalsCubit extends Cubit<GoalsState> {
  final Dio _dio;
  final _connectivity = Connectivity();

  GoalsCubit({required Dio dio}) : _dio = dio, super(const GoalsState());

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> loadGoals() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.get(ApiEndpoints.goals);
        if (response.statusCode == 200 && response.data['success'] == true) {
          final list = (response.data['data'] as List).map((j) => GoalModel.fromJson(j)).toList();

          // Cache goals
          final goalsDbList = list.map((g) => GoalsTableData(
            id: g.id,
            userId: g.userId,
            goalName: g.goalName,
            targetAmount: g.targetAmount,
            savedAmount: g.savedAmount,
            targetDate: g.targetDate,
            goalColor: g.goalColor,
            goalIcon: g.goalIcon,
            isCompleted: g.isCompleted,
            syncStatus: 'synced',
            syncedAt: DateTime.now().millisecondsSinceEpoch,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          )).toList();
          await getIt<GoalsDao>().upsertGoals(goalsDbList);

          emit(state.copyWith(goals: list, isLoading: false));
          return;
        }
      } catch (_) {
        // Fallback to local DB on error
      }
    }

    // Fallback or offline load
    await _loadFromLocal();
  }

  Future<void> _loadFromLocal() async {
    try {
      final cachedGoals = await getIt<GoalsDao>().getAllGoals();
      final list = cachedGoals.map((g) => GoalModel(
        id: g.id,
        userId: g.userId,
        goalName: g.goalName,
        targetAmount: g.targetAmount,
        savedAmount: g.savedAmount,
        targetDate: g.targetDate,
        goalColor: g.goalColor,
        goalIcon: g.goalIcon,
        isCompleted: g.isCompleted,
      )).toList();

      emit(state.copyWith(goals: list, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load cached goals',
      ));
    }
  }

  Future<void> createGoal(Map<String, dynamic> data) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.post(ApiEndpoints.goals, data: data);
        if (response.statusCode == 201) {
          await loadGoals();
        }
      } catch (e) {
        emit(state.copyWith(errorMessage: 'Failed to create goal'));
      }
    } else {
      emit(state.copyWith(errorMessage: 'Cannot create goals while offline'));
    }
  }

  Future<void> contributeToGoal(String goalId, double amount) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.post(ApiEndpoints.contribute(goalId), data: {'amount': amount});
        if (response.statusCode == 200 && response.data['success'] == true) {
          final updatedGoal = GoalModel.fromJson(response.data['data']);
          
          // Cache the updated goal
          final db = getIt<AppDatabase>();
          await db.into(db.goalsTable).insert(
            GoalsTableData(
              id: updatedGoal.id,
              userId: updatedGoal.userId,
              goalName: updatedGoal.goalName,
              targetAmount: updatedGoal.targetAmount,
              savedAmount: updatedGoal.savedAmount,
              targetDate: updatedGoal.targetDate,
              goalColor: updatedGoal.goalColor,
              goalIcon: updatedGoal.goalIcon,
              isCompleted: updatedGoal.isCompleted,
              syncStatus: 'synced',
              syncedAt: DateTime.now().millisecondsSinceEpoch,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            mode: InsertMode.insertOrReplace,
          );

          final updated = state.goals.map((g) => g.id == goalId ? updatedGoal : g).toList();
          emit(state.copyWith(goals: updated));
        }
      } catch (e) {
        emit(state.copyWith(errorMessage: 'Failed to add contribution'));
      }
    } else {
      emit(state.copyWith(errorMessage: 'Cannot contribute to goals while offline'));
    }
  }

  Future<void> deleteGoal(String id) async {
    final online = await _isOnline();

    if (online) {
      try {
        await _dio.delete(ApiEndpoints.goal(id));
        await getIt<GoalsDao>().deleteGoal(id);
        emit(state.copyWith(goals: state.goals.where((g) => g.id != id).toList()));
      } catch (e) {
        emit(state.copyWith(errorMessage: 'Failed to delete goal'));
      }
    } else {
      emit(state.copyWith(errorMessage: 'Cannot delete goals while offline'));
    }
  }
}
