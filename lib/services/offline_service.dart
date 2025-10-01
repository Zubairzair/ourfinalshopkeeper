// Offline service - بغیر internet کے کام کرنے کے لیے

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/audit_service.dart';
import '../services/notification_service.dart';

enum OfflineAction {
  create,
  update,
  delete,
  sync
}

class OfflineQueueItem {
  final String id;
  final OfflineAction action;
  final String entity;
  final String entityId;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final int retryCount;

  OfflineQueueItem({
    required this.id,
    required this.action,
    required this.entity,
    required this.entityId,
    required this.data,
    required this.timestamp,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action.toString(),
      'entity': entity,
      'entityId': entityId,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  factory OfflineQueueItem.fromJson(Map<String, dynamic> json) {
    return OfflineQueueItem(
      id: json['id'],
      action: OfflineAction.values.firstWhere(
        (a) => a.toString() == json['action']
      ),
      entity: json['entity'],
      entityId: json['entityId'],
      data: Map<String, dynamic>.from(json['data']),
      timestamp: DateTime.parse(json['timestamp']),
      retryCount: json['retryCount'] ?? 0,
    );
  }

  OfflineQueueItem copyWith({int? retryCount}) {
    return OfflineQueueItem(
      id: id,
      action: action,
      entity: entity,
      entityId: entityId,
      data: data,
      timestamp: timestamp,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}

class OfflineService extends ChangeNotifier {
  static final OfflineService _instance = OfflineService._internal();
  factory OfflineService() => _instance;
  OfflineService._internal();

  bool _isOnline = true;
  bool _isInitialized = false;
  List<OfflineQueueItem> _offlineQueue = [];
  final Connectivity _connectivity = Connectivity();
  
  // Settings
  bool _offlineModeEnabled = true;
  int _maxRetryAttempts = 3;
  int _queueSizeLimit = 1000;

  // Getters
  bool get isOnline => _isOnline;
  bool get isInitialized => _isInitialized;
  bool get offlineModeEnabled => _offlineModeEnabled;
  List<OfflineQueueItem> get offlineQueue => List.unmodifiable(_offlineQueue);
  int get pendingActionsCount => _offlineQueue.length;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _loadSettings();
      await _loadOfflineQueue();
      await _checkConnectivity();
      _setupConnectivityListener();
      
      _isInitialized = true;
      debugPrint('Offline service initialized');
      
      // Try to sync pending actions if online
      if (_isOnline) {
        _processPendingActions();
      }
    } catch (e) {
      debugPrint('Error initializing offline service: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _offlineModeEnabled = prefs.getBool('offline_mode_enabled') ?? true;
      _maxRetryAttempts = prefs.getInt('max_retry_attempts') ?? 3;
      _queueSizeLimit = prefs.getInt('queue_size_limit') ?? 1000;
    } catch (e) {
      debugPrint('Error loading offline settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('offline_mode_enabled', _offlineModeEnabled);
      await prefs.setInt('max_retry_attempts', _maxRetryAttempts);
      await prefs.setInt('queue_size_limit', _queueSizeLimit);
    } catch (e) {
      debugPrint('Error saving offline settings: $e');
    }
  }

  Future<void> _loadOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queueJson = prefs.getString('offline_queue');
      
      if (queueJson != null) {
        final List<dynamic> queueList = jsonDecode(queueJson);
        _offlineQueue = queueList
            .map((json) => OfflineQueueItem.fromJson(json))
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading offline queue: $e');
    }
  }

  Future<void> _saveOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queueJson = jsonEncode(
        _offlineQueue.map((item) => item.toJson()).toList()
      );
      await prefs.setString('offline_queue', queueJson);
    } catch (e) {
      debugPrint('Error saving offline queue: $e');
    }
  }

  Future<void> _checkConnectivity() async {
    try {
      final List<ConnectivityResult> connectivityResults = 
          await _connectivity.checkConnectivity();
      
      final wasOnline = _isOnline;
      _isOnline = connectivityResults.contains(ConnectivityResult.wifi) ||
                  connectivityResults.contains(ConnectivityResult.mobile) ||
                  connectivityResults.contains(ConnectivityResult.ethernet);
      
      if (wasOnline != _isOnline) {
        _onConnectivityChanged();
      }
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      _isOnline = false;
    }
  }

  void _setupConnectivityListener() {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final wasOnline = _isOnline;
      _isOnline = results.contains(ConnectivityResult.wifi) ||
                  results.contains(ConnectivityResult.mobile) ||
                  results.contains(ConnectivityResult.ethernet);
      
      if (wasOnline != _isOnline) {
        _onConnectivityChanged();
      }
    });
  }

  void _onConnectivityChanged() {
    debugPrint('Connectivity changed: ${_isOnline ? 'Online' : 'Offline'}');
    notifyListeners();
    
    if (_isOnline) {
      _onGoOnline();
    } else {
      _onGoOffline();
    }
  }

  void _onGoOnline() {
    debugPrint('Device went online - processing pending actions');
    
    NotificationService().sendSystemNotification(
      title: 'Back Online',
      message: 'Processing ${_offlineQueue.length} pending actions...',
    );
    
    _processPendingActions();
  }

  void _onGoOffline() {
    debugPrint('Device went offline - enabling offline mode');
    
    NotificationService().sendSystemNotification(
      title: 'Working Offline',
      message: 'Your actions will be synced when connection is restored',
    );
  }

  // Queue offline action
  Future<void> queueAction({
    required OfflineAction action,
    required String entity,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    if (!_offlineModeEnabled) return;

    try {
      // Check queue size limit
      if (_offlineQueue.length >= _queueSizeLimit) {
        // Remove oldest items
        final itemsToRemove = _offlineQueue.length - _queueSizeLimit + 1;
        _offlineQueue.removeRange(0, itemsToRemove);
      }

      final queueItem = OfflineQueueItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        action: action,
        entity: entity,
        entityId: entityId,
        data: data,
        timestamp: DateTime.now(),
      );

      _offlineQueue.add(queueItem);
      await _saveOfflineQueue();
      
      debugPrint('Queued offline action: ${action.toString()} for $entity $entityId');
      notifyListeners();
      
      // Log the offline action
      await AuditService().logAction(
        action: 'queue_offline_action',
        entity: 'offline_queue',
        entityId: queueItem.id,
        newData: queueItem.toJson(),
      );
      
      // If online, try to process immediately
      if (_isOnline) {
        _processPendingActions();
      }
    } catch (e) {
      debugPrint('Error queuing offline action: $e');
    }
  }

  // Process pending actions when online
  Future<void> _processPendingActions() async {
    if (!_isOnline || _offlineQueue.isEmpty) return;

    debugPrint('Processing ${_offlineQueue.length} pending offline actions...');
    
    final List<OfflineQueueItem> itemsToProcess = List.from(_offlineQueue);
    int successCount = 0;
    int failureCount = 0;
    
    for (int i = 0; i < itemsToProcess.length; i++) {
      final item = itemsToProcess[i];
      
      try {
        final success = await _processQueueItem(item);
        
        if (success) {
          _offlineQueue.removeWhere((qItem) => qItem.id == item.id);
          successCount++;
        } else {
          // Increment retry count
          final retryItem = item.copyWith(retryCount: item.retryCount + 1);
          
          if (retryItem.retryCount >= _maxRetryAttempts) {
            // Max retries reached, remove from queue
            _offlineQueue.removeWhere((qItem) => qItem.id == item.id);
            failureCount++;
            debugPrint('Max retries reached for item ${item.id}, removing from queue');
          } else {
            // Update retry count in queue
            final index = _offlineQueue.indexWhere((qItem) => qItem.id == item.id);
            if (index != -1) {
              _offlineQueue[index] = retryItem;
            }
          }
        }
      } catch (e) {
        debugPrint('Error processing queue item ${item.id}: $e');
        failureCount++;
      }
      
      // Add small delay between processing items
      if (i < itemsToProcess.length - 1) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    
    await _saveOfflineQueue();
    notifyListeners();
    
    // Send notification about sync results
    if (successCount > 0 || failureCount > 0) {
      NotificationService().sendSystemNotification(
        title: 'Sync Complete',
        message: 'Synced: $successCount, Failed: $failureCount actions',
      );
      
      await AuditService().logAction(
        action: 'process_offline_queue',
        entity: 'offline_sync',
        entityId: DateTime.now().millisecondsSinceEpoch.toString(),
        newData: {
          'successCount': successCount,
          'failureCount': failureCount,
          'remainingInQueue': _offlineQueue.length,
        },
      );
    }
    
    debugPrint('Offline sync completed: $successCount success, $failureCount failed');
  }

  Future<bool> _processQueueItem(OfflineQueueItem item) async {
    try {
      // In a real implementation, you would dispatch to appropriate services
      // based on item.entity and item.action
      
      switch (item.entity) {
        case 'invoice':
          return await _processInvoiceAction(item);
        case 'product':
          return await _processProductAction(item);
        case 'expense':
          return await _processExpenseAction(item);
        case 'party':
          return await _processPartyAction(item);
        default:
          debugPrint('Unknown entity type: ${item.entity}');
          return false;
      }
    } catch (e) {
      debugPrint('Error processing queue item: $e');
      return false;
    }
  }

  Future<bool> _processInvoiceAction(OfflineQueueItem item) async {
    // Simulate invoice processing
    await Future.delayed(const Duration(milliseconds: 300));
    debugPrint('Processed invoice action: ${item.action} for ${item.entityId}');
    return true;
  }

  Future<bool> _processProductAction(OfflineQueueItem item) async {
    // Simulate product processing
    await Future.delayed(const Duration(milliseconds: 200));
    debugPrint('Processed product action: ${item.action} for ${item.entityId}');
    return true;
  }

  Future<bool> _processExpenseAction(OfflineQueueItem item) async {
    // Simulate expense processing
    await Future.delayed(const Duration(milliseconds: 250));
    debugPrint('Processed expense action: ${item.action} for ${item.entityId}');
    return true;
  }

  Future<bool> _processPartyAction(OfflineQueueItem item) async {
    // Simulate party processing
    await Future.delayed(const Duration(milliseconds: 150));
    debugPrint('Processed party action: ${item.action} for ${item.entityId}');
    return true;
  }

  // Manual sync trigger
  Future<void> forceSyncPendingActions() async {
    if (_offlineQueue.isEmpty) {
      NotificationService().sendSystemNotification(
        title: 'No Pending Actions',
        message: 'All data is already synced',
      );
      return;
    }

    if (!_isOnline) {
      NotificationService().sendSystemNotification(
        title: 'No Internet Connection',
        message: 'Please connect to internet to sync pending actions',
      );
      return;
    }

    await _processPendingActions();
  }

  // Clear all pending actions
  Future<void> clearPendingActions() async {
    _offlineQueue.clear();
    await _saveOfflineQueue();
    notifyListeners();
    
    await AuditService().logAction(
      action: 'clear_offline_queue',
      entity: 'offline_queue',
      entityId: 'all',
      newData: {'clearTime': DateTime.now().toIso8601String()},
    );
    
    debugPrint('Cleared all pending offline actions');
  }

  // Remove specific pending action
  Future<void> removePendingAction(String itemId) async {
    _offlineQueue.removeWhere((item) => item.id == itemId);
    await _saveOfflineQueue();
    notifyListeners();
    
    debugPrint('Removed pending action: $itemId');
  }

  // Settings management
  Future<void> setOfflineModeEnabled(bool enabled) async {
    _offlineModeEnabled = enabled;
    await _saveSettings();
    notifyListeners();
    
    debugPrint('Offline mode ${enabled ? 'enabled' : 'disabled'}');
  }

  Future<void> setMaxRetryAttempts(int attempts) async {
    _maxRetryAttempts = attempts;
    await _saveSettings();
    
    debugPrint('Max retry attempts set to: $attempts');
  }

  Future<void> setQueueSizeLimit(int limit) async {
    _queueSizeLimit = limit;
    await _saveSettings();
    
    debugPrint('Queue size limit set to: $limit');
  }

  // Statistics and monitoring
  Map<String, dynamic> getOfflineStatistics() {
    final Map<String, int> actionCounts = {};
    final Map<String, int> entityCounts = {};
    
    for (final item in _offlineQueue) {
      actionCounts[item.action.toString()] = 
          (actionCounts[item.action.toString()] ?? 0) + 1;
      entityCounts[item.entity] = (entityCounts[item.entity] ?? 0) + 1;
    }
    
    return {
      'isOnline': _isOnline,
      'offlineModeEnabled': _offlineModeEnabled,
      'totalPendingActions': _offlineQueue.length,
      'actionBreakdown': actionCounts,
      'entityBreakdown': entityCounts,
      'maxRetryAttempts': _maxRetryAttempts,
      'queueSizeLimit': _queueSizeLimit,
      'oldestPendingAction': _offlineQueue.isEmpty 
          ? null 
          : _offlineQueue.first.timestamp.toIso8601String(),
    };
  }

  List<OfflineQueueItem> getPendingActionsByEntity(String entity) {
    return _offlineQueue.where((item) => item.entity == entity).toList();
  }

  List<OfflineQueueItem> getPendingActionsByAction(OfflineAction action) {
    return _offlineQueue.where((item) => item.action == action).toList();
  }

  // Check if specific item is pending
  bool isActionPending(String entity, String entityId) {
    return _offlineQueue.any(
      (item) => item.entity == entity && item.entityId == entityId
    );
  }

  // Clear all pending actions
  Future<void> clearPendingActions() async {
    final count = _offlineQueue.length;
    _offlineQueue.clear();
    await _saveOfflineQueue();
    
    await AuditService().logAction(
      action: 'clear_offline_queue',
      entity: 'offline_service',
      entityId: 'clear_all',
      newData: {'clearedCount': count, 'timestamp': DateTime.now().toIso8601String()},
    );
    
    notifyListeners();
  }

  // Export offline queue for debugging
  String exportOfflineQueue() {
    final exportData = {
      'exportTime': DateTime.now().toIso8601String(),
      'queueSize': _offlineQueue.length,
      'queue': _offlineQueue.map((item) => item.toJson()).toList(),
      'statistics': getOfflineStatistics(),
    };
    
    return jsonEncode(exportData);
  }

  // Health check
  bool get isHealthy {
    return _isInitialized && 
           _offlineQueue.length < _queueSizeLimit * 0.9 && // Not near limit
           !_offlineQueue.any((item) => item.retryCount >= _maxRetryAttempts);
  }

  Future<void> performHealthCheck() async {
    final stats = getOfflineStatistics();
    
    await AuditService().logAction(
      action: 'health_check',
      entity: 'offline_service',
      entityId: 'health_check',
      newData: {
        ...stats,
        'isHealthy': isHealthy,
        'checkTime': DateTime.now().toIso8601String(),
      },
    );
    
    if (!isHealthy) {
      debugPrint('Offline service health check failed');
      NotificationService().sendSystemNotification(
        title: 'Offline Service Warning',
        message: 'Please check your offline queue - may need attention',
        isImportant: true,
      );
    }
  }
}