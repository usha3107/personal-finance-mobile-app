import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../models/goal_model.dart';
import '../../../core/constants/api_endpoints.dart';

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
  GoalsCubit({required Dio dio}) : _dio = dio, super(const GoalsState());

  Future<void> loadGoals() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await _dio.get(ApiEndpoints.goals);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List).map((j) => GoalModel.fromJson(j)).toList();
        emit(state.copyWith(goals: list, isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Failed to load goals'));
    }
  }

  Future<void> createGoal(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiEndpoints.goals, data: data);
      if (response.statusCode == 201) {
        await loadGoals();
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to create goal'));
    }
  }

  Future<void> contributeToGoal(String goalId, double amount) async {
    try {
      final response = await _dio.post(ApiEndpoints.contribute(goalId), data: {'amount': amount});
      if (response.statusCode == 200 && response.data['success'] == true) {
        final updatedGoal = GoalModel.fromJson(response.data['data']);
        final updated = state.goals.map((g) => g.id == goalId ? updatedGoal : g).toList();
        emit(state.copyWith(goals: updated));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to add contribution'));
    }
  }

  Future<void> deleteGoal(String id) async {
    try {
      await _dio.delete(ApiEndpoints.goal(id));
      emit(state.copyWith(goals: state.goals.where((g) => g.id != id).toList()));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete goal'));
    }
  }
}
