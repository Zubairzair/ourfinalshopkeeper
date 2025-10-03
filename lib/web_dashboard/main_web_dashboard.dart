// Web Dashboard - Computer access for HisaabPlus
// Complete business management from web browser

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../services/user_management_service.dart';
import '../services/inventory_service.dart';
import '../services/financial_service.dart';
import '../services/cloud_sync_service.dart';
import '../utils/currency_formatter.dart';
import '../models/enums.dart';
import 'widgets/web_sidebar.dart';
import 'widgets/web_dashboard_overview.dart';
import 'screens/web_inventory_screen.dart';
import 'screens/web_finance_screen.dart';
import 'screens/web_reports_screen.dart';
import 'screens/web_settings_screen.dart';

class MainWebDashboard extends StatefulWidget {
  const MainWebDashboard({super.key});

  @override
  State<MainWebDashboard> createState() => _MainWebDashboardState();
}

class _MainWebDashboardState extends State<MainWebDashboard> {
  int _selectedIndex = 0;
  
  final List<String> _screenTitles = [
    'Dashboard Overview',
    'Inventory Management',
    'Financial Reports',
    'Analytics & Reports',
    'Settings & Configuration',
  ];

  final List<Widget> _screens = [
    const WebDashboardOverview(),
    const WebInventoryScreen(),
    const WebFinanceScreen(),
    const WebReportsScreen(),
    const WebSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Scaffold(
          backgroundColor: themeService.themeMode == AppThemeMode.dark 
              ? const Color(0xFF1E1E1E) 
              : Colors.grey[50],
          body: Row(
            children: [
              // Sidebar navigation
              WebSidebar(
                selectedIndex: _selectedIndex,
                onItemSelected: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
              
              // Main content area
              Expanded(
                child: Column(
                  children: [
                    // Top bar with title and user info
                    Container(
                      height: 70,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: themeService.themeMode == AppThemeMode.dark 
                            ? const Color(0xFF2C2C2C) 
                            : Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(
                            _screenTitles[_selectedIndex],
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          
                          // Sync status indicator
                          Consumer<CloudSyncService>(
                            builder: (context, syncService, child) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: syncService.isConnected 
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: syncService.isConnected 
                                        ? Colors.green 
                                        : Colors.orange,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      syncService.isConnected 
                                          ? Icons.cloud_done 
                                          : Icons.cloud_off,
                                      size: 16,
                                      color: syncService.isConnected 
                                          ? Colors.green 
                                          : Colors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      syncService.isConnected 
                                          ? 'Synced' 
                                          : 'Offline',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: syncService.isConnected 
                                            ? Colors.green 
                                            : Colors.orange,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // User profile
                          Consumer<UserManagementService>(
                            builder: (context, userService, child) {
                              return Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: themeService.primaryColor,
                                    child: Text(
                                      userService.currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userService.currentUser?.name ?? 'Business Owner',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        userService.currentUser?.role.displayName ?? 'Owner',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // Theme toggle button
                          IconButton(
                            onPressed: () {
                              final newMode = themeService.themeMode == AppThemeMode.dark 
                                  ? AppThemeMode.light 
                                  : AppThemeMode.dark;
                              themeService.setThemeMode(newMode);
                            },
                            icon: Icon(
                              themeService.themeMode == AppThemeMode.dark 
                                  ? Icons.light_mode 
                                  : Icons.dark_mode,
                            ),
                            tooltip: 'Toggle theme',
                          ),
                        ],
                      ),
                    ),
                    
                    // Main content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _screens[_selectedIndex],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}