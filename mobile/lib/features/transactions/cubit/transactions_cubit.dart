import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import '../models/transaction_model.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/transactions_dao.dart';
import '../../../core/di/injection.dart';
import '../../auth/cubit/auth_cubit.dart';

class TransactionsState extends Equatable {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;
  final int currentPage;

  const TransactionsState({
    this.transactions = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.errorMessage,
    this.currentPage = 1,
  });

  TransactionsState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    bool? hasMore,
    String? errorMessage,
    int? currentPage,
    bool clearError = false,
  }) {
    return TransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [transactions, isLoading, hasMore, errorMessage, currentPage];
}

class TransactionsCubit extends Cubit<TransactionsState> {
  final Dio _dio;
  final _connectivity = Connectivity();

  TransactionsCubit({required Dio dio})
      : _dio = dio,
        super(const TransactionsState());

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> loadTransactions({int page = 1, TransactionFilter? filter}) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final online = await _isOnline();

    if (online) {
      try {
        final queryParams = <String, dynamic>{
          'page': page.toString(),
          'limit': '20',
        };

        if (filter != null) {
          if (filter.accountId != null) queryParams['account_id'] = filter.accountId;
          if (filter.categoryId != null) queryParams['category_id'] = filter.categoryId;
          if (filter.transactionType != null) queryParams['transaction_type'] = filter.transactionType;
          if (filter.startDate != null) queryParams['start_date'] = filter.startDate!.toIso8601String();
          if (filter.endDate != null) queryParams['end_date'] = filter.endDate!.toIso8601String();
        }

        final response = await _dio.get(
          ApiEndpoints.transactions,
          queryParameters: queryParams,
        );

        if (response.statusCode == 200 && response.data['success'] == true) {
          final data = response.data['data'];
          final txnList = (data['transactions'] as List)
              .map((j) => TransactionModel.fromJson(j as Map<String, dynamic>))
              .toList();
          final pagination = data['pagination'];
          final totalPages = pagination['total_pages'] as int;

          // Cache categories and accounts first, then transactions
          final db = getIt<AppDatabase>();
          for (final j in data['transactions'] as List) {
            final account = j['account'] as Map<String, dynamic>?;
            if (account != null) {
              await db.into(db.accountsTable).insert(
                AccountsTableData(
                  id: account['id'] as String,
                  userId: j['user_id'] as String,
                  accountName: account['account_name'] as String,
                  accountType: account['account_type'] as String,
                  balance: (account['balance'] as num?)?.toDouble() ?? 0.0,
                  color: account['color'] as String,
                  icon: account['icon'] as String,
                  isPrimary: account['is_primary'] as bool? ?? false,
                  syncStatus: 'synced',
                  syncedAt: DateTime.now().millisecondsSinceEpoch,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
                mode: InsertMode.insertOrReplace,
              );
            }
            final category = j['category'] as Map<String, dynamic>?;
            if (category != null) {
              await db.into(db.categoriesTable).insert(
                CategoriesTableData(
                  id: category['id'] as String,
                  userId: j['user_id'] as String,
                  categoryName: category['category_name'] as String,
                  categoryType: category['category_type'] as String,
                  color: category['color'] as String,
                  icon: category['icon'] as String,
                  isDefault: category['is_default'] as bool? ?? false,
                  syncStatus: 'synced',
                  syncedAt: DateTime.now().millisecondsSinceEpoch,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
                mode: InsertMode.insertOrReplace,
              );
            }
          }

          final dbTxns = txnList.map((t) => TransactionsTableData(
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

          await getIt<TransactionsDao>().upsertTransactions(dbTxns);

          if (page == 1) {
            emit(state.copyWith(
              transactions: txnList,
              isLoading: false,
              hasMore: page < totalPages,
              currentPage: page,
            ));
          } else {
            emit(state.copyWith(
              transactions: [...state.transactions, ...txnList],
              isLoading: false,
              hasMore: page < totalPages,
              currentPage: page,
            ));
          }
          return;
        }
      } catch (_) {
        // Fallback to local DB on error
      }
    }

    // Fallback or offline load
    await _loadFromLocal(page, filter);
  }

  Future<void> _loadFromLocal(int page, TransactionFilter? filter) async {
    try {
      final db = getIt<AppDatabase>();
      
      final query = db.select(db.transactionsTable).join([
        drift.leftOuterJoin(db.accountsTable, db.accountsTable.id.equalsExp(db.transactionsTable.accountId)),
        drift.leftOuterJoin(db.categoriesTable, db.categoriesTable.id.equalsExp(db.transactionsTable.categoryId)),
      ]);

      // Filter out pending deletes
      query.where(db.transactionsTable.syncStatus.isNotValue('pending_delete'));

      if (filter != null) {
        if (filter.accountId != null) {
          query.where(db.transactionsTable.accountId.equals(filter.accountId!));
        }
        if (filter.categoryId != null) {
          query.where(db.transactionsTable.categoryId.equals(filter.categoryId!));
        }
        if (filter.transactionType != null) {
          query.where(db.transactionsTable.transactionType.equals(filter.transactionType!));
        }
        if (filter.startDate != null) {
          query.where(db.transactionsTable.transactionDate.isLargerOrEqualValue(filter.startDate!));
        }
        if (filter.endDate != null) {
          query.where(db.transactionsTable.transactionDate.isSmallerOrEqualValue(filter.endDate!));
        }
        if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
          query.where(db.transactionsTable.description.like('%${filter.searchQuery}%'));
        }
      }

      query.orderBy([drift.OrderingTerm.desc(db.transactionsTable.transactionDate)]);
      query.limit(20, offset: (page - 1) * 20);

      final rows = await query.get();
      final txnList = rows.map((row) {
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

      if (page == 1) {
        emit(state.copyWith(
          transactions: txnList,
          isLoading: false,
          hasMore: txnList.length == 20,
          currentPage: page,
        ));
      } else {
        emit(state.copyWith(
          transactions: [...state.transactions, ...txnList],
          isLoading: false,
          hasMore: txnList.length == 20,
          currentPage: page,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load cached transactions',
      ));
    }
  }

  Future<void> createTransaction(CreateTransactionData data) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.post(ApiEndpoints.transactions, data: data.toJson());

        if (response.statusCode == 201 && response.data['success'] == true) {
          final txn = TransactionModel.fromJson(response.data['data']);
          
          final db = getIt<AppDatabase>();
          await db.into(db.transactionsTable).insert(
            TransactionsTableData(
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
              syncStatus: 'synced',
              syncedAt: DateTime.now().millisecondsSinceEpoch,
              createdAt: txn.createdAt ?? DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            mode: InsertMode.insertOrReplace,
          );

          emit(state.copyWith(
            transactions: [txn, ...state.transactions],
          ));
          return;
        }
      } catch (_) {
        // Fallback to offline insert on failure
      }
    }

    // Offline insert
    try {
      final tempId = 'offline-${const Uuid().v4()}';
      final userId = getIt.isRegistered<AuthCubit>()
          ? (getIt<AuthCubit>().state.user?.id ?? 'default_user_id')
          : 'default_user_id';

      final db = getIt<AppDatabase>();
      
      final acc = await (db.select(db.accountsTable)..where((t) => t.id.equals(data.accountId))).getSingleOrNull();
      final cat = await (db.select(db.categoriesTable)..where((t) => t.id.equals(data.categoryId))).getSingleOrNull();

      final dbTxn = TransactionsTableData(
        id: tempId,
        userId: userId,
        accountId: data.accountId,
        categoryId: data.categoryId,
        amount: data.amount,
        transactionType: data.transactionType,
        description: data.description,
        transactionDate: data.transactionDate,
        isRecurring: data.isRecurring,
        recurrenceRule: data.recurrenceRule,
        syncStatus: 'pending',
        syncedAt: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await db.into(db.transactionsTable).insert(dbTxn);

      final newModel = TransactionModel(
        id: tempId,
        userId: userId,
        accountId: data.accountId,
        categoryId: data.categoryId,
        amount: data.amount,
        transactionType: data.transactionType,
        description: data.description,
        transactionDate: data.transactionDate,
        isRecurring: data.isRecurring,
        recurrenceRule: data.recurrenceRule,
        accountName: acc?.accountName,
        accountIcon: acc?.icon,
        accountColor: acc?.color,
        categoryName: cat?.categoryName,
        categoryIcon: cat?.icon,
        categoryColor: cat?.color,
        syncStatus: 'pending',
        createdAt: DateTime.now(),
      );

      emit(state.copyWith(
        transactions: [newModel, ...state.transactions],
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to save transaction locally'));
    }
  }

  Future<void> updateTransaction(String id, UpdateTransactionData data) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.patch(
          ApiEndpoints.transaction(id),
          data: data.toJson(),
        );

        if (response.statusCode == 200 && response.data['success'] == true) {
          final updatedTxn = TransactionModel.fromJson(response.data['data']);
          
          final db = getIt<AppDatabase>();
          await db.into(db.transactionsTable).insert(
            TransactionsTableData(
              id: updatedTxn.id,
              userId: updatedTxn.userId,
              accountId: updatedTxn.accountId,
              categoryId: updatedTxn.categoryId,
              amount: updatedTxn.amount,
              transactionType: updatedTxn.transactionType,
              description: updatedTxn.description,
              transactionDate: updatedTxn.transactionDate,
              isRecurring: updatedTxn.isRecurring,
              recurrenceRule: updatedTxn.recurrenceRule,
              syncStatus: 'synced',
              syncedAt: DateTime.now().millisecondsSinceEpoch,
              createdAt: updatedTxn.createdAt ?? DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            mode: InsertMode.insertOrReplace,
          );

          final updated = state.transactions.map((t) => t.id == id ? updatedTxn : t).toList();
          emit(state.copyWith(transactions: updated));
          return;
        }
      } catch (_) {
        // Fallback to local update
      }
    }

    // Offline update
    try {
      final db = getIt<AppDatabase>();

      await (db.update(db.transactionsTable)..where((t) => t.id.equals(id))).write(
        TransactionsTableCompanion(
          accountId: data.accountId != null ? drift.Value(data.accountId!) : const drift.Value.absent(),
          categoryId: data.categoryId != null ? drift.Value(data.categoryId!) : const drift.Value.absent(),
          amount: data.amount != null ? drift.Value(data.amount!) : const drift.Value.absent(),
          transactionType: data.transactionType != null ? drift.Value(data.transactionType!) : const drift.Value.absent(),
          description: data.description != null ? drift.Value(data.description) : const drift.Value.absent(),
          transactionDate: data.transactionDate != null ? drift.Value(data.transactionDate!) : const drift.Value.absent(),
          isRecurring: data.isRecurring != null ? drift.Value(data.isRecurring!) : const drift.Value.absent(),
          recurrenceRule: data.recurrenceRule != null ? drift.Value(data.recurrenceRule) : const drift.Value.absent(),
          syncStatus: const drift.Value('pending'),
        ),
      );

      await loadTransactions(page: 1);
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update transaction locally'));
    }
  }

  Future<void> deleteTransaction(String id) async {
    final online = await _isOnline();

    if (online) {
      try {
        final response = await _dio.delete(ApiEndpoints.transaction(id));

        if (response.statusCode == 200 && response.data['success'] == true) {
          await getIt<TransactionsDao>().deleteTransaction(id);
          final updated = state.transactions.where((t) => t.id != id).toList();
          emit(state.copyWith(transactions: updated));
          return;
        }
      } catch (_) {
        // Fallback to local delete
      }
    }

    // Offline delete
    try {
      final db = getIt<AppDatabase>();
      if (id.startsWith('offline-')) {
        await getIt<TransactionsDao>().deleteTransaction(id);
      } else {
        await (db.update(db.transactionsTable)..where((t) => t.id.equals(id))).write(
          const TransactionsTableCompanion(
            syncStatus: drift.Value('pending_delete'),
          ),
        );
      }

      final updated = state.transactions.where((t) => t.id != id).toList();
      emit(state.copyWith(transactions: updated));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete transaction locally'));
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;
    await loadTransactions(page: state.currentPage + 1);
  }
}
