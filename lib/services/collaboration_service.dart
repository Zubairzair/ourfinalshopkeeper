// Collaboration service - Real-time teamwork اور collaboration

import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_models.dart';
import '../services/user_management_service.dart';
import '../services/audit_service.dart';
import '../services/notification_service.dart';

enum ActivityType {
  invoiceCreated,
  invoiceUpdated,
  productAdded,
  stockAdjusted,
  expenseAdded,
  userLogin,
  userLogout,
  reportGenerated,
  settingsChanged,
  dataBackup,
  dataSync
}

class TeamActivity {
  final String id;
  final String userId;
  final String userName;
  final ActivityType activityType;
  final String entity;
  final String entityId;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;
  final bool isImportant;

  TeamActivity({
    required this.id,
    required this.userId,
    required this.userName,
    required this.activityType,
    required this.entity,
    required this.entityId,
    required this.description,
    required this.timestamp,
    this.metadata,
    this.isImportant = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'activityType': activityType.toString(),
      'entity': entity,
      'entityId': entityId,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
      'isImportant': isImportant,
    };
  }

  factory TeamActivity.fromJson(Map<String, dynamic> json) {
    return TeamActivity(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      activityType: ActivityType.values.firstWhere(
        (type) => type.toString() == json['activityType']
      ),
      entity: json['entity'],
      entityId: json['entityId'],
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
      metadata: json['metadata'],
      isImportant: json['isImportant'] ?? false,
    );
  }
}

class TeamMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final List<String> recipientIds; // Empty for broadcast
  final String? referenceEntity; // invoice, product etc
  final String? referenceId;
  final bool isRead;
  final MessagePriority priority;

  TeamMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.recipientIds = const [],
    this.referenceEntity,
    this.referenceId,
    this.isRead = false,
    this.priority = MessagePriority.normal,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'recipientIds': recipientIds,
      'referenceEntity': referenceEntity,
      'referenceId': referenceId,
      'isRead': isRead,
      'priority': priority.toString(),
    };
  }

  factory TeamMessage.fromJson(Map<String, dynamic> json) {
    return TeamMessage(
      id: json['id'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      recipientIds: List<String>.from(json['recipientIds'] ?? []),
      referenceEntity: json['referenceEntity'],
      referenceId: json['referenceId'],
      isRead: json['isRead'] ?? false,
      priority: MessagePriority.values.firstWhere(
        (p) => p.toString() == json['priority'],
        orElse: () => MessagePriority.normal,
      ),
    );
  }
}

enum MessagePriority {
  low,
  normal,
  high,
  urgent
}

class OnlineUser {
  final String userId;
  final String userName;
  final DateTime lastSeen;
  final String currentActivity;
  final bool isOnline;

  OnlineUser({
    required this.userId,
    required this.userName,
    required this.lastSeen,
    required this.currentActivity,
    this.isOnline = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'lastSeen': lastSeen.toIso8601String(),
      'currentActivity': currentActivity,
      'isOnline': isOnline,
    };
  }

  factory OnlineUser.fromJson(Map<String, dynamic> json) {
    return OnlineUser(
      userId: json['userId'],
      userName: json['userName'],
      lastSeen: DateTime.parse(json['lastSeen']),
      currentActivity: json['currentActivity'],
      isOnline: json['isOnline'] ?? true,
    );
  }
}

class CollaborationService extends ChangeNotifier {
  static final CollaborationService _instance = CollaborationService._internal();
  factory CollaborationService() => _instance;
  CollaborationService._internal();

  List<TeamActivity> _teamActivities = [];
  List<TeamMessage> _teamMessages = [];
  List<OnlineUser> _onlineUsers = [];
  bool _isInitialized = false;
  Timer? _heartbeatTimer;
  Timer? _activityCleanupTimer;
  
  // Settings
  bool _realTimeNotifications = true;
  bool _showTeamActivities = true;
  int _maxActivitiesHistory = 500;
  int _messageRetentionDays = 30;

  // Getters
  List<TeamActivity> get teamActivities => List.unmodifiable(_teamActivities);
  List<TeamMessage> get teamMessages => List.unmodifiable(_teamMessages);
  List<OnlineUser> get onlineUsers => List.unmodifiable(_onlineUsers);
  bool get isInitialized => _isInitialized;
  bool get realTimeNotifications => _realTimeNotifications;
  bool get showTeamActivities => _showTeamActivities;
  
  int get unreadMessagesCount => _teamMessages.where((m) => !m.isRead).length;
  List<TeamActivity> get recentActivities => _teamActivities.take(50).toList();
  List<TeamMessage> get unreadMessages => _teamMessages.where((m) => !m.isRead).toList();

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _loadSettings();
      await _loadTeamActivities();
      await _loadTeamMessages();
      await _loadOnlineUsers();
      
