// Web Dashboard Overview - Main analytics screen
// Comprehensive business overview with charts and KPIs

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/theme_service.dart';
import '../../services/inventory_service.dart';
import '../../services/financial_service.dart';
import '../../utils/currency_formatter.dart';

class WebDashboardOverview extends StatefulWidget {
  const WebDashboardOverview({super.key});

  @override
  State<WebDashboardOverview> createState() => _WebDashboardOverviewState();
}

class _WebDashboardOverviewState extends State<WebDashboardOverview> {
  String selectedTimeRange = '30 days';
  
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top KPI Cards
          _buildKPIRow(),
          
          const SizedBox(height: 24),
          
          // Charts Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sales Chart
              Expanded(
                flex: 2,
                child: _buildSalesChart(),
              ),
              const SizedBox(width: 24),
              
              // Top Products
              Expanded(
                child: _buildTopProductsCard(),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Bottom Row - Recent Activities and Alerts
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recent Activities
              Expanded(
                child: _buildRecentActivitiesCard(),
              ),
              const SizedBox(width: 24),
              
              // Alerts and Notifications
              Expanded(
                child: _buildAlertsCard(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKPIRow() {
    return Consumer2<InventoryService, FinancialService>(
      builder: (context, inventoryService, financialService, child) {
        return Row(
          children: [
            Expanded(
              child: _buildKPICard(
                title: 'Total Stock Value',
                value: inventoryService.totalStockValue.toPKR(),
                icon: Icons.inventory,
                color: Colors.blue,
                trend: '+12%',
                isPositive: true,
              ),
            ),
            const SizedBox(width: 16),
            
            Expanded(
              child: _buildKPICard(
                title: 'Receivables',
                value: financialService.totalReceivables.toPKR(),
                icon: Icons.trending_up,
                color: Colors.green,
                trend: '+8%',
                isPositive: true,
              ),
            ),
            const SizedBox(width: 16),
            
            Expanded(
              child: _buildKPICard(
                title: 'Payables',
                value: financialService.totalPayables.toPKR(),
                icon: Icons.trending_down,
                color: Colors.orange,
                trend: '-5%',
                isPositive: false,
              ),
            ),
            const SizedBox(width: 16),
            
            Expanded(
              child: _buildKPICard(
                title: 'Low Stock Items',
                value: '${inventoryService.lowStockProducts.length}',
                icon: Icons.warning,
                color: Colors.red,
                trend: inventoryService.lowStockProducts.isEmpty ? '0' : '+${inventoryService.lowStockProducts.length}',
                isPositive: inventoryService.lowStockProducts.isEmpty,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKPICard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String trend,
    required bool isPositive,
  }) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          padding: const EdgeInsets.all(20),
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPositive 
                          ? Colors.green.withValues(alpha: 0.1) 
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 12,
                          color: isPositive ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          trend,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPositive ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSalesChart() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          padding: const EdgeInsets.all(20),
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
              Row(
                children: [
                  const Text(
                    'Sales Overview',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  DropdownButton<String>(
                    value: selectedTimeRange,
                    items: const [
                      DropdownMenuItem(value: '7 days', child: Text('7 days')),
                      DropdownMenuItem(value: '30 days', child: Text('30 days')),
                      DropdownMenuItem(value: '90 days', child: Text('90 days')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedTimeRange = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 300,
                child: LineChart(
                  _buildLineChartData(themeService),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  LineChartData _buildLineChartData(ThemeService themeService) {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 1,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withValues(alpha: 0.2),
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: Colors.grey.withValues(alpha: 0.2),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              const style = TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              );
              switch (value.toInt()) {
                case 1:
                  return const Text('Mon', style: style);
                case 3:
                  return const Text('Wed', style: style);
                case 5:
                  return const Text('Fri', style: style);
                case 7:
                  return const Text('Sun', style: style);
              }
              return const Text('', style: style);
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) {
              return Text(
                '${value.toInt()}K',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            },
            reservedSize: 42,
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      minX: 0,
      maxX: 7,
      minY: 0,
      maxY: 6,
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 3),
            FlSpot(1, 1),
            FlSpot(2, 4),
            FlSpot(3, 3),
            FlSpot(4, 5),
            FlSpot(5, 2),
            FlSpot(6, 4),
            FlSpot(7, 3.5),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: [
              themeService.primaryColor,
              themeService.primaryColor.withValues(alpha: 0.3),
            ],
          ),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                themeService.primaryColor.withValues(alpha: 0.3),
                themeService.primaryColor.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopProductsCard() {
    return Consumer<InventoryService>(
      builder: (context, inventoryService, child) {
        final topProducts = inventoryService.products.take(5).toList();
        
        return Consumer<ThemeService>(
          builder: (context, themeService, child) {
            return Container(
              padding: const EdgeInsets.all(20),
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
                  const Text(
                    'Top Products',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...topProducts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final product = entry.value;
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _getProductRankColor(index),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Stock: ${product.currentStock}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            product.sellingPrice.toPKR(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (topProducts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text(
                          'No products available',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRecentActivitiesCard() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          padding: const EdgeInsets.all(20),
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
              const Text(
                'Recent Activities',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildActivityItem(
                icon: Icons.receipt,
                title: 'New invoice created',
                subtitle: 'Invoice #001 for Customer XYZ',
                time: '2 hours ago',
              ),
              _buildActivityItem(
                icon: Icons.inventory,
                title: 'Stock updated',
                subtitle: 'Product ABC stock increased by 50',
                time: '4 hours ago',
              ),
              _buildActivityItem(
                icon: Icons.payment,
                title: 'Payment received',
                subtitle: 'PKR 25,000 from Customer DEF',
                time: '6 hours ago',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertsCard() {
    return Consumer2<InventoryService, FinancialService>(
      builder: (context, inventoryService, financialService, child) {
        return Consumer<ThemeService>(
          builder: (context, themeService, child) {
            return Container(
              padding: const EdgeInsets.all(20),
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
                  const Text(
                    'Alerts & Notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  if (inventoryService.lowStockProducts.isNotEmpty)
                    _buildAlertItem(
                      icon: Icons.warning,
                      title: 'Low Stock Alert',
                      subtitle: '${inventoryService.lowStockProducts.length} products running low',
                      color: Colors.orange,
                    ),
                  
                  if (financialService.overdueAccounts.isNotEmpty)
                    _buildAlertItem(
                      icon: Icons.schedule,
                      title: 'Overdue Payments',
                      subtitle: '${financialService.overdueAccounts.length} accounts overdue',
                      color: Colors.red,
                    ),
                  
                  _buildAlertItem(
                    icon: Icons.cloud_done,
                    title: 'Data Synced',
                    subtitle: 'Last sync: 30 minutes ago',
                    color: Colors.green,
                  ),
                  
                  if (inventoryService.lowStockProducts.isEmpty && 
                      financialService.overdueAccounts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text(
                          'No alerts at this time',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getProductRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey;
      case 2:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }
}