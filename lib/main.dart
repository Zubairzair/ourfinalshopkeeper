// HisaabPlus PKR Advanced Edition v3.0 - Complete Business Management Solution
// تمام پیشہ ورانہ خصوصیات کے ساتھ PKR ایڈیشن

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

// Import screens
import 'screens/dashboard/enhanced_dashboard.dart';
import 'screens/invoice/advanced_invoice_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/advanced_settings_screen.dart';
import 'screens/inventory/inventory_management_screen.dart';
import 'screens/finance/credit_debit_management_screen.dart';
import 'web_dashboard/main_web_dashboard.dart';

// Import services
import 'services/theme_service.dart';
import 'services/user_management_service.dart';
import 'services/inventory_service.dart';
import 'services/financial_service.dart';
import 'services/cloud_sync_service.dart';
import 'services/offline_service.dart';
import 'services/collaboration_service.dart';
import 'services/notification_service.dart';
import 'services/whatsapp_service.dart';
import 'services/audit_service.dart';

// Import providers (backward compatibility)
import 'providers/invoice_provider.dart';
import 'providers/inventory_provider.dart';
// import 'providers/party_provider.dart'; // Commented out as mentioned in the original
import 'providers/customer_provider.dart';

// Import models
import 'models/enums.dart';

// Import utilities
import 'utils/currency_formatter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enhanced error handling for production app
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('FlutterError: ${details.toStringShort()}\n${details.exceptionAsString()}');
    }
  };

  // Initialize PKR Currency Formatter with Pakistani formatting
  PKRFormatter.initialize(
    showSymbol: true,
    useThousandSeparator: true,
    decimalPlaces: 0,
  );
  
  // Initialize all advanced services
  await _initializeServices();
  
  if (kDebugMode) {
    debugPrint('🚀 HisaabPlus PKR Advanced Edition v3.0 starting...');
    debugPrint('💰 PKR Currency System initialized');
    debugPrint('⚙️ All advanced services initialized');
  }
  
  runApp(const HisaabPlusAdvancedApp());
}

Future<void> _initializeServices() async {
  try {
    // Initialize core services in proper order
    await ThemeService().initialize();
    await UserManagementService().initialize();
    await InventoryService().initialize();
    await FinancialService().initialize();
    await CloudSyncService().initialize();
    await OfflineService().initialize();
    await CollaborationService().initialize();
    await NotificationService().initialize();
    await WhatsAppService().initialize();
    await AuditService().initialize();
    
    debugPrint('✅ All advanced services initialized successfully');
  } catch (e) {
    debugPrint('❌ Error initializing services: $e');
  }
}

