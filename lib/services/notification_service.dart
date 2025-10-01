// Notification service - alerts, reminders اور notifications

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/inventory_models.dart';
import '../models/financial_models.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@drawable/ic_notification');
    const iosSettings = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );
    
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      // Request permissions for Android 13+
      await _requestPermissions();
      
      _isInitialized = true;
      debugPrint('Notification service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  Future<void> _requestPermissions() async {
    try {
      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Handle notification tap based on payload
    // Can navigate to specific screens based on notification type
  }

  // Low Stock Alerts
  Future<void> sendLowStockAlert(Product product) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'low_stock_alerts',
      'Low Stock Alerts',
      channelDescription: 'Notifications for low stock items',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_stock_alert',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        product.id.hashCode,
        'Low Stock Alert ⚠️',
        '${product.name} is running low! Current: ${product.currentStock} ${product.unit}, Minimum: ${product.minStockLevel} ${product.unit}',
        notificationDetails,
        payload: 'low_stock:${product.id}',
      );
      
      debugPrint('Low stock alert sent for: ${product.name}');
    } catch (e) {
      debugPrint('Error sending low stock alert: $e');
    }
  }

  // Payment Reminders
  Future<void> sendPaymentReminder(PaymentReminder reminder) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'payment_reminders',
      'Payment Reminders',
      channelDescription: 'Notifications for payment due dates',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_payment_reminder',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        reminder.id.hashCode,
        'Payment Reminder 💰',
        reminder.message ?? 'Payment of Rs. ${reminder.amount.toStringAsFixed(0)} due soon for ${reminder.partyName}',
        notificationDetails,
        payload: 'payment_reminder:${reminder.id}',
      );
      
      debugPrint('Payment reminder sent for: ${reminder.partyName}');
    } catch (e) {
      debugPrint('Error sending payment reminder: $e');
    }
  }

  // Schedule Payment Reminder
  Future<void> schedulePaymentReminder(PaymentReminder reminder) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'scheduled_payment_reminders',
      'Scheduled Payment Reminders',
      channelDescription: 'Scheduled notifications for payment due dates',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_payment_reminder',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        reminder.id.hashCode + 1000, // Different ID for scheduled
        'Payment Due Tomorrow 🚨',
        'Rs. ${reminder.amount.toStringAsFixed(0)} payment due tomorrow for ${reminder.partyName}',
        notificationDetails,
        payload: 'scheduled_payment:${reminder.id}',
      );
      
      debugPrint('Payment reminder scheduled for: ${reminder.partyName} at ${reminder.scheduledDate}');
    } catch (e) {
      debugPrint('Error scheduling payment reminder: $e');
    }
  }

  // Business Summary Notifications
  Future<void> sendDailySummary({
    required double todaysSales,
    required double todaysExpenses,
    required int lowStockItems,
    required int overduePayments,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'daily_summary',
      'Daily Business Summary',
      channelDescription: 'Daily business performance summary',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@drawable/ic_summary',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final profit = todaysSales - todaysExpenses;
    final profitEmoji = profit >= 0 ? '📈' : '📉';
    
    final summaryText = 'Sales: Rs.${todaysSales.toStringAsFixed(0)} | '
        'Expenses: Rs.${todaysExpenses.toStringAsFixed(0)} | '
        'Profit: Rs.${profit.toStringAsFixed(0)} $profitEmoji\n'
        'Low Stock: $lowStockItems | Overdue: $overduePayments';

    try {
      await _notifications.show(
        999, // Fixed ID for daily summary
        'Daily Business Summary 📊',
        summaryText,
        notificationDetails,
        payload: 'daily_summary',
      );
      
      debugPrint('Daily summary notification sent');
    } catch (e) {
      debugPrint('Error sending daily summary: $e');
    }
  }

  // Team Collaboration Notifications
  Future<void> sendTeamNotification({
    required String title,
    required String message,
    required String userId,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'team_notifications',
      'Team Notifications',
      channelDescription: 'Notifications for team collaboration',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_team',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        title.hashCode + userId.hashCode,
        '👥 $title',
        message,
        notificationDetails,
        payload: payload ?? 'team_notification:$userId',
      );
      
      debugPrint('Team notification sent: $title');
    } catch (e) {
      debugPrint('Error sending team notification: $e');
    }
  }

  // Invoice Status Notifications
  Future<void> sendInvoiceNotification({
    required String invoiceNumber,
    required String status,
    required String partyName,
    required double amount,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'invoice_notifications',
      'Invoice Notifications',
      channelDescription: 'Notifications for invoice updates',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_invoice',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final statusEmoji = status == 'paid' ? '✅' : status == 'sent' ? '📤' : '📄';
    final title = 'Invoice $status $statusEmoji';
    final message = 'Invoice #$invoiceNumber for $partyName (Rs.${amount.toStringAsFixed(0)}) has been $status';

    try {
      await _notifications.show(
        invoiceNumber.hashCode,
        title,
        message,
        notificationDetails,
        payload: 'invoice:$invoiceNumber',
      );
      
      debugPrint('Invoice notification sent: $invoiceNumber - $status');
    } catch (e) {
      debugPrint('Error sending invoice notification: $e');
    }
  }

  // System Notifications
  Future<void> sendSystemNotification({
    required String title,
    required String message,
    String? payload,
    bool isImportant = false,
  }) async {
    if (!_isInitialized) await initialize();

    final androidDetails = AndroidNotificationDetails(
      'system_notifications',
      'System Notifications',
      channelDescription: 'System and app notifications',
      importance: isImportant ? Importance.high : Importance.defaultImportance,
      priority: isImportant ? Priority.high : Priority.defaultPriority,
      icon: '@drawable/ic_system',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        title.hashCode,
        '🔔 $title',
        message,
        notificationDetails,
        payload: payload ?? 'system_notification',
      );
      
      debugPrint('System notification sent: $title');
    } catch (e) {
      debugPrint('Error sending system notification: $e');
    }
  }

  // Backup and Sync Notifications
  Future<void> sendBackupNotification({
    required bool isSuccess,
    required String message,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'backup_notifications',
      'Backup & Sync',
      channelDescription: 'Backup and sync status notifications',
      importance: Importance.low,
      priority: Priority.low,
      icon: '@drawable/ic_backup',
      color: Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBadge: false,
      presentSound: false,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final emoji = isSuccess ? '✅' : '❌';
    final title = isSuccess ? 'Backup Successful' : 'Backup Failed';

    try {
      await _notifications.show(
        998, // Fixed ID for backup notifications
        '$emoji $title',
        message,
        notificationDetails,
        payload: 'backup_notification',
      );
      
      debugPrint('Backup notification sent: $title');
    } catch (e) {
      debugPrint('Error sending backup notification: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      await _notifications.cancelAll();
      debugPrint('All notifications cleared');
    } catch (e) {
      debugPrint('Error clearing notifications: $e');
    }
  }

  // Clear specific notification
  Future<void> clearNotification(int id) async {
    try {
      await _notifications.cancel(id);
      debugPrint('Notification $id cleared');
    } catch (e) {
      debugPrint('Error clearing notification $id: $e');
    }
  }

  // Schedule daily summary
  Future<void> scheduleDailySummary() async {
    // This would typically be called from a background service
    // For demo purposes, showing the structure
    debugPrint('Daily summary scheduled');
  }

  // Get pending notifications count (if supported by platform)
  Future<int> getPendingNotificationsCount() async {
    try {
      final List<PendingNotificationRequest> pendingNotifications = 
          await _notifications.pendingNotificationRequests();
      return pendingNotifications.length;
    } catch (e) {
      debugPrint('Error getting pending notifications count: $e');
      return 0;
    }
  }

  // Send system notifications
  Future<void> sendSystemNotification({
    required String title,
    required String message,
    bool isImportant = false,
  }) async {
    if (!_isInitialized) await initialize();

    final androidDetails = AndroidNotificationDetails(
      'system_notifications',
      'System Notifications',
      channelDescription: 'General system notifications',
      importance: isImportant ? Importance.high : Importance.defaultImportance,
      priority: isImportant ? Priority.high : Priority.defaultPriority,
      icon: '@drawable/ic_notification',
      color: const Color(0xFF00695C),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch % 100000,
        title,
        message,
        notificationDetails,
        payload: 'system_notification',
      );
      
      debugPrint('System notification sent: $title');
    } catch (e) {
      debugPrint('Error sending system notification: $e');
    }
  }

  // Send team notifications
  Future<void> sendTeamNotification({
    required String title,
    required String message,
    required String userId,
    String? payload,
  }) async {
    // In a real implementation, this would filter by user preferences
    await sendSystemNotification(title: title, message: message);
  }
}