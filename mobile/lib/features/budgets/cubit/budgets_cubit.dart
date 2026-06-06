import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../models/budget_model.dart';
import '../../../core/constants/api_endpoints.dart';

class BudgetsState extends Equatable {
  final List<BudgetModel> budgets;
  final bool isLoading;
  final String? errorMessage;

  const BudgetsState({
    this.budgets = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  BudgetsState copyWith({List<BudgetModel>? budgets, bool? isLoading, String? errorMessage, bool clearError = false}) {
    return BudgetsState(
      budgets: budgets ?? this.budgets,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [budgets, isLoading, errorMessage];
}

class BudgetsCubit extends Cubit<BudgetsState> {
  final Dio _dio;
  BudgetsCubit({required Dio dio}) : _dio = dio, super(const BudgetsState());

  Future<void> loadBudgets() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final response = await _dio.get(ApiEndpoints.budgets);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = (response.data['data'] as List).map((j) => BudgetModel.fromJson(j)).toList();
        emit(state.copyWith(budgets: list, isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Failed to load budgets'));
    }
  }

  Future<void> createBudget(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiEndpoints.budgets, data: data);
      if (response.statusCode == 201) {
        await loadBudgets();
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to create budget'));
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _dio.delete(ApiEndpoints.budget(id));
      emit(state.copyWith(budgets: state.budgets.where((b) => b.id != id).toList()));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete budget'));
    }
  }
}
