import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../dashboard/models/account_model.dart';
import '../../dashboard/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../../core/constants/api_endpoints.dart';

class DashboardState extends Equatable {
  final List<AccountModel> accounts;
  final List<CategoryModel> categories;
  final List<TransactionModel> recentTransactions;
  final double totalBalance;
  final double totalIncome;
  final double totalExpense;
  final bool isLoading;
  final String? errorMessage;

  const DashboardState({
    this.accounts = const [],
    this.categories = const [],
    this.recentTransactions = const [],
    this.totalBalance = 0,
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  DashboardState copyWith({
    List<AccountModel>? accounts,
    List<CategoryModel>? categories,
    List<TransactionModel>? recentTransactions,
    double? totalBalance,
    double? totalIncome,
    double? totalExpense,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      accounts: accounts ?? this.accounts,
      categories: categories ?? this.categories,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      totalBalance: totalBalance ?? this.totalBalance,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [accounts, categories, recentTransactions, totalBalance, totalIncome, totalExpense, isLoading, errorMessage];
}

class DashboardCubit extends Cubit<DashboardState> {
  final Dio _dio;

  DashboardCubit({required Dio dio}) : _dio = dio, super(const DashboardState());

  Future<void> loadDashboard() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final now = DateTime.now();
      final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';

      final results = await Future.wait([
        _dio.get(ApiEndpoints.accounts),
        _dio.get(ApiEndpoints.categories),
        _dio.get(ApiEndpoints.transactions, queryParameters: {'page': '1', 'limit': '5'}),
        _dio.get(ApiEndpoints.monthlySummary, queryParameters: {'month': month}),
      ]);

      final accountsData = results[0].data['data'] as List;
      final categoriesData = results[1].data['data'] as List;
      final txnData = results[2].data['data']['transactions'] as List;
      final summaryData = results[3].data['data'];

      final accounts = accountsData.map((j) => AccountModel.fromJson(j)).toList();
      final categories = categoriesData.map((j) => CategoryModel.fromJson(j)).toList();
      final recentTxns = txnData.map((j) => TransactionModel.fromJson(j)).toList();
      final totalBalance = accounts.fold<double>(0, (sum, a) => sum + a.balance);

      emit(state.copyWith(
        accounts: accounts,
        categories: categories,
        recentTransactions: recentTxns,
        totalBalance: totalBalance,
        totalIncome: (summaryData['total_income'] as num).toDouble(),
        totalExpense: (summaryData['total_expense'] as num).toDouble(),
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Failed to load dashboard'));
    }
  }
}
