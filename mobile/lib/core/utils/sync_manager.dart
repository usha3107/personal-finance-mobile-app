import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import '../database/daos/transactions_dao.dart';
import '../constants/api_endpoints.dart';
import '../di/injection.dart';

enum SyncStatus { idle, syncing, error }

class SyncManager {
  final Connectivity _connectivity = Connectivity();
  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  SyncStatus _currentStatus = SyncStatus.idle;
  int _pendingCount = 0;
  DateTime? _lastSyncedAt;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;
  int get pendingCount => _pendingCount;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  SyncManager() {
    _init();
  }

  void _init() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        _updatePendingCount().then((_) {
          if (_pendingCount > 0) {
            syncNow();
          }
        });
      }
    });
    _updatePendingCount();
  }

  Future<void> _updatePendingCount() async {
    try {
      final txnsDao = getIt<TransactionsDao>();
      final txns = await txnsDao.getPendingTransactions();
      final db = getIt<AppDatabase>();
      final pendingDeletes = await (db.select(db.transactionsTable)
            ..where((t) => t.syncStatus.equals('pending_delete')))
          .get();
      _pendingCount = txns.length + pendingDeletes.length;
    } catch (_) {}
  }

  void addPendingItem() {
    _pendingCount++;
  }

  Future<void> syncNow() async {
    if (_currentStatus == SyncStatus.syncing) return;

    _currentStatus = SyncStatus.syncing;
    _syncStatusController.add(SyncStatus.syncing);

    try {
      final dio = getIt<Dio>();
      final txnsDao = getIt<TransactionsDao>();
      final db = getIt<AppDatabase>();

      // 1. Handle pending deletions
      final pendingDeletes = await (db.select(db.transactionsTable)
            ..where((t) => t.syncStatus.equals('pending_delete')))
          .get();
      for (final txn in pendingDeletes) {
        try {
          await dio.delete(ApiEndpoints.transaction(txn.id));
          await txnsDao.deleteTransaction(txn.id);
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) {
            await txnsDao.deleteTransaction(txn.id);
          } else {
            rethrow;
          }
        }
      }

      // 2. Handle pending creations / updates
      final pendingTxns = await txnsDao.getPendingTransactions();
      for (final txn in pendingTxns) {
        final isCreate = txn.id.startsWith('offline-');

        if (isCreate) {
          final response = await dio.post(ApiEndpoints.transactions, data: {
            'account_id': txn.accountId,
            'category_id': txn.categoryId,
            'amount': txn.amount,
            'transaction_type': txn.transactionType,
            'description': txn.description,
            'transaction_date': txn.transactionDate.toIso8601String(),
            'is_recurring': txn.isRecurring,
            'recurrence_rule': txn.recurrenceRule,
          });

          if (response.statusCode == 201 && response.data['success'] == true) {
            final serverTxn = response.data['data'];
            await txnsDao.deleteTransaction(txn.id);
            
            final double amountVal = (serverTxn['amount'] as num).toDouble();
            final serverTxnData = TransactionsTableData(
              id: serverTxn['id'] as String,
              userId: serverTxn['user_id'] as String,
              accountId: serverTxn['account_id'] as String,
              categoryId: serverTxn['category_id'] as String,
              amount: amountVal,
              transactionType: serverTxn['transaction_type'] as String,
              description: serverTxn['description'] as String?,
              transactionDate: DateTime.parse(serverTxn['transaction_date'] as String),
              isRecurring: serverTxn['is_recurring'] as bool? ?? false,
              recurrenceRule: serverTxn['recurrence_rule'] as String?,
              syncStatus: 'synced',
              syncedAt: DateTime.now().millisecondsSinceEpoch,
              createdAt: DateTime.parse(serverTxn['created_at'] as String),
              updatedAt: DateTime.parse(serverTxn['updated_at'] as String),
            );
            await db.into(db.transactionsTable).insert(serverTxnData);
          }
        } else {
          final response = await dio.patch(ApiEndpoints.transaction(txn.id), data: {
            'account_id': txn.accountId,
            'category_id': txn.categoryId,
            'amount': txn.amount,
            'transaction_type': txn.transactionType,
            'description': txn.description,
            'transaction_date': txn.transactionDate.toIso8601String(),
            'is_recurring': txn.isRecurring,
            'recurrence_rule': txn.recurrenceRule,
          });

          if (response.statusCode == 200 && response.data['success'] == true) {
            await (db.update(db.transactionsTable)..where((t) => t.id.equals(txn.id))).write(
              TransactionsTableCompanion(
                syncStatus: const Value('synced'),
                syncedAt: Value(DateTime.now().millisecondsSinceEpoch),
              ),
            );
          }
        }
      }

      await _updatePendingCount();
      _lastSyncedAt = DateTime.now();
      _currentStatus = SyncStatus.idle;
      _syncStatusController.add(SyncStatus.idle);
    } catch (e) {
      _currentStatus = SyncStatus.error;
      _syncStatusController.add(SyncStatus.error);
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncStatusController.close();
  }
}
