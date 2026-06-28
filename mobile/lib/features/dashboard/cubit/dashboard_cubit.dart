import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' as drift;
import '../../dashboard/models/account_model.dart';
import '../../dashboard/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/accounts_dao.dart';
import '../../../core/database/daos/categories_dao.dart';
import '../../../core/database/daos/transactions_dao.dart';
import '../../../core/di/injection.dart';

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
  final _connectivity = Connectivity();

  DashboardCubit({required Dio dio}) : _dio = dio, super(const DashboardState());

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> loadDashboard() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final online = await _isOnline();

    if (online) {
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

        // Cache accounts
        final db = getIt<AppDatabase>();
        final accountsDbList = accounts.map((a) => AccountsTableData(
          id: a.id,
          userId: a.userId,
          accountName: a.accountName,
          accountType: a.accountType,
          balance: a.balance,
          color: a.color,
          icon: a.icon,
          isPrimary: a.isPrimary,
          syncStatus: 'synced',
          syncedAt: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        )).toList();
        await getIt<AccountsDao>().upsertAccounts(accountsDbList);

        // Cache categories
        final categoriesDbList = categories.map((c) => CategoriesTableData(
          id: c.id,
          userId: c.userId,
          categoryName: c.categoryName,
          categoryType: c.categoryType,
          color: c.color,
          icon: c.icon,
          isDefault: c.isDefault,
          syncStatus: 'synced',
          syncedAt: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        )).toList();
        await getIt<CategoriesDao>().upsertCategories(categoriesDbList);

        // Cache recent transactions
        final txnsDbList = recentTxns.map((t) => TransactionsTableData(
          id: t.id,
          userId: t.userId,
          accountId: t.accountId,
          categoryId: t.categoryId,
          amount: t.amount,
          transactionType: t.transactionType,
          description: t.description,
          transactionDate: t.transactionDate,
          isRecurring: t.isRecurring,
          recurrenceRule: t.recurrenceRule,
          syncStatus: 'synced',
          syncedAt: DateTime.now().millisecondsSinceEpoch,
          createdAt: t.createdAt ?? DateTime.now(),
          updatedAt: DateTime.now(),
        )).toList();
        await getIt<TransactionsDao>().upsertTransactions(txnsDbList);

        emit(state.copyWith(
          accounts: accounts,
          categories: categories,
          recentTransactions: recentTxns,
          totalBalance: totalBalance,
          totalIncome: (summaryData['total_income'] as num).toDouble(),
          totalExpense: (summaryData['total_expense'] as num).toDouble(),
          isLoading: false,
        ));
        return;
      } catch (_) {
        // Fallback to local DB on error
      }
    }

    // Fallback to local DB
    await _loadFromLocal();
  }

  Future<void> _loadFromLocal() async {
    try {
      final db = getIt<AppDatabase>();

      // Load accounts
      final cachedAccounts = await getIt<AccountsDao>().getAllAccounts();
      final accounts = cachedAccounts.map((a) => AccountModel(
        id: a.id,
        userId: a.userId,
        accountName: a.accountName,
        accountType: a.accountType,
        balance: a.balance,
        color: a.color,
        icon: a.icon,
        isPrimary: a.isPrimary,
      )).toList();

      // Load categories
      final cachedCategories = await getIt<CategoriesDao>().getAllCategories();
      final categories = cachedCategories.map((c) => CategoryModel(
        id: c.id,
        userId: c.userId,
        categoryName: c.categoryName,
        categoryType: c.categoryType,
        color: c.color,
        icon: c.icon,
        isDefault: c.isDefault,
      )).toList();

      // Load 5 recent transactions
      final query = db.select(db.transactionsTable).join([
        drift.leftOuterJoin(db.accountsTable, db.accountsTable.id.equalsExp(db.transactionsTable.accountId)),
        drift.leftOuterJoin(db.categoriesTable, db.categoriesTable.id.equalsExp(db.transactionsTable.categoryId)),
      ]);
      query.where(db.transactionsTable.syncStatus.isNotValue('pending_delete'));
      query.orderBy([drift.OrderingTerm.desc(db.transactionsTable.transactionDate)]);
      query.limit(5);

      final rows = await query.get();
      final recentTxns = rows.map((row) {
        final txn = row.readTable(db.transactionsTable);
        final acc = row.readTableOrNull(db.accountsTable);
        final cat = row.readTableOrNull(db.categoriesTable);

        return TransactionModel(
          id: txn.id,
          userId: txn.userId,
          accountId: txn.accountId,
          categoryId: txn.categoryId,
          amount: txn.amount,
          transactionType: txn.transactionType,
          description: txn.description,
          transactionDate: txn.transactionDate,
          isRecurring: txn.isRecurring,
          recurrenceRule: txn.recurrenceRule,
          accountName: acc?.accountName,
          accountIcon: acc?.icon,
          accountColor: acc?.color,
          categoryName: cat?.categoryName,
          categoryIcon: cat?.icon,
          categoryColor: cat?.color,
          syncStatus: txn.syncStatus,
          createdAt: txn.createdAt,
        );
      }).toList();

      // Calculate totals
      final totalBalance = accounts.fold<double>(0, (sum, a) => sum + a.balance);

      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final currentMonthTxns = await (db.select(db.transactionsTable)
            ..where((t) => t.transactionDate.isLargerOrEqualValue(firstDayOfMonth))
            ..where((t) => t.transactionDate.isSmallerOrEqualValue(lastDayOfMonth))
            ..where((t) => t.syncStatus.isNotValue('pending_delete')))
          .get();

      double income = 0;
      double expense = 0;
      for (final txn in currentMonthTxns) {
        if (txn.transactionType == 'income') {
          income += txn.amount;
        } else if (txn.transactionType == 'expense') {
          expense += txn.amount;
        }
      }

      emit(state.copyWith(
        accounts: accounts,
        categories: categories,
        recentTransactions: recentTxns,
        totalBalance: totalBalance,
        totalIncome: income,
        totalExpense: expense,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load dashboard from cache',
      ));
    }
  }
}
