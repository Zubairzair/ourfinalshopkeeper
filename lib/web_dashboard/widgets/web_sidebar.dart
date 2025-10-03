// Web Dashboard Sidebar Navigation
// Professional sidebar for web dashboard

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart';
import '../../services/inventory_service.dart';
import '../../services/financial_service.dart';
import '../../utils/currency_formatter.dart';

class WebSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  
  const WebSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          width: 280,
          decoration: BoxDecoration(
            color: themeService.themeMode == AppThemeMode.dark 
                ? const Color(0xFF2C2C2C) 
                : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Logo and app title
              Container(
                height: 100,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            themeService.primaryColor,
                            themeService.primaryColor.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'HisaabPlus',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Web Dashboard',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1),
              
              // Navigation items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildNavItem(
                      icon: Icons.dashboard,
                      title: 'Dashboard',
                      subtitle: 'Overview & Analytics',
                      index: 0,
                      context: context,
                    ),
                    
                    Consumer<InventoryService>(
                      builder: (context, inventoryService, child) {
                        final lowStockCount = inventoryService.lowStockProducts.length;
                        return _buildNavItem(
                          icon: Icons.inventory_2,
                          title: 'Inventory',
                          subtitle: '${inventoryService.products.length} products',
                          index: 1,
                          context: context,
                          badge: lowStockCount > 0 ? lowStockCount.toString() : null,
                        );
                      },
                    ),
                    
                    Consumer<FinancialService>(
                      builder: (context, financialService, child) {
                        final overdueCount = financialService.overdueAccounts.length;
                        return _buildNavItem(
                          icon: Icons.account_balance_wallet,
                          title: 'Finance',
                          subtitle: 'Accounts & Payments',
                          index: 2,
                          context: context,
                          badge: overdueCount > 0 ? overdueCount.toString() : null,
                        );
                      },
                    ),
                    
                    _buildNavItem(
                      icon: Icons.analytics,
                      title: 'Reports',
                      subtitle: 'Analytics & Reports',
                      index: 3,
                      context: context,
                    ),
                    
                    _buildNavItem(
                      icon: Icons.settings,
                      title: 'Settings',
                      subtitle: 'Configuration',
                      index: 4,
                      context: context,
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1),
              
              // Quick stats section
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Stats',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Consumer2<InventoryService, FinancialService>(
                      builder: (context, inventoryService, financialService, child) {
                        return Column(
                          children: [
                            _buildQuickStat(
                              icon: Icons.inventory,
                              label: 'Products',
                              value: '${inventoryService.products.length}',
                            ),
                            _buildQuickStat(
                              icon: Icons.account_balance,
                              label: 'Total Stock Value',
                              value: inventoryService.totalStockValue.toPKR(),
                            ),
                            _buildQuickStat(
                              icon: Icons.trending_up,
                              label: 'Receivables',
                              value: financialService.totalReceivables.toPKR(),
                            ),
                          ],
                        );
                      },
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

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required int index,
    required BuildContext context,
    String? badge,
  }) {
    final isSelected = selectedIndex == index;
    final themeService = Provider.of<ThemeService>(context);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ListTile(
        leading: Stack(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected 
                    ? themeService.primaryColor.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? themeService.primaryColor 
                    : Colors.grey[600],
                size: 20,
              ),
            ),
            if (badge != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? themeService.primaryColor : null,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        selected: isSelected,
        selectedTileColor: themeService.primaryColor.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        onTap: () => onItemSelected(index),
      ),
    );
  }

  Widget _buildQuickStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}