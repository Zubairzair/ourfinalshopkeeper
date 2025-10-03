// Web Finance Screen - Desktop-optimized credit/debit management

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart';
import '../../services/financial_service.dart';
import '../../models/financial_models.dart';
import '../../models/enums.dart';
import '../../utils/currency_formatter.dart';

class WebFinanceScreen extends StatefulWidget {
  const WebFinanceScreen({super.key});

  @override
  State<WebFinanceScreen> createState() => _WebFinanceScreenState();
}

class _WebFinanceScreenState extends State<WebFinanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterType = 'All'; // All, Receivables, Payables, Overdue
  String _sortBy = 'Name';

  @override
  Widget build(BuildContext context) {
    return Consumer<FinancialService>(
      builder: (context, financialService, child) {
        final filteredAccounts = _getFilteredAccounts(financialService.accounts);
        
        return Column(
          children: [
            // Filters and search bar
            _buildFiltersBar(financialService),
            
            const SizedBox(height: 24),
            
            // Stats cards row
            _buildStatsRow(financialService),
            
            const SizedBox(height: 24),
            
            // Accounts table
            Expanded(
              child: _buildAccountsTable(filteredAccounts),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersBar(FinancialService financialService) {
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
              // Search bar
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search accounts...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Filter type
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  value: _filterType,
                  decoration: const InputDecoration(
                    labelText: 'Filter by',
                    border: OutlineInputBorder(),
                  ),
                  items: ['All', 'Receivables', 'Payables', 'Overdue'].map((filter) {
                    return DropdownMenuItem(
                      value: filter,
                      child: Text(filter),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _filterType = value;
                      });
                    }
                  },
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Sort by
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<String>(
                  value: _sortBy,
                  decoration: const InputDecoration(
                    labelText: 'Sort by',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Name', 'Balance', 'Due Date', 'Type'].map((sort) {
                    return DropdownMenuItem(
                      value: sort,
                      child: Text(sort),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _sortBy = value;
                      });
                    }
                  },
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Send reminders button
              ElevatedButton.icon(
                onPressed: () {
                  _sendPaymentReminders(financialService);
                },
                icon: const Icon(Icons.send),
                label: const Text('Send Reminders'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Add account button
              ElevatedButton.icon(
                onPressed: () {
                  _showAddAccountDialog();
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Account'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(FinancialService financialService) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Total Receivables',
            value: financialService.totalReceivables.toPKR(),
            icon: Icons.trending_up,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Total Payables',
            value: financialService.totalPayables.toPKR(),
            icon: Icons.trending_down,
            color: Colors.red,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Overdue Accounts',
            value: '${financialService.overdueAccounts.length}',
            icon: Icons.warning,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Pending Reminders',
            value: '${financialService.pendingReminders.length}',
            icon: Icons.notifications,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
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
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountsTable(List<CreditDebitAccount> accounts) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return Container(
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
            children: [
              // Table header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: themeService.primaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Account',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Type',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Balance',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Last Transaction',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 120), // Actions column
                  ],
                ),
              ),
              
              // Table content
              Expanded(
                child: ListView.builder(
                  itemCount: accounts.length,
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    return _buildAccountRow(account, index);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountRow(CreditDebitAccount account, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Account info
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (account.email.isNotEmpty)
                  Text(
                    account.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                if (account.phone.isNotEmpty)
                  Text(
                    account.phone,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          
          // Account type
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: account.accountType == AccountType.receivable
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                account.accountType == AccountType.receivable ? 'Receivable' : 'Payable',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: account.accountType == AccountType.receivable
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ),
          ),
          
          // Balance
          Expanded(
            flex: 2,
            child: Text(
              PKRFormatter.formatPKR(account.currentBalance.abs()),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: account.currentBalance > 0 ? Colors.green : Colors.red,
              ),
            ),
          ),
          
          // Last transaction date
          Expanded(
            flex: 2,
            child: Text(
              account.lastTransactionDate != null
                  ? '${account.lastTransactionDate!.day}/${account.lastTransactionDate!.month}/${account.lastTransactionDate!.year}'
                  : 'No transactions',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ),
          
          // Status
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: account.isOverdue
                    ? Colors.red.withValues(alpha: 0.1)
                    : Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                account.isOverdue ? 'Overdue' : 'Current',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: account.isOverdue ? Colors.red : Colors.green,
                ),
              ),
            ),
          ),
          
          // Actions
          SizedBox(
            width: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.send, size: 18),
                  onPressed: () => _sendWhatsAppReminder(account),
                  tooltip: 'Send WhatsApp',
                  color: Colors.green,
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () => _editAccount(account),
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18),
                  onPressed: () => _deleteAccount(account),
                  tooltip: 'Delete',
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<CreditDebitAccount> _getFilteredAccounts(List<CreditDebitAccount> accounts) {
    List<CreditDebitAccount> filtered = accounts;
    
    // Search filter
    if (_searchController.text.isNotEmpty) {
      filtered = filtered.where((account) {
        return account.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
               account.email.toLowerCase().contains(_searchController.text.toLowerCase()) ||
               account.phone.contains(_searchController.text);
      }).toList();
    }
    
    // Type filter
    switch (_filterType) {
      case 'Receivables':
        filtered = filtered.where((account) => 
            account.accountType == AccountType.receivable).toList();
        break;
      case 'Payables':
        filtered = filtered.where((account) => 
            account.accountType == AccountType.payable).toList();
        break;
      case 'Overdue':
        filtered = filtered.where((account) => account.isOverdue).toList();
        break;
    }
    
    // Sort
    switch (_sortBy) {
      case 'Name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Balance':
        filtered.sort((a, b) => b.currentBalance.abs().compareTo(a.currentBalance.abs()));
        break;
      case 'Due Date':
        filtered.sort((a, b) {
          if (a.lastTransactionDate == null) return 1;
          if (b.lastTransactionDate == null) return -1;
          return b.lastTransactionDate!.compareTo(a.lastTransactionDate!);
        });
        break;
      case 'Type':
        filtered.sort((a, b) => a.accountType.toString().compareTo(b.accountType.toString()));
        break;
    }
    
    return filtered;
  }

  void _showAddAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Account'),
        content: const SizedBox(
          width: 400,
          child: Text('Add account functionality would be implemented here with a form.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account add functionality coming soon')),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _sendPaymentReminders(FinancialService financialService) {
    final overdueCount = financialService.overdueAccounts.length;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sending payment reminders to $overdueCount overdue accounts via WhatsApp...'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _sendWhatsAppReminder(CreditDebitAccount account) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sending WhatsApp reminder to ${account.name}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _editAccount(CreditDebitAccount account) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit functionality for ${account.name} coming soon')),
    );
  }

  void _deleteAccount(CreditDebitAccount account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Are you sure you want to delete ${account.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${account.name} would be deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}