class HisaabPlusAdvancedApp extends StatelessWidget {
  const HisaabPlusAdvancedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Advanced Services
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => UserManagementService()),
        ChangeNotifierProvider(create: (_) => InventoryService()),
        ChangeNotifierProvider(create: (_) => FinancialService()),
        ChangeNotifierProvider(create: (_) => CloudSyncService()),
        ChangeNotifierProvider(create: (_) => OfflineService()),
        ChangeNotifierProvider(create: (_) => CollaborationService()),
        
        // Legacy Providers (for backward compatibility)
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
       // ChangeNotifierProvider(create: (_) => PartyProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          return MaterialApp(
            title: 'HisaabPlus - PKR Advanced Edition v3.0',
            debugShowCheckedModeBanner: false,
            theme: themeService.getLightTheme(),
            darkTheme: themeService.getDarkTheme(),
            themeMode: themeService.getThemeMode(),
            home: const MainNavigationScreen(),
            routes: {
              '/dashboard': (context) => const EnhancedDashboard(),
              '/invoice': (context) => const AdvancedInvoiceScreen(),
              '/inventory': (context) => const InventoryManagementScreen(),
              '/finance': (context) => const CreditDebitManagementScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/advanced_settings': (context) => const AdvancedSettingsScreen(),
              '/web_dashboard': (context) => const MainWebDashboard(),
            },
          );
        },
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const EnhancedDashboard(),
    const AdvancedInvoiceScreen(),
    const InventoryManagementScreen(),
    const CreditDebitManagementScreen(),
    const AdvancedSettingsScreen(),
  ];

  final List<String> _screenTitles = [
    'Enhanced Dashboard',
    'Advanced Invoice',
    'Inventory Management',
    'Credit/Debit Management',
    'Advanced Settings',
  ];

  @override
  void initState() {
    super.initState();
    // Update user activity when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollaborationService>()
          .updateCurrentActivity('Viewing ${_screenTitles[_currentIndex]}');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserManagementService>(
      builder: (context, userService, child) {
        return Scaffold(
          body: _screens[_currentIndex],
          bottomNavigationBar: _buildBottomNavigationBar(userService),
          drawer: _buildAdvancedDrawer(userService),
          // Floating Action Button for quick actions
          floatingActionButton: _buildQuickActionFAB(),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(UserManagementService userService) {
    return NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: (index) {
        if (_canAccessScreen(index, userService)) {
          setState(() {
            _currentIndex = index;
          });
          
          // Update user activity
          context.read<CollaborationService>()
              .updateCurrentActivity('Viewing ${_screenTitles[index]}');
        } else {
          _showAccessDeniedDialog();
        }
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.dashboard),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        const NavigationDestination(
          icon: Icon(Icons.receipt_long),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Invoice',
        ),
        const NavigationDestination(
          icon: Icon(Icons.inventory),
          selectedIcon: Icon(Icons.inventory),
          label: 'Inventory',
        ),
        const NavigationDestination(
          icon: Icon(Icons.account_balance),
          selectedIcon: Icon(Icons.account_balance),
          label: 'Finance',
        ),
        const NavigationDestination(
          icon: Icon(Icons.settings),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }

  Widget _buildAdvancedDrawer(UserManagementService userService) {
    return Drawer(
      child: ListView(
        children: [
          // Enhanced User Account Header
          Consumer<ThemeService>(
            builder: (context, themeService, child) {
              return UserAccountsDrawerHeader(
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    userService.currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                    style: TextStyle(
                      color: themeService.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
                accountName: Text(
                  userService.currentUser?.name ?? 'Business Owner',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text(userService.currentUser?.email ?? 'owner@business.com'),
                otherAccountsPictures: [
                  Consumer<CollaborationService>(
                    builder: (context, collaborationService, child) {
                      final onlineCount = collaborationService.onlineUsers
                          .where((u) => u.isOnline).length;
                      return CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Text(
                          onlineCount.toString(),
                          style: TextStyle(
                            color: themeService.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeService.primaryColor,
                      themeService.primaryColor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              );
            },
          ),
          
          // Navigation Items
          _buildDrawerItem(
            icon: Icons.dashboard,
            title: 'Enhanced Dashboard',
            subtitle: 'Business overview with analytics',
            onTap: () => _navigateFromDrawer(0),
          ),
          
          _buildDrawerItem(
            icon: Icons.receipt_long,
            title: 'Advanced Invoice',
            subtitle: 'Create professional invoices',
            onTap: () => _navigateFromDrawer(1),
          ),
          
          if (userService.canAccess('inventory'))
            Consumer<InventoryService>(
              builder: (context, inventoryService, child) {
                return _buildDrawerItem(
                  icon: Icons.inventory,
                  title: 'Inventory Management',
                  subtitle: '${inventoryService.products.length} products',
                  trailing: inventoryService.lowStockProducts.isNotEmpty
                      ? Badge(
                          label: Text(inventoryService.lowStockProducts.length.toString()),
                          child: const Icon(Icons.warning, color: Colors.orange),
                        )
                      : null,
                  onTap: () => _navigateFromDrawer(2),
                );
              },
            ),
          
          if (userService.checkPermission(Permission.viewReports))
            Consumer<FinancialService>(
              builder: (context, financialService, child) {
                return _buildDrawerItem(
                  icon: Icons.account_balance,
                  title: 'Credit/Debit Management',
                  subtitle: '${financialService.accounts.length} accounts',
                  trailing: financialService.overdueAccounts.isNotEmpty
                      ? Badge(
                          label: Text(financialService.overdueAccounts.length.toString()),
                          child: const Icon(Icons.warning, color: Colors.red),
                        )
                      : null,
                  onTap: () => _navigateFromDrawer(3),
                );
              },
            ),
          
          const Divider(height: 1),
          
          // System Status Section
          _buildDrawerHeader('System Status'),
          
          // Cloud Sync Status
          Consumer<CloudSyncService>(
            builder: (context, syncService, child) {
              return _buildDrawerItem(
                icon: syncService.isConnected ? Icons.cloud_done : Icons.cloud_off,
                title: 'Cloud Sync',
                subtitle: syncService.isConnected 
                    ? 'Connected to ${syncService.googleDriveAccountEmail}' 
                    : 'Not connected',
                trailing: _buildStatusIcon(syncService.isConnected),
                onTap: () => _showCloudSyncDialog(syncService),
              );
            },
          ),
          
          // Offline Status
          Consumer<OfflineService>(
            builder: (context, offlineService, child) {
              return _buildDrawerItem(
                icon: offlineService.isOnline ? Icons.wifi : Icons.wifi_off,
                title: 'Offline Mode',
                subtitle: offlineService.isOnline 
                    ? 'Online' 
                    : '${offlineService.pendingActionsCount} pending actions',
                trailing: _buildStatusIcon(offlineService.isOnline),
                onTap: offlineService.isOnline 
                    ? () {} // Do nothing when online
                    : () => offlineService.forceSyncPendingActions(),
              );
            },
          ),
          
          // Team Collaboration
          Consumer<CollaborationService>(
            builder: (context, collaborationService, child) {
              final onlineCount = collaborationService.onlineUsers
                  .where((u) => u.isOnline).length;
              final unreadCount = collaborationService.unreadMessagesCount;
              
              return _buildDrawerItem(
                icon: Icons.group,
                title: 'Team Collaboration',
                subtitle: '$onlineCount online • $unreadCount unread messages',
                trailing: unreadCount > 0
                    ? Badge(
                        label: Text(unreadCount.toString()),
                        child: const Icon(Icons.message, color: Colors.blue),
                      )
                    : const Icon(Icons.message_outlined),
                onTap: () => _showTeamMessagesDialog(),
              );
            },
          ),
          
          const Divider(height: 1),
          
          // Settings and Tools
          _buildDrawerHeader('Settings & Tools'),
          
          if (userService.canAccess('settings'))
            _buildDrawerItem(
              icon: Icons.settings_applications,
              title: 'Advanced Settings',
              subtitle: 'App configuration and preferences',
              onTap: () => _navigateFromDrawer(4),
            ),
          
          _buildDrawerItem(
            icon: Icons.message,
            title: 'WhatsApp Integration',
            subtitle: 'Send invoices via WhatsApp',
            onTap: () => _showWhatsAppDialog(),
          ),
          
          _buildDrawerItem(
            icon: Icons.computer,
            title: 'Web Dashboard',
            subtitle: 'Access desktop version',
            onTap: () => Navigator.pushNamed(context, '/web_dashboard'),
          ),
          
          _buildDrawerItem(
            icon: Icons.backup,
            title: 'Backup & Export',
            subtitle: 'Data backup and export tools',
            onTap: () => _showBackupDialog(),
          ),
          
          _buildDrawerItem(
            icon: Icons.info_outline,
            title: 'About PKR Advanced Edition',
            subtitle: 'Version 3.0 - Complete business solution',
            onTap: _showAdvancedAboutDialog,
          ),
          
          const Divider(height: 1),
          
          // Logout
          _buildDrawerItem(
            icon: Icons.logout,
            title: 'Logout',
            subtitle: 'Sign out of your account',
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: _showLogoutDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
      trailing: trailing,
      onTap: () {
        Navigator.of(context).pop(); // Close drawer
        onTap?.call();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildStatusIcon(bool isConnected) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: isConnected ? Colors.green : Colors.red,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget? _buildQuickActionFAB() {
    return Consumer<UserManagementService>(
      builder: (context, userService, child) {
        if (!userService.checkPermission(Permission.createInvoice)) {
          return const SizedBox.shrink(); // Return empty widget instead of null
        }
        
        return FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/invoice'),
          icon: const Icon(Icons.add),
          label: const Text('Quick Invoice'),
          tooltip: 'Create new invoice quickly',
        );
      },
    );
  }

  bool _canAccessScreen(int index, UserManagementService userService) {
    switch (index) {
      case 0: // Dashboard
        return userService.canAccess('dashboard');
      case 1: // Invoice
        return userService.checkPermission(Permission.viewInvoice);
      case 2: // Inventory
        return userService.canAccess('inventory');
      case 3: // Finance
        return userService.checkPermission(Permission.viewReports);
      case 4: // Settings
        return userService.canAccess('settings');
      default:
        return true;
    }
  }

  void _navigateFromDrawer(int index) {
    if (_canAccessScreen(index, context.read<UserManagementService>())) {
      setState(() => _currentIndex = index);
      context.read<CollaborationService>()
          .updateCurrentActivity('Viewing ${_screenTitles[index]}');
    } else {
      _showAccessDeniedDialog();
    }
  }

  void _showAccessDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🚫 Access Denied'),
        content: const Text('You do not have permission to access this feature. Please contact your administrator.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCloudSyncDialog(CloudSyncService syncService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(syncService.isConnected ? '☁️ Cloud Sync Status' : '❌ Not Connected'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (syncService.isConnected) ...[
              Text('Account: ${syncService.googleDriveAccountEmail}'),
              if (syncService.lastSyncTime != null)
                Text('Last sync: ${syncService.lastSyncTime!.toString().split(' ')[0]}'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => syncService.performManualSync(),
                  icon: const Icon(Icons.sync),
                  label: const Text('Sync Now'),
                ),
              ),
            ] else ...[
              const Text('Connect to Google Drive for automatic data backup and sync across devices.'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/advanced_settings'),
                  icon: const Icon(Icons.settings),
                  label: const Text('Go to Settings'),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTeamMessagesDialog() {
    Navigator.of(context).pushNamed('/advanced_settings');
  }

  void _showWhatsAppDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📱 WhatsApp Integration'),
        content: const Text('Send invoices and payment reminders directly via WhatsApp.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💾 Backup & Export'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Create Backup'),
              onTap: () => context.read<CloudSyncService>().createManualBackup(),
            ),
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Export Data'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export functionality coming soon')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAdvancedAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'HisaabPlus PKR Advanced Edition',
      applicationVersion: '3.0.0',
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.account_balance,
          color: Colors.white,
          size: 32,
        ),
      ),
      children: const [
        Text('🇵🇰 Complete business management solution designed specifically for Pakistani businesses.'),
        SizedBox(height: 16),
        Text('✨ Advanced Features:', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('• 💰 PKR Currency with Pakistani numbering (لاکھ، کروڑ)'),
        Text('• 📦 Advanced Inventory Management with stock tracking & alerts'),
        Text('• 🏦 Credit/Debit Account Management with payment reminders'),
        Text('• 👥 Multi-User System with role-based access control'),
        Text('• ☁️ Cloud Sync with Google Drive automatic backup'),
        Text('• 📱 WhatsApp Integration for invoices & reminders'),
        Text('• 🔄 Offline Mode with automatic sync when online'),
        Text('• 📊 Advanced Analytics & Comprehensive Reporting'),
        Text('• 🎨 Dark/Light Mode Toggle with customizable themes'),
        Text('• 💻 Web Dashboard for computer access'),
        Text('• 🌐 Multi-Device Sync across all platforms'),
        Text('• 🔐 Audit Trail for all business changes'),
        Text('• 🔔 Smart Notifications & Payment Alerts'),
        Text('• 📈 Cash Flow Reports & Profit Analysis'),
        Text('• 🎛️ Customizable Dashboard with widgets'),
        Text('• 👨‍💼 Manager Dashboard with team insights'),
        SizedBox(height: 16),
        Text('Made with ❤️ for Pakistani businesses'),
        Text('Complete Enterprise-level Solution - Version 3.0'),
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<UserManagementService>().logout();
              Navigator.of(context).pop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Logged out successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}