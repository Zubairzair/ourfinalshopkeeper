// Cloud sync service - Google Drive integration اور multi-device sync

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../services/notification_service.dart';
import '../services/audit_service.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  error,
  offline
}

class CloudSyncService extends ChangeNotifier {
  static final CloudSyncService _instance = CloudSyncService._internal();
  factory CloudSyncService() => _instance;
  CloudSyncService._internal();

  SyncStatus _syncStatus = SyncStatus.idle;
  DateTime? _lastSyncTime;
  bool _autoSyncEnabled = true;
  bool _wifiOnlySync = true;
  String? _googleDriveAccountEmail;
  bool _isInitialized = false;
  String? _lastError;

  // Getters
  SyncStatus get syncStatus => _syncStatus;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get autoSyncEnabled => _autoSyncEnabled;
  bool get wifiOnlySync => _wifiOnlySync;
  String? get googleDriveAccountEmail => _googleDriveAccountEmail;
  bool get isInitialized => _isInitialized;
  String? get lastError => _lastError;
  bool get isConnected => _googleDriveAccountEmail != null;

  Future<void> initialize() async {
    try {
      await _loadSettings();
      _isInitialized = true;
      debugPrint('Cloud sync service initialized');
      
      // Start auto-sync if enabled
      if (_autoSyncEnabled) {
        _startAutoSync();
      }
    } catch (e) {
      debugPrint('Error initializing cloud sync service: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _autoSyncEnabled = prefs.getBool('auto_sync_enabled') ?? true;
      _wifiOnlySync = prefs.getBool('wifi_only_sync') ?? true;
      _googleDriveAccountEmail = prefs.getString('google_drive_account');
      
      final lastSyncString = prefs.getString('last_sync_time');
      if (lastSyncString != null) {
        _lastSyncTime = DateTime.parse(lastSyncString);
      }
    } catch (e) {
      debugPrint('Error loading cloud sync settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setBool('auto_sync_enabled', _autoSyncEnabled);
      await prefs.setBool('wifi_only_sync', _wifiOnlySync);
      
      if (_googleDriveAccountEmail != null) {
        await prefs.setString('google_drive_account', _googleDriveAccountEmail!);
      }
      
      if (_lastSyncTime != null) {
        await prefs.setString('last_sync_time', _lastSyncTime!.toIso8601String());
      }
    } catch (e) {
      debugPrint('Error saving cloud sync settings: $e');
    }
  }

  // Google Drive Authentication (Simulated)
  Future<bool> authenticateWithGoogleDrive(String email) async {
    try {
      _setSyncStatus(SyncStatus.syncing);
      
      // Simulate authentication process
      await Future.delayed(const Duration(seconds: 2));
      
      // In real implementation, use google_sign_in package
      _googleDriveAccountEmail = email;
      await _saveSettings();
      
      await AuditService().logAction(
        action: 'authenticate',
        entity: 'google_drive',
        entityId: email,
        newData: {'email': email, 'timestamp': DateTime.now().toIso8601String()},
      );
      
      _setSyncStatus(SyncStatus.success);
      
      await NotificationService().sendSystemNotification(
        title: 'Google Drive Connected',
        message: 'Successfully connected to $email',
      );
      
      return true;
    } catch (e) {
      _lastError = 'Authentication failed: $e';
      _setSyncStatus(SyncStatus.error);
      debugPrint('Google Drive authentication error: $e');
      return false;
    }
  }

  Future<void> disconnectGoogleDrive() async {
    try {
      if (_googleDriveAccountEmail != null) {
        await AuditService().logAction(
          action: 'disconnect',
          entity: 'google_drive',
          entityId: _googleDriveAccountEmail!,
          oldData: {'email': _googleDriveAccountEmail},
        );
      }
      
      _googleDriveAccountEmail = null;
      await _saveSettings();
      
      await NotificationService().sendSystemNotification(
        title: 'Google Drive Disconnected',
        message: 'Account has been disconnected successfully',
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error disconnecting Google Drive: $e');
    }
  }

  // Manual Sync
  Future<bool> performManualSync() async {
    if (!isConnected) {
      _lastError = 'No Google Drive account connected';
      return false;
    }

    try {
      _setSyncStatus(SyncStatus.syncing);
      _lastError = null;
      
      // Check network connectivity
      if (!await _hasInternetConnection()) {
        _setSyncStatus(SyncStatus.offline);
        _lastError = 'No internet connection';
        return false;
      }

      // Check WiFi requirement
      if (_wifiOnlySync && !await _isOnWiFi()) {
        _lastError = 'WiFi required for sync';
        _setSyncStatus(SyncStatus.error);
        return false;
      }

      // Perform backup
      final backupSuccess = await _backupToGoogleDrive();
      if (!backupSuccess) {
        _setSyncStatus(SyncStatus.error);
        return false;
      }

      // Perform restore (sync down)
      final restoreSuccess = await _restoreFromGoogleDrive();
      if (!restoreSuccess) {
        _setSyncStatus(SyncStatus.error);
        return false;
      }

      _lastSyncTime = DateTime.now();
      await _saveSettings();
      
      _setSyncStatus(SyncStatus.success);
      
      await NotificationService().sendBackupNotification(
        isSuccess: true,
        message: 'Data synced successfully with Google Drive',
      );

      await AuditService().logAction(
        action: 'sync',
        entity: 'google_drive',
        entityId: _googleDriveAccountEmail!,
        newData: {
          'syncTime': _lastSyncTime!.toIso8601String(),
          'type': 'manual_sync'
        },
      );

      return true;
    } catch (e) {
      _lastError = 'Sync failed: $e';
      _setSyncStatus(SyncStatus.error);
      
      await NotificationService().sendBackupNotification(
        isSuccess: false,
        message: 'Sync failed: $e',
      );
      
      debugPrint('Manual sync error: $e');
      return false;
    }
  }

  // Auto Sync functionality
  void _startAutoSync() {
    if (!_autoSyncEnabled || !isConnected) return;

    // Schedule periodic sync (every 6 hours)
    Future.delayed(const Duration(hours: 6), () {
      if (_autoSyncEnabled && isConnected) {
        performAutoSync();
        _startAutoSync(); // Reschedule
      }
    });
  }

  Future<void> performAutoSync() async {
    if (!_autoSyncEnabled || !isConnected) return;

    try {
      // Check if enough time has passed since last sync (minimum 1 hour)
      if (_lastSyncTime != null) {
        final timeDifference = DateTime.now().difference(_lastSyncTime!);
        if (timeDifference.inHours < 1) {
          return;
        }
      }

      await performManualSync();
      
      await AuditService().logAction(
        action: 'sync',
        entity: 'google_drive',
        entityId: _googleDriveAccountEmail!,
        newData: {
          'syncTime': DateTime.now().toIso8601String(),
          'type': 'auto_sync'
        },
      );
    } catch (e) {
      debugPrint('Auto sync error: $e');
    }
  }

  // Backup to Google Drive (Simulated)
  Future<bool> _backupToGoogleDrive() async {
    try {
      // Get all app data
      final appData = await _collectAppData();
      
      // Create backup file
      final backupData = {
        'version': '1.0',
        'timestamp': DateTime.now().toIso8601String(),
        'appData': appData,
      };

      // Simulate upload to Google Drive
      await Future.delayed(const Duration(seconds: 3));
      
      // In real implementation, use Google Drive API
      debugPrint('Data backed up to Google Drive successfully');
      return true;
    } catch (e) {
      debugPrint('Backup to Google Drive failed: $e');
      return false;
    }
  }

  // Restore from Google Drive (Simulated)
  Future<bool> _restoreFromGoogleDrive() async {
    try {
      // Simulate download from Google Drive
      await Future.delayed(const Duration(seconds: 2));
      
      // In real implementation, download and restore data
      debugPrint('Data restored from Google Drive successfully');
      return true;
    } catch (e) {
      debugPrint('Restore from Google Drive failed: $e');
      return false;
    }
  }

  // Collect all app data for backup
  Future<Map<String, dynamic>> _collectAppData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allKeys = prefs.getKeys();
      final Map<String, dynamic> appData = {};

      for (final key in allKeys) {
        final value = prefs.get(key);
        if (value != null) {
          appData[key] = value;
        }
      }

      return appData;
    } catch (e) {
      debugPrint('Error collecting app data: $e');
      return {};
    }
  }

  // Network connectivity checks (Simulated)
  Future<bool> _hasInternetConnection() async {
    try {
      // In real implementation, use connectivity_plus package
      await Future.delayed(const Duration(milliseconds: 500));
      return true; // Simulated
    } catch (e) {
      return false;
    }
  }

  Future<bool> _isOnWiFi() async {
    try {
      // In real implementation, check connection type
      return true; // Simulated
    } catch (e) {
      return false;
    }
  }

  // Settings management
  Future<void> setAutoSyncEnabled(bool enabled) async {
    _autoSyncEnabled = enabled;
    await _saveSettings();
    
    if (enabled && isConnected) {
      _startAutoSync();
    }
    
    notifyListeners();
  }

  Future<void> setWifiOnlySync(bool wifiOnly) async {
    _wifiOnlySync = wifiOnly;
    await _saveSettings();
    notifyListeners();
  }

  void _setSyncStatus(SyncStatus status) {
    _syncStatus = status;
    notifyListeners();
  }

  // Export backup file manually
  Future<String?> createManualBackup() async {
    try {
      final appData = await _collectAppData();
      final backupData = {
        'version': '1.0',
        'timestamp': DateTime.now().toIso8601String(),
        'appData': appData,
      };

      final directory = await getApplicationDocumentsDirectory();
      final backupFile = File('${directory.path}/hisaab_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      
      await backupFile.writeAsString(jsonEncode(backupData));
      
      await AuditService().logAction(
        action: 'create_backup',
        entity: 'local_file',
        entityId: backupFile.path,
        newData: {'filePath': backupFile.path},
      );

      return backupFile.path;
    } catch (e) {
      debugPrint('Error creating manual backup: $e');
      return null;
    }
  }

  // Import backup file
  Future<bool> restoreFromBackupFile(String filePath) async {
    try {
      final backupFile = File(filePath);
      if (!await backupFile.exists()) {
        _lastError = 'Backup file not found';
        return false;
      }

      final backupContent = await backupFile.readAsString();
      final backupData = jsonDecode(backupContent);
      
      if (backupData['appData'] == null) {
        _lastError = 'Invalid backup file format';
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      final appData = backupData['appData'] as Map<String, dynamic>;
      
      // Clear existing data
      await prefs.clear();
      
      // Restore data
      for (final entry in appData.entries) {
        final value = entry.value;
        if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is List<String>) {
          await prefs.setStringList(entry.key, value);
        }
      }

      await AuditService().logAction(
        action: 'restore_backup',
        entity: 'local_file',
        entityId: filePath,
        newData: {
          'filePath': filePath,
          'restoreTime': DateTime.now().toIso8601String(),
        },
      );

      await NotificationService().sendSystemNotification(
        title: 'Backup Restored',
        message: 'Data has been successfully restored from backup',
        isImportant: true,
      );

      return true;
    } catch (e) {
      _lastError = 'Restore failed: $e';
      debugPrint('Error restoring from backup file: $e');
      return false;
    }
  }

  // Get sync statistics
  Map<String, dynamic> getSyncStatistics() {
    return {
      'isConnected': isConnected,
      'connectedAccount': _googleDriveAccountEmail,
      'lastSyncTime': _lastSyncTime?.toIso8601String(),
      'autoSyncEnabled': _autoSyncEnabled,
      'wifiOnlySync': _wifiOnlySync,
      'syncStatus': _syncStatus.toString(),
      'lastError': _lastError,
    };
  }

  // Get device sync info
  Future<Map<String, dynamic>> getDeviceSyncInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceId = prefs.getString('device_id') ?? 'unknown';
    
    return {
      'deviceId': deviceId,
      'lastSyncTime': _lastSyncTime?.toIso8601String(),
      'deviceName': 'Mobile Device', // In real app, get actual device name
      'appVersion': '3.0.0',
      'syncEnabled': _autoSyncEnabled,
    };
  }

  // Force sync conflict resolution
  Future<bool> resolveSyncConflict({required bool useLocalData}) async {
    try {
      if (useLocalData) {
        // Push local data to cloud
        return await _backupToGoogleDrive();
      } else {
        // Pull cloud data locally
        return await _restoreFromGoogleDrive();
      }
    } catch (e) {
      debugPrint('Error resolving sync conflict: $e');
      return false;
    }
  }

  // Manual backup creation
  Future<String?> createManualBackup() async {
    try {
      _setSyncStatus(SyncStatus.syncing);
      
      final backupPath = await _createLocalBackup();
      if (backupPath != null && isConnected) {
        final uploadSuccess = await _uploadBackupToGoogleDrive(backupPath);
        if (uploadSuccess) {
          _setSyncStatus(SyncStatus.success);
          return backupPath;
        }
      }
      
      _setSyncStatus(SyncStatus.error);
      return null;
    } catch (e) {
      _lastError = 'Backup creation failed: $e';
      _setSyncStatus(SyncStatus.error);
      debugPrint('Manual backup error: $e');
      return null;
    }
  }
}