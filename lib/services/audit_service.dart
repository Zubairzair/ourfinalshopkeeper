// Audit service - تمام تبدیلیوں کا ریکارڈ اور tracking

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_models.dart';
import '../services/user_management_service.dart';

class AuditService {
  static final AuditService _instance = AuditService._internal();
  factory AuditService() => _instance;
  AuditService._internal();

  List<AuditTrailEntry> _auditTrail = [];
  final int _maxEntries = 10000; // Maximum entries to keep

  List<AuditTrailEntry> get auditTrail => _auditTrail;

  Future<void> initialize() async {
    await _loadFromLocal();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final auditJson = prefs.getString('audit_trail');
      
      if (auditJson != null) {
        final List<dynamic> auditList = jsonDecode(auditJson);
        _auditTrail = auditList.map((json) => AuditTrailEntry.fromJson(json)).toList();
        
        // Keep only recent entries to prevent excessive storage
        if (_auditTrail.length > _maxEntries) {
          _auditTrail = _auditTrail.take(_maxEntries).toList();
          await _saveToLocal();
        }
      }
    } catch (e) {
      debugPrint('Error loading audit trail: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('audit_trail', jsonEncode(_auditTrail.map((e) => e.toJson()).toList()));
    } catch (e) {
      debugPrint('Error saving audit trail: $e');
    }
  }

