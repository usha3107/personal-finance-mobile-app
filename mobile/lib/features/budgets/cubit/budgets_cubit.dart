import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' as drift;
import '../models/budget_model.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/budgets_dao.dart';
import '../../../core/di/injection.dart';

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
  final _connectivity = Connectivity();

  BudgetsCubit({required Dio dio}) : _dio = dio, super(const BudgetsState());

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> loadBudgets() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.get(ApiEndpoints.budgets);
        if (response.statusCode == 200 && response.data['success'] == true) {
          final list = (response.data['data'] as List).map((j) => BudgetModel.fromJson(j)).toList();

          // Cache budgets
          final db = getIt<AppDatabase>();
          final budgetDbList = list.map((b) => BudgetsTableData(
            id: b.id,
            userId: b.userId,
            categoryId: b.categoryId,
            budgetName: b.budgetName,
            amountLimit: b.amountLimit,
            spentAmount: b.spentAmount,
            periodType: b.periodType,
            startDate: b.startDate,
            endDate: b.endDate,
            isActive: b.isActive,
            alertThreshold: b.alertThreshold,
            syncStatus: 'synced',
            syncedAt: DateTime.now().millisecondsSinceEpoch,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          )).toList();
          await getIt<BudgetsDao>().upsertBudgets(budgetDbList);

          emit(state.copyWith(budgets: list, isLoading: false));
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
      final db = getIt<AppDatabase>();
      final query = db.select(db.budgetsTable).join([
        drift.leftOuterJoin(db.categoriesTable, db.categoriesTable.id.equalsExp(db.budgetsTable.categoryId)),
      ]);

      final rows = await query.get();
      final list = rows.map((row) {
        final b = row.readTable(db.budgetsTable);
        final cat = row.readTableOrNull(db.categoriesTable);

        return BudgetModel(
          id: b.id,
          userId: b.userId,
          categoryId: b.categoryId,
          budgetName: b.budgetName,
          amountLimit: b.amountLimit,
          spentAmount: b.spentAmount,
          periodType: b.periodType,
          startDate: b.startDate,
          endDate: b.endDate,
          isActive: b.isActive,
          alertThreshold: b.alertThreshold,
          categoryName: cat?.categoryName,
          categoryIcon: cat?.icon,
          categoryColor: cat?.color,
        );
      }).toList();

      emit(state.copyWith(budgets: list, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load cached budgets',
      ));
    }
  }

  Future<void> createBudget(Map<String, dynamic> data) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.post(ApiEndpoints.budgets, data: data);
        if (response.statusCode == 201) {
          await loadBudgets();
        }
      } catch (e) {
        emit(state.copyWith(errorMessage: 'Failed to create budget'));
      }
    } else {
      emit(state.copyWith(errorMessage: 'Cannot create budgets while offline'));
    }
  }

  Future<void> deleteBudget(String id) async {
    final online = await _isOnline();

    if (online) {
      try {
        await _dio.delete(ApiEndpoints.budget(id));
        await getIt<BudgetsDao>().deleteBudget(id);
        emit(state.copyWith(budgets: state.budgets.where((b) => b.id != id).toList()));
      } catch (e) {
        emit(state.copyWith(errorMessage: 'Failed to delete budget'));
      }
    } else {
      emit(state.copyWith(errorMessage: 'Cannot delete budgets while offline'));
    }
  }
}
