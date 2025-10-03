// Web Reports Screen - Advanced analytics and reporting for web dashboard

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/theme_service.dart';
import '../../services/inventory_service.dart';
import '../../services/financial_service.dart';
import '../../utils/currency_formatter.dart';

class WebReportsScreen extends StatefulWidget {
  const WebReportsScreen({super.key});

  @override
  State<WebReportsScreen> createState() => _WebReportsScreenState();
}

class _WebReportsScreenState extends State<WebReportsScreen> {
  String selectedPeriod = 'This Month';
  int selectedReportIndex = 0;

  final List<String> periods = [
    'This Week',
    'This Month', 
    'Last 3 Months',
    'This Year',
  ];

  final List<String> reportTypes = [
    'Sales Report',
    'Profit Analysis',
    'Cash Flow',
    'Expense Breakdown',
    'Inventory Turnover',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Report selection and filters
          _buildReportHeader(),
          
          const SizedBox(height: 24),
          
          // Main chart area
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main chart
              Expanded(
                flex: 3,
                child: _buildMainChart(),
              ),
              
              const SizedBox(width: 24),
              
              // Summary cards
              Expanded(
                child: _buildSummaryCards(),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Bottom analysis row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category breakdown
              Expanded(
                child: _buildCategoryBreakdown(),
              ),
              
              const SizedBox(width: 24),
              
              // Trends analysis
              Expanded(
                child: _buildTrendsAnalysis(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportHeader() {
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
          child: Row(
            children: [
              // Report type selection
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Report Type',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      value: reportTypes[selectedReportIndex],
                      isExpanded: true,
                      items: reportTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedReportIndex = reportTypes.indexOf(value);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 24),
              
              // Period selection
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Period',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: selectedPeriod,
                    items: periods.map((period) {
                      return DropdownMenuItem(
                        value: period,
                        child: Text(period),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedPeriod = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              
              const SizedBox(width: 24),
              
              // Export button
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Exporting report...')),
                  );
                },
                icon: const Icon(Icons.file_download),
                label: const Text('Export PDF'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainChart() {
    return Consumer2<ThemeService, FinancialService>(
      builder: (context, themeService, financialService, child) {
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
              Text(
                reportTypes[selectedReportIndex],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 300,
                child: _buildChartForReportType(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChartForReportType() {
    switch (selectedReportIndex) {
      case 0: // Sales Report
        return _buildSalesChart();
      case 1: // Profit Analysis
        return _buildProfitChart();
      case 2: // Cash Flow
        return _buildCashFlowChart();
      case 3: // Expense Breakdown
        return _buildExpenseChart();
      case 4: // Inventory Turnover
        return _buildInventoryChart();
      default:
        return _buildSalesChart();
    }
  }

  Widget _buildSalesChart() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                    if (value.toInt() >= 0 && value.toInt() < months.length) {
                      return Text(months[value.toInt()]);
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    return Text('${value.toInt()}K');
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(6, (index) {
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: (index + 1) * 15.0,
                    color: themeService.primaryColor,
                    width: 20,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(4),
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildProfitChart() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return LineChart(
          LineChartData(
            gridData: const FlGridData(show: true),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                    if (value.toInt() >= 0 && value.toInt() < months.length) {
                      return Text(months[value.toInt()]);
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    return Text('${value.toInt()}%');
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: const [
                  FlSpot(0, 20),
                  FlSpot(1, 25),
                  FlSpot(2, 18),
                  FlSpot(3, 30),
                  FlSpot(4, 35),
                  FlSpot(5, 28),
                ],
                isCurved: true,
                color: themeService.primaryColor,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: themeService.primaryColor.withValues(alpha: 0.2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCashFlowChart() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return LineChart(
          LineChartData(
            gridData: const FlGridData(show: true),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = ['Week 1', 'Week 2', 'Week 3', 'Week 4'];
                    if (value.toInt() >= 0 && value.toInt() < days.length) {
                      return Text(days[value.toInt()]);
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    return Text('${value.toInt()}K');
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              // Income line
              LineChartBarData(
                spots: const [
                  FlSpot(0, 50),
                  FlSpot(1, 60),
                  FlSpot(2, 45),
                  FlSpot(3, 70),
                ],
                isCurved: true,
                color: Colors.green,
                barWidth: 3,
                dotData: const FlDotData(show: false),
              ),
              // Expense line
              LineChartBarData(
                spots: const [
                  FlSpot(0, 30),
                  FlSpot(1, 35),
                  FlSpot(2, 40),
                  FlSpot(3, 32),
                ],
                isCurved: true,
                color: Colors.red,
                barWidth: 3,
                dotData: const FlDotData(show: false),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpenseChart() {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 40,
            sections: [
              PieChartSectionData(
                color: Colors.blue,
                value: 40,
                title: '40%',
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: Colors.orange,
                value: 30,
                title: '30%',
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: Colors.green,
                value: 20,
                title: '20%',
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: Colors.red,
                value: 10,
                title: '10%',
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInventoryChart() {
    return Consumer<InventoryService>(
      builder: (context, inventoryService, child) {
        return Consumer<ThemeService>(
          builder: (context, themeService, child) {
            return BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final categories = ['Electronics', 'Clothing', 'Books', 'Food'];
                        if (value.toInt() >= 0 && value.toInt() < categories.length) {
                          return Text(categories[value.toInt()]);
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()}');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(4, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: (index + 1) * 20.0,
                        color: themeService.primaryColor,
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryCards() {
    return Consumer2<InventoryService, FinancialService>(
      builder: (context, inventoryService, financialService, child) {
        return Column(
          children: [
            _buildSummaryCard(
              title: 'Total Revenue',
              value: (250000.0).toPKR(),
              icon: Icons.trending_up,
              color: Colors.green,
              change: '+15%',
            ),
            const SizedBox(height: 16),
            _buildSummaryCard(
              title: 'Total Expenses',
              value: (150000.0).toPKR(),
              icon: Icons.trending_down,
              color: Colors.red,
              change: '+8%',
            ),
            const SizedBox(height: 16),
            _buildSummaryCard(
              title: 'Net Profit',
              value: (100000.0).toPKR(),
              icon: Icons.account_balance,
              color: Colors.blue,
              change: '+22%',
            ),
            const SizedBox(height: 16),
            _buildSummaryCard(
              title: 'Stock Value',
              value: inventoryService.totalStockValue.toPKR(),
              icon: Icons.inventory,
              color: Colors.orange,
              change: '+5%',
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String change,
  }) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: themeService.themeMode == AppThemeMode.dark 
                ? const Color(0xFF2C2C2C) 
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      change,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryBreakdown() {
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
                'Category Breakdown',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildCategoryItem('Office Supplies', 40, Colors.blue),
              _buildCategoryItem('Utilities', 25, Colors.orange),
              _buildCategoryItem('Marketing', 20, Colors.green),
              _buildCategoryItem('Transport', 15, Colors.red),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(String category, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '${percentage.toInt()}%',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsAnalysis() {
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
                'Trends Analysis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildTrendItem(
                icon: Icons.trending_up,
                title: 'Sales Growth',
                value: '+15%',
                subtitle: 'Compared to last month',
                color: Colors.green,
              ),
              _buildTrendItem(
                icon: Icons.inventory_2,
                title: 'Stock Turnover',
                value: '2.3x',
                subtitle: 'Monthly turnover ratio',
                color: Colors.blue,
              ),
              _buildTrendItem(
                icon: Icons.account_balance,
                title: 'Profit Margin',
                value: '+8%',
                subtitle: 'Improved efficiency',
                color: Colors.orange,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendItem({
    required IconData icon,
    required String title,
    required String value,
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
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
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
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}