  Future<void> logAction({
    required String action,
    required String entity,
    required String entityId,
    Map<String, dynamic>? oldData,
    Map<String, dynamic>? newData,
  }) async {
    try {
      final currentUser = UserManagementService().currentUser;
      if (currentUser == null) {
        debugPrint('Cannot log audit trail: No current user');
        return;
      }

      final entry = AuditTrailEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: currentUser.id,
        userName: currentUser.name,
        action: action,
        entity: entity,
        entityId: entityId,
        oldData: oldData,
        newData: newData,
        timestamp: DateTime.now(),
        deviceInfo: await _getDeviceInfo(),
        ipAddress: await _getIpAddress(),
      );

      _auditTrail.insert(0, entry); // Add at the beginning for chronological order
      
      // Keep only maximum entries
      if (_auditTrail.length > _maxEntries) {
        _auditTrail = _auditTrail.take(_maxEntries).toList();
      }

      await _saveToLocal();
      debugPrint('Audit trail logged: ${action} ${entity} ${entityId}');
    } catch (e) {
      debugPrint('Error logging audit trail: $e');
    }
  }

  Future<String?> _getDeviceInfo() async {
    // In a real implementation, you would use device_info_plus package
    // For now, return a placeholder
    return 'Mobile Device';
  }

  Future<String?> _getIpAddress() async {
    // In a real implementation, you would get the actual IP address
    // For now, return a placeholder
    return '192.168.1.1';
  }

  // Get audit trail for specific entity
  List<AuditTrailEntry> getAuditTrailForEntity(String entity, String entityId) {
    return _auditTrail
        .where((entry) => entry.entity == entity && entry.entityId == entityId)
        .toList();
  }

  // Get audit trail for specific user
  List<AuditTrailEntry> getAuditTrailForUser(String userId) {
    return _auditTrail
        .where((entry) => entry.userId == userId)
        .toList();
  }

  // Get audit trail for specific time period
  List<AuditTrailEntry> getAuditTrailForPeriod(DateTime startDate, DateTime endDate) {
    return _auditTrail
        .where((entry) => 
            entry.timestamp.isAfter(startDate) && 
            entry.timestamp.isBefore(endDate)
        )
        .toList();
  }

  // Get audit trail for specific action
  List<AuditTrailEntry> getAuditTrailForAction(String action) {
    return _auditTrail
        .where((entry) => entry.action == action)
        .toList();
  }

  // Get summary statistics
  Map<String, int> getActionSummary() {
    final Map<String, int> summary = {};
    
    for (final entry in _auditTrail) {
      summary[entry.action] = (summary[entry.action] ?? 0) + 1;
    }
    
    return summary;
  }

  Map<String, int> getEntitySummary() {
    final Map<String, int> summary = {};
    
    for (final entry in _auditTrail) {
      summary[entry.entity] = (summary[entry.entity] ?? 0) + 1;
    }
    
    return summary;
  }

  Map<String, int> getUserActivitySummary() {
    final Map<String, int> summary = {};
    
    for (final entry in _auditTrail) {
      summary[entry.userName] = (summary[entry.userName] ?? 0) + 1;
    }
    
    return summary;
  }

  // Get recent activities
  List<AuditTrailEntry> getRecentActivities(int limit) {
    return _auditTrail.take(limit).toList();
  }

  // Search audit trail
  List<AuditTrailEntry> searchAuditTrail(String query) {
    if (query.isEmpty) return _auditTrail;

    return _auditTrail.where((entry) {
      return entry.userName.toLowerCase().contains(query.toLowerCase()) ||
             entry.action.toLowerCase().contains(query.toLowerCase()) ||
             entry.entity.toLowerCase().contains(query.toLowerCase()) ||
             entry.entityId.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Get activities by date
  Map<String, List<AuditTrailEntry>> getActivitiesByDate() {
    final Map<String, List<AuditTrailEntry>> activities = {};
    
    for (final entry in _auditTrail) {
      final dateKey = entry.timestamp.toIso8601String().split('T')[0];
      activities[dateKey] = activities[dateKey] ?? [];
      activities[dateKey]!.add(entry);
    }
    
    return activities;
  }

  // Clear old audit trail entries
  Future<void> clearOldEntries(int daysToKeep) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
    _auditTrail.removeWhere((entry) => entry.timestamp.isBefore(cutoffDate));
    await _saveToLocal();
    debugPrint('Cleared audit trail entries older than $daysToKeep days');
  }

  // Export audit trail
  String exportAuditTrail({DateTime? startDate, DateTime? endDate}) {
    List<AuditTrailEntry> entriesToExport = _auditTrail;
    
    if (startDate != null && endDate != null) {
      entriesToExport = getAuditTrailForPeriod(startDate, endDate);
    }
    
    final List<Map<String, dynamic>> exportData = 
        entriesToExport.map((entry) => entry.toJson()).toList();
    
    return jsonEncode({
      'exportDate': DateTime.now().toIso8601String(),
      'totalEntries': exportData.length,
      'auditTrail': exportData,
    });
  }

  // Get detailed change information
  String getChangeDescription(AuditTrailEntry entry) {
    switch (entry.action) {
      case 'create':
        return '${entry.userName} created ${entry.entity} ${entry.entityId}';
      case 'update':
        return '${entry.userName} updated ${entry.entity} ${entry.entityId}';
      case 'delete':
        return '${entry.userName} deleted ${entry.entity} ${entry.entityId}';
      case 'login':
        return '${entry.userName} logged in';
      case 'logout':
        return '${entry.userName} logged out';
      default:
        return '${entry.userName} performed ${entry.action} on ${entry.entity} ${entry.entityId}';
    }
  }

  // Get field changes for update operations
  List<String> getFieldChanges(AuditTrailEntry entry) {
    final List<String> changes = [];
    
    if (entry.action == 'update' && 
        entry.oldData != null && 
        entry.newData != null) {
      
      final oldData = entry.oldData!;
      final newData = entry.newData!;
      
      for (final key in newData.keys) {
        if (oldData.containsKey(key) && oldData[key] != newData[key]) {
          changes.add('$key: ${oldData[key]} → ${newData[key]}');
        }
      }
    }
    
    return changes;
  }

  // Security: Check for suspicious activities
  List<AuditTrailEntry> getSuspiciousActivities() {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    
    final recentEntries = _auditTrail
        .where((entry) => entry.timestamp.isAfter(oneHourAgo))
        .toList();
    
    final List<AuditTrailEntry> suspicious = [];
    
    // Check for too many failed login attempts
    final failedLogins = recentEntries
        .where((entry) => entry.action == 'failed_login')
        .toList();
    
    if (failedLogins.length > 5) {
      suspicious.addAll(failedLogins);
    }
    
    // Check for mass deletions
    final deletions = recentEntries
        .where((entry) => entry.action == 'delete')
        .toList();
    
    if (deletions.length > 10) {
      suspicious.addAll(deletions);
    }
    
    return suspicious;
  }

  // Get user activity timeline
  List<AuditTrailEntry> getUserTimeline(String userId, int days) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    return _auditTrail
        .where((entry) => 
            entry.userId == userId && 
            entry.timestamp.isAfter(cutoffDate)
        )
        .toList();
  }

  // Compliance report generation
  Map<String, dynamic> generateComplianceReport(DateTime startDate, DateTime endDate) {
    final periodEntries = getAuditTrailForPeriod(startDate, endDate);
    
    return {
      'reportPeriod': {
        'start': startDate.toIso8601String(),
        'end': endDate.toIso8601String(),
      },
      'totalActivities': periodEntries.length,
      'actionBreakdown': _getActionBreakdown(periodEntries),
      'userBreakdown': _getUserBreakdown(periodEntries),
      'entityBreakdown': _getEntityBreakdown(periodEntries),
      'suspiciousActivities': getSuspiciousActivities().length,
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  Map<String, int> _getActionBreakdown(List<AuditTrailEntry> entries) {
    final Map<String, int> breakdown = {};
    for (final entry in entries) {
      breakdown[entry.action] = (breakdown[entry.action] ?? 0) + 1;
    }
    return breakdown;
  }

  Map<String, int> _getUserBreakdown(List<AuditTrailEntry> entries) {
    final Map<String, int> breakdown = {};
    for (final entry in entries) {
      breakdown[entry.userName] = (breakdown[entry.userName] ?? 0) + 1;
    }
    return breakdown;
  }

  Map<String, int> _getEntityBreakdown(List<AuditTrailEntry> entries) {
    final Map<String, int> breakdown = {};
    for (final entry in entries) {
      breakdown[entry.entity] = (breakdown[entry.entity] ?? 0) + 1;
    }
    return breakdown;
  }
}