import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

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
      if (hasConnection && _pendingCount > 0) {
        syncNow();
      }
    });
  }

  Future<void> syncNow() async {
    if (_currentStatus == SyncStatus.syncing) return;

    _currentStatus = SyncStatus.syncing;
    _syncStatusController.add(SyncStatus.syncing);

    try {
      // In a real implementation, this would:
      // 1. Query local DB for pending items
      // 2. Send each to the backend API
      // 3. Update sync status in local DB
      // 4. Handle conflicts

      await Future.delayed(const Duration(seconds: 1));
      _pendingCount = 0;
      _lastSyncedAt = DateTime.now();
      _currentStatus = SyncStatus.idle;
      _syncStatusController.add(SyncStatus.idle);
    } catch (e) {
      _currentStatus = SyncStatus.error;
      _syncStatusController.add(SyncStatus.error);
    }
  }

  void addPendingItem() {
    _pendingCount++;
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncStatusController.close();
  }
}
