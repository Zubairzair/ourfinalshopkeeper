// Web Settings Screen - Comprehensive configuration for web dashboard

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/user_management_service.dart';
import '../../services/notification_service.dart';

class WebSettingsScreen extends StatefulWidget {
  const WebSettingsScreen({super.key});

  @override
  State<WebSettingsScreen> createState() => _WebSettingsScreenState();
}

class _WebSettingsScreenState extends State<WebSettingsScreen> {
  int selectedSettingsIndex = 0;
  
  final List<String> settingsCategories = [
    'General Settings',
    'Theme & Display',
    'Cloud & Sync',
    'User Management',
    'Notifications',
    'Business Settings',
    'Backup & Export',
    'About',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Settings sidebar
        SizedBox(
          width: 280,
          child: _buildSettingsSidebar(),
        ),
        
        const VerticalDivider(width: 1),
        
        // Settings content
        Expanded(
          child: _buildSettingsContent(),
        ),
      ],
    );
  }

  Widget _buildSettingsSidebar() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: settingsCategories.length,
                  itemBuilder: (context, index) {
                    final isSelected = selectedSettingsIndex == index;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      child: ListTile(
                        leading: Icon(
                          _getSettingsCategoryIcon(index),
                          color: isSelected ? themeService.primaryColor : Colors.grey[600],
                        ),
                        title: Text(
                          settingsCategories[index],
                          style: TextStyle(
                            color: isSelected ? themeService.primaryColor : null,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedTileColor: themeService.primaryColor.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onTap: () {
                          setState(() {
                            selectedSettingsIndex = index;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsContent() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            settingsCategories[selectedSettingsIndex],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Content
          Expanded(
            child: _buildSettingsCategoryContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCategoryContent() {
    switch (selectedSettingsIndex) {
      case 0: // General Settings
        return _buildGeneralSettings();
      case 1: // Theme & Display
        return _buildThemeSettings();
      case 2: // Cloud & Sync
        return _buildCloudSyncSettings();
      case 3: // User Management
        return _buildUserManagementSettings();
      case 4: // Notifications
        return _buildNotificationSettings();
      case 5: // Business Settings
        return _buildBusinessSettings();
      case 6: // Backup & Export
        return _buildBackupExportSettings();
      case 7: // About
        return _buildAboutSettings();
      default:
        return _buildGeneralSettings();
    }
  }

  Widget _buildGeneralSettings() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSettingsCard(
            title: 'App Preferences',
            children: [
              _buildSwitchTile(
                title: 'Auto-save changes',
                subtitle: 'Automatically save changes as you make them',
                value: true,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                title: 'Show tooltips',
                subtitle: 'Display helpful tooltips throughout the app',
                value: true,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                title: 'Enable keyboard shortcuts',
                subtitle: 'Use keyboard shortcuts for faster navigation',
                value: false,
                onChanged: (value) {},
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSettingsCard(
            title: 'Language & Region',
            children: [
              _buildDropdownTile(
                title: 'Language',
                subtitle: 'Choose your preferred language',
                value: 'English (US)',
                items: ['English (US)', 'اردو (Urdu)', 'English (UK)'],
                onChanged: (value) {},
              ),
              _buildDropdownTile(
                title: 'Date Format',
                subtitle: 'How dates are displayed',
                value: 'DD/MM/YYYY',
                items: ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
                onChanged: (value) {},
              ),
              _buildDropdownTile(
                title: 'Time Format',
                subtitle: 'How time is displayed',
                value: '24 Hour',
                items: ['12 Hour', '24 Hour'],
                onChanged: (value) {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSettings() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSettingsCard(
                title: 'Appearance',
                children: [
                  _buildDropdownTile(
                    title: 'Theme Mode',
                    subtitle: 'Choose between light, dark, or system theme',
                    value: themeService.themeMode.toString().split('.').last,
                    items: ['system', 'light', 'dark'],
                    onChanged: (value) {
                      final mode = AppThemeMode.values.firstWhere(
                        (mode) => mode.toString().split('.').last == value,
                      );
                      themeService.setThemeMode(mode);
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildSettingsCard(
                title: 'Color Scheme',
                children: [
                  const Text(
                    'Primary Color',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ThemeService.pakistaniColors.entries.map((entry) {
                      return GestureDetector(
                        onTap: () => themeService.setPrimaryColor(entry.value),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: entry.value,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: themeService.primaryColor == entry.value
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: themeService.primaryColor == entry.value
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ThemeService.pakistaniColors.keys.map((name) {
                      return Chip(
                        label: Text(name, style: const TextStyle(fontSize: 10)),
                        backgroundColor: ThemeService.pakistaniColors[name]!.withValues(alpha: 0.2),
                      );
                    }).toList(),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildSettingsCard(
                title: 'Font Settings',
                children: [
                  _buildDropdownTile(
                    title: 'Font Family',
                    subtitle: 'Choose your preferred font',
                    value: themeService.fontFamily,
                    items: ['Roboto', 'Arial', 'Open Sans', 'Poppins'],
                    onChanged: (value) {
                      themeService.setFontFamily(value!);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCloudSyncSettings() {
    return Consumer<CloudSyncService>(
      builder: (context, syncService, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSettingsCard(
                title: 'Google Drive Integration',
                children: [
                  if (syncService.isConnected) ...[
                    ListTile(
                      leading: const Icon(Icons.cloud_done, color: Colors.green),
                      title: const Text('Connected to Google Drive'),
                      subtitle: Text('Account: ${syncService.googleDriveAccountEmail}'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          // Disconnect Google Drive
                        },
                        child: const Text('Disconnect'),
                      ),
                    ),
                    if (syncService.lastSyncTime != null)
                      ListTile(
                        leading: const Icon(Icons.sync),
                        title: const Text('Last Sync'),
                        subtitle: Text(syncService.lastSyncTime.toString()),
                        trailing: ElevatedButton(
                          onPressed: () => syncService.performManualSync(),
                          child: const Text('Sync Now'),
                        ),
                      ),
                  ] else ...[
                    ListTile(
                      leading: const Icon(Icons.cloud_off, color: Colors.grey),
                      title: const Text('Not connected to Google Drive'),
                      subtitle: const Text('Connect to enable automatic backup and sync'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          // Show Google Drive connection dialog
                        },
                        child: const Text('Connect'),
                      ),
                    ),
                  ],
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildSettingsCard(
                title: 'Sync Settings',
                children: [
                  _buildSwitchTile(
                    title: 'Auto Sync',
                    subtitle: 'Automatically sync data when changes are made',
                    value: syncService.autoSyncEnabled,
                    onChanged: (value) {
                      // Toggle auto sync
                    },
                  ),
                  _buildSwitchTile(
                    title: 'WiFi Only Sync',
                    subtitle: 'Only sync when connected to WiFi',
                    value: syncService.wifiOnlySync,
                    onChanged: (value) {
                      // Toggle WiFi only sync
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserManagementSettings() {
    return Consumer<UserManagementService>(
      builder: (context, userService, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSettingsCard(
                title: 'Current User',
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        userService.currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                      ),
                    ),
                    title: Text(userService.currentUser?.name ?? 'Business Owner'),
                    subtitle: Text(userService.currentUser?.email ?? 'owner@business.com'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        // Edit profile
                      },
                      child: const Text('Edit Profile'),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildSettingsCard(
                title: 'Team Management',
                children: [
                  ListTile(
                    leading: const Icon(Icons.group_add),
                    title: const Text('Add Team Member'),
                    subtitle: const Text('Invite new users to your workspace'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        // Show add user dialog
                      },
                      child: const Text('Add User'),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text('Role Permissions'),
                    subtitle: const Text('Configure access levels for different roles'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        // Show permissions dialog
                      },
                      child: const Text('Manage'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationSettings() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSettingsCard(
            title: 'Push Notifications',
            children: [
              _buildSwitchTile(
                title: 'Low stock alerts',
                subtitle: 'Get notified when products are running low',
                value: true,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                title: 'Payment reminders',
                subtitle: 'Get notified about overdue payments',
                value: true,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                title: 'Sync notifications',
                subtitle: 'Get notified when data sync is complete',
                value: false,
                onChanged: (value) {},
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSettingsCard(
            title: 'Email Notifications',
            children: [
              _buildSwitchTile(
                title: 'Daily summary',
                subtitle: 'Receive daily business summary via email',
                value: false,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                title: 'Weekly reports',
                subtitle: 'Receive weekly analytics reports',
                value: true,
                onChanged: (value) {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessSettings() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSettingsCard(
            title: 'Business Information',
            children: [
              _buildTextFieldTile(
                title: 'Business Name',
                value: 'My Business',
                onChanged: (value) {},
              ),
              _buildTextFieldTile(
                title: 'Business Address',
                value: 'Karachi, Pakistan',
                onChanged: (value) {},
              ),
              _buildTextFieldTile(
                title: 'Phone Number',
                value: '+92 300 1234567',
                onChanged: (value) {},
              ),
              _buildTextFieldTile(
                title: 'Email',
                value: 'contact@business.com',
                onChanged: (value) {},
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSettingsCard(
            title: 'Currency & Tax',
            children: [
              _buildDropdownTile(
                title: 'Default Currency',
                subtitle: 'Primary currency for your business',
                value: 'PKR (Pakistani Rupee)',
                items: ['PKR (Pakistani Rupee)', 'USD (US Dollar)', 'EUR (Euro)'],
                onChanged: (value) {},
              ),
              _buildTextFieldTile(
                title: 'Tax Rate (%)',
                value: '17.0',
                onChanged: (value) {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackupExportSettings() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSettingsCard(
            title: 'Data Backup',
            children: [
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('Create Full Backup'),
                subtitle: const Text('Create a complete backup of all your data'),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Create backup
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Creating backup...')),
                    );
                  },
                  child: const Text('Backup'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Restore from Backup'),
                subtitle: const Text('Restore data from a previous backup'),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Restore from backup
                  },
                  child: const Text('Restore'),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSettingsCard(
            title: 'Data Export',
            children: [
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('Export to Excel'),
                subtitle: const Text('Export all data to Excel format'),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Export to Excel
                  },
                  child: const Text('Export'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.print),
                title: const Text('Generate Reports'),
                subtitle: const Text('Generate PDF reports for your records'),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Generate reports
                  },
                  child: const Text('Generate'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSettings() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSettingsCard(
            title: 'App Information',
            children: [
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('Version'),
                subtitle: const Text('HisaabPlus PKR Advanced Edition v3.0'),
              ),
              ListTile(
                leading: const Icon(Icons.update),
                title: const Text('Last Updated'),
                subtitle: const Text('December 2024'),
              ),
              ListTile(
                leading: const Icon(Icons.developer_mode),
                title: const Text('Developer'),
                subtitle: const Text('MiniMax Agent'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSettingsCard(
            title: 'Support',
            children: [
              ListTile(
                leading: const Icon(Icons.help),
                title: const Text('Help & Documentation'),
                subtitle: const Text('View help documentation and tutorials'),
                trailing: ElevatedButton(
                  onPressed: () {},
                  child: const Text('View'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.bug_report),
                title: const Text('Report Issue'),
                subtitle: const Text('Report bugs or request new features'),
                trailing: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Report'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required List<Widget> children,
  }) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: themeService.themeMode == AppThemeMode.dark 
                ? const Color(0xFF2C2C2C) 
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildDropdownTile({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: SizedBox(
        width: 200,
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTextFieldTile({
    required String title,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      trailing: SizedBox(
        width: 200,
        child: TextField(
          controller: TextEditingController(text: value),
          onChanged: onChanged,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ),
    );
  }

  IconData _getSettingsCategoryIcon(int index) {
    switch (index) {
      case 0: return Icons.settings;
      case 1: return Icons.palette;
      case 2: return Icons.cloud;
      case 3: return Icons.people;
      case 4: return Icons.notifications;
      case 5: return Icons.business;
      case 6: return Icons.backup;
      case 7: return Icons.info;
      default: return Icons.settings;
    }
  }
}