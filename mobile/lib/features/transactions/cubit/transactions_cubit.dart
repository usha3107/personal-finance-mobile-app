import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../models/transaction_model.dart';
import '../../../core/constants/api_endpoints.dart';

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

  TransactionsCubit({required Dio dio})
      : _dio = dio,
        super(const TransactionsState());

  Future<void> loadTransactions({int page = 1, TransactionFilter? filter}) async {
    emit(state.copyWith(isLoading: true, clearError: true));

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
      } else {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: response.data['message'] ?? 'Failed to load transactions',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load transactions',
      ));
    }
  }

  Future<void> createTransaction(CreateTransactionData data) async {
    try {
      final response = await _dio.post(ApiEndpoints.transactions, data: data.toJson());

      if (response.statusCode == 201 && response.data['success'] == true) {
        final txn = TransactionModel.fromJson(response.data['data']);
        emit(state.copyWith(
          transactions: [txn, ...state.transactions],
        ));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to create transaction'));
    }
  }

  Future<void> updateTransaction(String id, UpdateTransactionData data) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.transaction(id),
        data: data.toJson(),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final updatedTxn = TransactionModel.fromJson(response.data['data']);
        final updated = state.transactions.map((t) => t.id == id ? updatedTxn : t).toList();
        emit(state.copyWith(transactions: updated));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update transaction'));
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.transaction(id));

      if (response.statusCode == 200 && response.data['success'] == true) {
        final updated = state.transactions.where((t) => t.id != id).toList();
        emit(state.copyWith(transactions: updated));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to delete transaction'));
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;
    await loadTransactions(page: state.currentPage + 1);
  }
}
