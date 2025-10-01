// Advanced Settings Screen - تمام نئے features کی settings

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart';
import '../../services/user_management_service.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/offline_service.dart';
import '../../services/collaboration_service.dart';
import '../../services/notification_service.dart';
import '../../models/user_models.dart';

class AdvancedSettingsScreen extends StatefulWidget {
  const AdvancedSettingsScreen({Key? key}) : super(key: key);

  @override
  State<AdvancedSettingsScreen> createState() => _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState extends State<AdvancedSettingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⚙️ Advanced Settings'),
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.palette), text: 'Appearance'),
            Tab(icon: Icon(Icons.people), text: 'Users & Roles'),
            Tab(icon: Icon(Icons.cloud), text: 'Cloud & Sync'),
            Tab(icon: Icon(Icons.offline_bolt), text: 'Offline'),
            Tab(icon: Icon(Icons.group), text: 'Collaboration'),
            Tab(icon: Icon(Icons.notifications), text: 'Notifications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAppearanceTab(),
          _buildUsersRolesTab(),
          _buildCloudSyncTab(),
          _buildOfflineTab(),
          _buildCollaborationTab(),
          _buildNotificationsTab(),
        ],
      ),
    );
  }

  Widget _buildAppearanceTab() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Theme Settings', Icons.palette),
              const SizedBox(height: 16),
              
              // Theme Mode Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Theme Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ...AppThemeMode.values.map((mode) => RadioListTile<AppThemeMode>(
                        title: Text(_getThemeModeTitle(mode)),
                        subtitle: Text(_getThemeModeSubtitle(mode)),
                        value: mode,
                        groupValue: themeService.themeMode,
                        onChanged: (value) => themeService.setThemeMode(value!),
                        contentPadding: EdgeInsets.zero,
                      )),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Color Theme Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Color Theme', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: ThemeService.pakistaniColors.length,
                        itemBuilder: (context, index) {
                          final entry = ThemeService.pakistaniColors.entries.elementAt(index);
                          final isSelected = themeService.primaryColor == entry.value;
                          
                          return GestureDetector(
                            onTap: () => themeService.setPrimaryColor(entry.value),
                            child: Container(
                              decoration: BoxDecoration(
                                color: entry.value,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected 
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isSelected) 
                                    const Icon(Icons.check, color: Colors.white),
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              
              // Preset Themes
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Preset Themes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ...themeService.getAvailablePresets().map((preset) => 
                        ListTile(
                          title: Text(preset),
                          trailing: ElevatedButton(
                            onPressed: () => themeService.applyPresetTheme(preset),
                            child: const Text('Apply'),
                          ),
                          contentPadding: EdgeInsets.zero,
                        )
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              
              // Reset Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showResetThemeDialog(themeService),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset to Default'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUsersRolesTab() {
    return Consumer<UserManagementService>(
      builder: (context, userService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('User Management', Icons.people),
              const SizedBox(height: 16),
              
              // Current User Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current User', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (userService.currentUser != null) ...[
                        ListTile(
                          leading: CircleAvatar(
                            child: Text(userService.currentUser!.name.substring(0, 1).toUpperCase()),
                          ),
                          title: Text(userService.currentUser!.name),
                          subtitle: Text('Role: ${userService.currentUser!.role.toString().split('.').last}'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Team Members
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Team Members', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          if (_canManageUsers())
                            TextButton.icon(
                              onPressed: _showAddUserDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Add User'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...userService.activeUsers.map((user) => 
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getRoleColor(user.role),
                            child: Text(user.name.substring(0, 1).toUpperCase()),
                          ),
                          title: Text(user.name),
                          subtitle: Text(user.role.toString().split('.').last),
                          trailing: _canManageUsers() && user.role != UserRole.owner
                              ? PopupMenuButton<String>(
                                  onSelected: (value) => _handleUserAction(value, user),
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit_role',
                                      child: Text('Change Role'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'edit_permissions',
                                      child: Text('Edit Permissions'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'deactivate',
                                      child: Text('Deactivate'),
                                    ),
                                  ],
                                )
                              : null,
                          contentPadding: EdgeInsets.zero,
                        )
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Role Statistics
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Role Distribution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ...userService.getRoleDistribution().entries.map((entry) =>
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key.toString().split('.').last),
                              Text(entry.value.toString()),
                            ],
                          ),
                        )
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCloudSyncTab() {
    return Consumer<CloudSyncService>(
      builder: (context, syncService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Cloud Backup & Sync', Icons.cloud),
              const SizedBox(height: 16),
              
              // Connection Status
              Card(
                color: syncService.isConnected ? Colors.green[50] : Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        syncService.isConnected ? Icons.cloud_done : Icons.cloud_off,
                        size: 48,
                        color: syncService.isConnected ? Colors.green : Colors.red,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        syncService.isConnected 
                            ? 'Connected to Google Drive' 
                            : 'Not Connected',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (syncService.isConnected) ...[
                        const SizedBox(height: 4),
                        Text(syncService.googleDriveAccountEmail ?? ''),
                        if (syncService.lastSyncTime != null) ...[
                          const SizedBox(height: 4),
                          Text('Last sync: ${syncService.lastSyncTime!.toString().split(' ')[0]}'),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Sync Actions
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cloud Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (!syncService.isConnected) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _connectGoogleDrive,
                            icon: const Icon(Icons.account_circle),
                            label: const Text('Connect Google Drive'),
                          ),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: syncService.syncStatus == SyncStatus.syncing 
                                    ? null 
                                    : () => syncService.performManualSync(),
                                icon: syncService.syncStatus == SyncStatus.syncing
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.sync),
                                label: Text(syncService.syncStatus == SyncStatus.syncing
                                    ? 'Syncing...'
                                    : 'Sync Now'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showDisconnectDialog(syncService),
                                icon: const Icon(Icons.cloud_off),
                                label: const Text('Disconnect'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Sync Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sync Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Auto Sync'),
                        subtitle: const Text('Automatically sync data every 6 hours'),
                        value: syncService.autoSyncEnabled,
                        onChanged: (value) => syncService.setAutoSyncEnabled(value),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: const Text('WiFi Only Sync'),
                        subtitle: const Text('Only sync when connected to WiFi'),
                        value: syncService.wifiOnlySync,
                        onChanged: (value) => syncService.setWifiOnlySync(value),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Manual Backup
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Manual Backup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _createManualBackup,
                              icon: const Icon(Icons.file_download),
                              label: const Text('Create Backup'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _restoreFromBackup,
                              icon: const Icon(Icons.file_upload),
                              label: const Text('Restore Backup'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOfflineTab() {
    return Consumer<OfflineService>(
      builder: (context, offlineService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Offline Mode', Icons.offline_bolt),
              const SizedBox(height: 16),
              
              // Connection Status
              Card(
                color: offlineService.isOnline ? Colors.green[50] : Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        offlineService.isOnline ? Icons.wifi : Icons.wifi_off,
                        size: 48,
                        color: offlineService.isOnline ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        offlineService.isOnline ? 'Online' : 'Working Offline',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (!offlineService.isOnline)
                        Text('${offlineService.pendingActionsCount} actions queued for sync'),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Offline Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Offline Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Enable Offline Mode'),
                        subtitle: const Text('Queue actions when offline for later sync'),
                        value: offlineService.offlineModeEnabled,
                        onChanged: (value) => offlineService.setOfflineModeEnabled(value),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Pending Actions
              if (offlineService.pendingActionsCount > 0) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pending Actions (${offlineService.pendingActionsCount})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: offlineService.isOnline
                                    ? () => offlineService.forceSyncPendingActions()
                                    : null,
                                icon: const Icon(Icons.sync),
                                label: const Text('Sync Now'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _showClearPendingDialog(offlineService),
                                icon: const Icon(Icons.clear),
                                label: const Text('Clear All'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...offlineService.offlineQueue.take(5).map((item) =>
                          ListTile(
                            leading: Icon(_getActionIcon(item.action.toString())),
                            title: Text('${item.action.toString().split('.').last} ${item.entity}'),
                            subtitle: Text(item.timestamp.toString().split(' ')[0]),
                            trailing: Text('Retry: ${item.retryCount}'),
                            contentPadding: EdgeInsets.zero,
                          )
                        ),
                        if (offlineService.offlineQueue.length > 5)
                          Text('... and ${offlineService.offlineQueue.length - 5} more'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Statistics
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Offline Statistics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildStatRow('Status', offlineService.isOnline ? 'Online' : 'Offline'),
                      _buildStatRow('Pending Actions', offlineService.pendingActionsCount.toString()),
                      _buildStatRow('Offline Mode', offlineService.offlineModeEnabled ? 'Enabled' : 'Disabled'),
                      _buildStatRow('Health Status', offlineService.isHealthy ? 'Good' : 'Needs Attention'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCollaborationTab() {
    return Consumer<CollaborationService>(
      builder: (context, collaborationService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Team Collaboration', Icons.group),
              const SizedBox(height: 16),
              
              // Collaboration Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Collaboration Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Real-time Notifications'),
                        subtitle: const Text('Get notified about team activities instantly'),
                        value: collaborationService.realTimeNotifications,
                        onChanged: (value) => collaborationService.setRealTimeNotifications(value),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: const Text('Show Team Activities'),
                        subtitle: const Text('Display team member activities in dashboard'),
                        value: collaborationService.showTeamActivities,
                        onChanged: (value) => collaborationService.setShowTeamActivities(value),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Online Users
              if (collaborationService.onlineUsers.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Online Team Members', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ...collaborationService.onlineUsers.where((u) => u.isOnline).map((user) =>
                          ListTile(
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  child: Text(user.userName.substring(0, 1).toUpperCase()),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(user.userName),
                            subtitle: Text(user.currentActivity),
                            trailing: Text(
                              'Active',
                              style: TextStyle(color: Colors.green[600], fontSize: 12),
                            ),
                            contentPadding: EdgeInsets.zero,
                          )
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Team Messages
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Team Messages (${collaborationService.unreadMessagesCount} unread)',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: _showSendMessageDialog,
                            icon: const Icon(Icons.send),
                            label: const Text('Send Message'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (collaborationService.unreadMessagesCount > 0)
                        ElevatedButton(
                          onPressed: () => collaborationService.markAllMessagesAsRead(),
                          child: const Text('Mark All as Read'),
                        ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Statistics
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Collaboration Statistics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ...collaborationService.getCollaborationStatistics().entries.map((entry) =>
                        _buildStatRow(_formatStatKey(entry.key), entry.value.toString())
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Notification Settings', Icons.notifications),
          const SizedBox(height: 16),
          
          // General Notifications
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('General Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Low Stock Alerts'),
                    subtitle: const Text('Get notified when products are running low'),
                    value: true, // TODO: Connect to actual setting
                    onChanged: (value) {
                      // TODO: Implement
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Payment Reminders'),
                    subtitle: const Text('Get notified about due payments'),
                    value: true, // TODO: Connect to actual setting
                    onChanged: (value) {
                      // TODO: Implement
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Team Activities'),
                    subtitle: const Text('Get notified about team member activities'),
                    value: true, // TODO: Connect to actual setting
                    onChanged: (value) {
                      // TODO: Implement
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Business Notifications
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Business Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Daily Summary'),
                    subtitle: const Text('Daily business performance summary'),
                    value: true, // TODO: Connect to actual setting
                    onChanged: (value) {
                      // TODO: Implement
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Backup Status'),
                    subtitle: const Text('Get notified about backup success/failures'),
                    value: true, // TODO: Connect to actual setting
                    onChanged: (value) {
                      // TODO: Implement
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Test Notifications
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Test Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _testNotification,
                      icon: const Icon(Icons.notifications),
                      label: const Text('Send Test Notification'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _getThemeModeTitle(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return 'System Default';
      case AppThemeMode.light:
        return 'Light Mode';
      case AppThemeMode.dark:
        return 'Dark Mode';
    }
  }

  String _getThemeModeSubtitle(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return 'Follow system theme settings';
      case AppThemeMode.light:
        return 'Always use light theme';
      case AppThemeMode.dark:
        return 'Always use dark theme';
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Colors.purple;
      case UserRole.manager:
        return Colors.blue;
      case UserRole.staff:
        return Colors.green;
      case UserRole.accountant:
        return Colors.orange;
      case UserRole.viewer:
        return Colors.grey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'create':
        return Icons.add;
      case 'update':
        return Icons.edit;
      case 'delete':
        return Icons.delete;
      case 'sync':
        return Icons.sync;
      default:
        return Icons.help;
    }
  }

  String _formatStatKey(String key) {
    return key.replaceAll(RegExp(r'([A-Z])'), ' \$1').trim();
  }

  bool _canManageUsers() {
    return context.read<UserManagementService>()
        .checkPermission(Permission.manageUsers);
  }

  // Helper methods
  bool _canManageUsers() {
    final userService = context.read<UserManagementService>();
    return userService.checkPermission(Permission.manageUsers);
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Colors.purple;
      case UserRole.manager:
        return Colors.blue;
      case UserRole.staff:
        return Colors.green;
      case UserRole.accountant:
        return Colors.orange;
      case UserRole.viewer:
        return Colors.grey;
    }
  }

  String _getThemeModeTitle(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return 'System Default';
      case AppThemeMode.light:
        return 'Light Mode';
      case AppThemeMode.dark:
        return 'Dark Mode';
    }
  }

  String _getThemeModeSubtitle(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return 'Follow device settings';
      case AppThemeMode.light:
        return 'Always use light theme';
      case AppThemeMode.dark:
        return 'Always use dark theme';
    }
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showResetThemeDialog(ThemeService themeService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Theme'),
        content: const Text('Are you sure you want to reset the theme to default settings?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              themeService.resetToDefault();
              Navigator.of(context).pop();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    // Implementation for adding new user
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add user functionality coming soon')),
    );
  }

  void _handleUserAction(String action, AppUser user) {
    // Implementation for user actions
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action for ${user.name} - coming soon')),
    );
  }

  void _connectGoogleDrive() async {
    // Simulate Google Drive authentication
    final email = await _showEmailInputDialog();
    if (email != null && email.isNotEmpty) {
      final success = await context.read<CloudSyncService>()
          .authenticateWithGoogleDrive(email);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
              ? 'Successfully connected to Google Drive' 
              : 'Failed to connect to Google Drive'),
        ),
      );
    }
  }

  Future<String?> _showEmailInputDialog() async {
    final controller = TextEditingController();
    
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connect Google Drive'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Google Account Email',
            hintText: 'your.email@gmail.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  void _showDisconnectDialog(CloudSyncService syncService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect Google Drive'),
        content: const Text('Are you sure you want to disconnect from Google Drive?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              syncService.disconnectGoogleDrive();
              Navigator.of(context).pop();
            },
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }

  void _createManualBackup() async {
    final path = await context.read<CloudSyncService>().createManualBackup();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(path != null 
            ? 'Backup created successfully' 
            : 'Failed to create backup'),
      ),
    );
  }

  void _restoreFromBackup() {
    // Implementation for restore from backup
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restore from backup functionality coming soon')),
    );
  }

  void _showClearPendingDialog(OfflineService offlineService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Pending Actions'),
        content: Text('Are you sure you want to clear all ${offlineService.pendingActionsCount} pending actions? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              offlineService.clearPendingActions();
              Navigator.of(context).pop();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showSendMessageDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Team Message'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Message',
            hintText: 'Type your message here...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await context.read<CollaborationService>().sendTeamMessage(
                  message: controller.text,
                );
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message sent to team')),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _testNotification() {
    NotificationService().sendSystemNotification(
      title: 'Test Notification',
      message: 'This is a test notification from HisaabPlus PKR Edition!',
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Test notification sent')),
    );
  }

  // Helper method for action icons
  IconData _getActionIcon(String action) {
    switch (action.toLowerCase()) {
      case 'offlineaction.create':
      case 'create':
        return Icons.add;
      case 'offlineaction.update':
      case 'update':
        return Icons.edit;
      case 'offlineaction.delete':
      case 'delete':
        return Icons.delete;
      case 'offlineaction.sync':
      case 'sync':
        return Icons.sync;
      default:
        return Icons.help_outline;
    }
  }
}