      _startHeartbeat();
      _startActivityCleanup();
      
      _isInitialized = true;
      debugPrint('Collaboration service initialized');
      
      // Mark current user as online
      await _updateUserOnlineStatus();
      
    } catch (e) {
      debugPrint('Error initializing collaboration service: $e');
    }
  }

  Future<void> dispose() async {
    _heartbeatTimer?.cancel();
    _activityCleanupTimer?.cancel();
    
    // Mark current user as offline
    await _updateUserOnlineStatus(isOnline: false);
    
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _realTimeNotifications = prefs.getBool('real_time_notifications') ?? true;
      _showTeamActivities = prefs.getBool('show_team_activities') ?? true;
      _maxActivitiesHistory = prefs.getInt('max_activities_history') ?? 500;
      _messageRetentionDays = prefs.getInt('message_retention_days') ?? 30;
    } catch (e) {
      debugPrint('Error loading collaboration settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('real_time_notifications', _realTimeNotifications);
      await prefs.setBool('show_team_activities', _showTeamActivities);
      await prefs.setInt('max_activities_history', _maxActivitiesHistory);
      await prefs.setInt('message_retention_days', _messageRetentionDays);
    } catch (e) {
      debugPrint('Error saving collaboration settings: $e');
    }
  }

  Future<void> _loadTeamActivities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final activitiesJson = prefs.getString('team_activities');
      
      if (activitiesJson != null) {
        final List<dynamic> activitiesList = jsonDecode(activitiesJson);
        _teamActivities = activitiesList
            .map((json) => TeamActivity.fromJson(json))
            .toList();
        
        // Sort by timestamp descending
        _teamActivities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
    } catch (e) {
      debugPrint('Error loading team activities: $e');
    }
  }

  Future<void> _saveTeamActivities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final activitiesJson = jsonEncode(
        _teamActivities.map((activity) => activity.toJson()).toList()
      );
      await prefs.setString('team_activities', activitiesJson);
    } catch (e) {
      debugPrint('Error saving team activities: $e');
    }
  }

  Future<void> _loadTeamMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = prefs.getString('team_messages');
      
      if (messagesJson != null) {
        final List<dynamic> messagesList = jsonDecode(messagesJson);
        _teamMessages = messagesList
            .map((json) => TeamMessage.fromJson(json))
            .toList();
        
        // Sort by timestamp descending
        _teamMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
    } catch (e) {
      debugPrint('Error loading team messages: $e');
    }
  }

  Future<void> _saveTeamMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = jsonEncode(
        _teamMessages.map((message) => message.toJson()).toList()
      );
      await prefs.setString('team_messages', messagesJson);
    } catch (e) {
      debugPrint('Error saving team messages: $e');
    }
  }

  Future<void> _loadOnlineUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('online_users');
      
      if (usersJson != null) {
        final List<dynamic> usersList = jsonDecode(usersJson);
        _onlineUsers = usersList
            .map((json) => OnlineUser.fromJson(json))
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading online users: $e');
    }
  }

  Future<void> _saveOnlineUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = jsonEncode(
        _onlineUsers.map((user) => user.toJson()).toList()
      );
      await prefs.setString('online_users', usersJson);
    } catch (e) {
      debugPrint('Error saving online users: $e');
    }
  }

  // Record team activity
  Future<void> recordActivity({
    required ActivityType activityType,
    required String entity,
    required String entityId,
    required String description,
    Map<String, dynamic>? metadata,
    bool isImportant = false,
  }) async {
    try {
      final currentUser = UserManagementService().currentUser;
      if (currentUser == null) return;

      final activity = TeamActivity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: currentUser.id,
        userName: currentUser.name,
        activityType: activityType,
        entity: entity,
        entityId: entityId,
        description: description,
        timestamp: DateTime.now(),
        metadata: metadata,
        isImportant: isImportant,
      );

      _teamActivities.insert(0, activity);
      
      // Keep only max activities
      if (_teamActivities.length > _maxActivitiesHistory) {
        _teamActivities = _teamActivities.take(_maxActivitiesHistory).toList();
      }

      await _saveTeamActivities();
      notifyListeners();

      // Send real-time notifications to team members
      if (_realTimeNotifications && isImportant) {
        await _notifyTeamMembers(activity);
      }

      debugPrint('Recorded team activity: ${activityType.toString()}');
    } catch (e) {
      debugPrint('Error recording team activity: $e');
    }
  }

  // Send team message
  Future<bool> sendTeamMessage({
    required String message,
    List<String>? recipientIds, // null for broadcast
    String? referenceEntity,
    String? referenceId,
    MessagePriority priority = MessagePriority.normal,
  }) async {
    try {
      final currentUser = UserManagementService().currentUser;
      if (currentUser == null) return false;

      final teamMessage = TeamMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: currentUser.id,
        senderName: currentUser.name,
        message: message,
        timestamp: DateTime.now(),
        recipientIds: recipientIds ?? [],
        referenceEntity: referenceEntity,
        referenceId: referenceId,
        priority: priority,
      );

      _teamMessages.insert(0, teamMessage);
      await _saveTeamMessages();
      notifyListeners();

      // Send notifications
      await _notifyMessageRecipients(teamMessage);

      // Log audit trail
      await AuditService().logAction(
        action: 'send_team_message',
        entity: 'team_message',
        entityId: teamMessage.id,
        newData: teamMessage.toJson(),
      );

      debugPrint('Sent team message to ${recipientIds?.length ?? 'all'} recipients');
      return true;
    } catch (e) {
      debugPrint('Error sending team message: $e');
      return false;
    }
  }

  // Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      final index = _teamMessages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        final message = _teamMessages[index];
        _teamMessages[index] = TeamMessage(
          id: message.id,
          senderId: message.senderId,
          senderName: message.senderName,
          message: message.message,
          timestamp: message.timestamp,
          recipientIds: message.recipientIds,
          referenceEntity: message.referenceEntity,
          referenceId: message.referenceId,
          isRead: true,
          priority: message.priority,
        );

        await _saveTeamMessages();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking message as read: $e');
    }
  }

  // Mark all messages as read
  Future<void> markAllMessagesAsRead() async {
    try {
      for (int i = 0; i < _teamMessages.length; i++) {
        final message = _teamMessages[i];
        if (!message.isRead) {
          _teamMessages[i] = TeamMessage(
            id: message.id,
            senderId: message.senderId,
            senderName: message.senderName,
            message: message.message,
            timestamp: message.timestamp,
            recipientIds: message.recipientIds,
            referenceEntity: message.referenceEntity,
            referenceId: message.referenceId,
            isRead: true,
            priority: message.priority,
          );
        }
      }

      await _saveTeamMessages();
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking all messages as read: $e');
    }
  }

  // Update user online status and activity
  Future<void> _updateUserOnlineStatus({
    bool isOnline = true,
    String currentActivity = 'Active',
  }) async {
    try {
      final currentUser = UserManagementService().currentUser;
      if (currentUser == null) return;

      final existingIndex = _onlineUsers.indexWhere((u) => u.userId == currentUser.id);
      
      final onlineUser = OnlineUser(
        userId: currentUser.id,
        userName: currentUser.name,
        lastSeen: DateTime.now(),
        currentActivity: currentActivity,
        isOnline: isOnline,
      );

      if (existingIndex != -1) {
        _onlineUsers[existingIndex] = onlineUser;
      } else {
        _onlineUsers.add(onlineUser);
      }

      // Remove offline users older than 5 minutes
      final cutoffTime = DateTime.now().subtract(const Duration(minutes: 5));
      _onlineUsers.removeWhere((user) => 
          !user.isOnline && user.lastSeen.isBefore(cutoffTime)
      );

      await _saveOnlineUsers();
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating user online status: $e');
    }
  }

  // Update current activity
  Future<void> updateCurrentActivity(String activity) async {
    await _updateUserOnlineStatus(currentActivity: activity);
  }

  // Start heartbeat to maintain online status
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      _updateUserOnlineStatus();
    });
  }

  // Start periodic cleanup of old activities and messages
  void _startActivityCleanup() {
    _activityCleanupTimer = Timer.periodic(const Duration(hours: 6), (_) {
      _performCleanup();
    });
  }

  Future<void> _performCleanup() async {
    try {
      final now = DateTime.now();
      final messagesCutoff = now.subtract(Duration(days: _messageRetentionDays));
      
      // Remove old messages
      _teamMessages.removeWhere((message) => 
          message.timestamp.isBefore(messagesCutoff)
      );
      
      // Keep only recent activities
      if (_teamActivities.length > _maxActivitiesHistory) {
        _teamActivities = _teamActivities.take(_maxActivitiesHistory).toList();
      }
      
      // Remove offline users
      final usersCutoff = now.subtract(const Duration(hours: 1));
      _onlineUsers.removeWhere((user) => 
          !user.isOnline && user.lastSeen.isBefore(usersCutoff)
      );

      await _saveTeamMessages();
      await _saveTeamActivities();
      await _saveOnlineUsers();
      
      notifyListeners();
      debugPrint('Performed collaboration data cleanup');
    } catch (e) {
      debugPrint('Error during cleanup: $e');
    }
  }

  // Notify team members about important activities
  Future<void> _notifyTeamMembers(TeamActivity activity) async {
    try {
      final activeUsers = UserManagementService().activeUsers;
      
      for (final user in activeUsers) {
        if (user.id != activity.userId) { // Don't notify the actor
          await NotificationService().sendTeamNotification(
            title: 'Team Activity',
            message: '${activity.userName}: ${activity.description}',
            userId: user.id,
            payload: 'team_activity:${activity.id}',
          );
        }
      }
    } catch (e) {
      debugPrint('Error notifying team members: $e');
    }
  }

  // Notify message recipients
  Future<void> _notifyMessageRecipients(TeamMessage message) async {
    try {
      List<String> recipientIds = message.recipientIds;
      
      // If no specific recipients, notify all active users
      if (recipientIds.isEmpty) {
        recipientIds = UserManagementService()
            .activeUsers
            .where((user) => user.id != message.senderId)
            .map((user) => user.id)
            .toList();
      }
      
      for (final recipientId in recipientIds) {
        await NotificationService().sendTeamNotification(
          title: 'New Team Message',
          message: '${message.senderName}: ${message.message}',
          userId: recipientId,
          payload: 'team_message:${message.id}',
        );
      }
    } catch (e) {
      debugPrint('Error notifying message recipients: $e');
    }
  }

  // Settings management
  Future<void> setRealTimeNotifications(bool enabled) async {
    _realTimeNotifications = enabled;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setShowTeamActivities(bool show) async {
    _showTeamActivities = show;
    await _saveSettings();
    notifyListeners();
  }

  // Get activities by user
  List<TeamActivity> getActivitiesByUser(String userId) {
    return _teamActivities.where((activity) => activity.userId == userId).toList();
  }

  // Get activities by entity
  List<TeamActivity> getActivitiesByEntity(String entity) {
    return _teamActivities.where((activity) => activity.entity == entity).toList();
  }

  // Get messages for current user
  List<TeamMessage> getMessagesForCurrentUser() {
    final currentUser = UserManagementService().currentUser;
    if (currentUser == null) return [];

    return _teamMessages.where((message) => 
        message.recipientIds.isEmpty || // Broadcast messages
        message.recipientIds.contains(currentUser.id) ||
        message.senderId == currentUser.id // Messages sent by current user
    ).toList();
  }

  // Search functionality
  List<TeamActivity> searchActivities(String query) {
    if (query.isEmpty) return _teamActivities;

    return _teamActivities.where((activity) =>
        activity.userName.toLowerCase().contains(query.toLowerCase()) ||
        activity.description.toLowerCase().contains(query.toLowerCase()) ||
        activity.entity.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  List<TeamMessage> searchMessages(String query) {
    if (query.isEmpty) return getMessagesForCurrentUser();

    return getMessagesForCurrentUser().where((message) =>
        message.senderName.toLowerCase().contains(query.toLowerCase()) ||
        message.message.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // Statistics
  Map<String, dynamic> getCollaborationStatistics() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    final todayActivities = _teamActivities
        .where((a) => a.timestamp.isAfter(todayStart))
        .length;
    
    final weekActivities = _teamActivities
        .where((a) => a.timestamp.isAfter(weekStart))
        .length;
    
    return {
      'totalActivities': _teamActivities.length,
      'todayActivities': todayActivities,
      'weekActivities': weekActivities,
      'totalMessages': _teamMessages.length,
      'unreadMessages': unreadMessagesCount,
      'onlineUsers': _onlineUsers.where((u) => u.isOnline).length,
      'totalUsers': _onlineUsers.length,
    };
  }

  // Check if user is currently online
  bool isUserOnline(String userId) {
    return _onlineUsers.any((user) => 
        user.userId == userId && 
        user.isOnline &&
        user.lastSeen.isAfter(DateTime.now().subtract(const Duration(minutes: 5)))
    );
  }

  // Get user's current activity
  String? getUserCurrentActivity(String userId) {
    final user = _onlineUsers.firstWhere(
      (user) => user.userId == userId,
      orElse: () => null as OnlineUser,
    );
    return user?.currentActivity;
  }

  // Send team message (broadcast)
  Future<void> sendTeamMessage({required String message}) async {
    final currentUser = UserManagementService().currentUser;
    if (currentUser == null) return;

    final teamMessage = TeamMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: currentUser.id,
      senderName: currentUser.name,
      message: message,
      timestamp: DateTime.now(),
      recipientIds: [], // Broadcast to all
      priority: MessagePriority.normal,
    );

    await addTeamMessage(teamMessage);
  }
}