// Advanced Credit/Debit Management Screen - اُدھار کا حساب اور payments

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/financial_models.dart';
import '../../models/enums.dart';
import '../../services/financial_service.dart';
import '../../services/user_management_service.dart';
import '../../services/collaboration_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/currency_formatter.dart';

class CreditDebitManagementScreen extends StatefulWidget {
  const CreditDebitManagementScreen({Key? key}) : super(key: key);

  @override
  State<CreditDebitManagementScreen> createState() => _CreditDebitManagementScreenState();
}

class _CreditDebitManagementScreenState extends State<CreditDebitManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _filterType = 'All'; // All, Receivables, Payables, Overdue

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Initialize financial service if not already done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FinancialService>(context, listen: false).initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 Credit/Debit Management'),
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.account_balance), text: 'Accounts'),
            Tab(icon: Icon(Icons.payment), text: 'Transactions'),
            Tab(icon: Icon(Icons.notifications), text: 'Reminders'),
            Tab(icon: Icon(Icons.analytics), text: 'Analytics'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _canManageAccounts() ? _addNewAccount : null,
            tooltip: 'Add Account',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuSelection,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'send_reminders',
                child: ListTile(
                  leading: Icon(Icons.send),
                  title: Text('Send Reminders'),
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: ListTile(
                  leading: Icon(Icons.file_download),
                  title: Text('Export Data'),
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Payment Settings'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<FinancialService>(
        builder: (context, financialService, child) {
          if (financialService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAccountsTab(financialService),
              _buildTransactionsTab(financialService),
              _buildRemindersTab(financialService),
              _buildAnalyticsTab(financialService),
            ],
          );
        },
      ),
      floatingActionButton: _canManageAccounts()
          ? FloatingActionButton(
              onPressed: _addNewAccount,
              child: const Icon(Icons.add),
              tooltip: 'Add Account',
            )
          : null,
    );
  }

  Widget _buildAccountsTab(FinancialService financialService) {
    List<CreditDebitAccount> accounts = financialService.accounts;

    // Apply filters
    switch (_filterType) {
      case 'Receivables':
        accounts = accounts.where((a) => a.currentBalance > 0).toList();
        break;
      case 'Payables':
        accounts = accounts.where((a) => a.currentBalance < 0).toList();
        break;
      case 'Overdue':
        accounts = financialService.overdueAccounts;
        break;
    }

    if (_searchController.text.isNotEmpty) {
      accounts = financialService.searchAccounts(_searchController.text);
    }

    return Column(
      children: [
        _buildFilterBar(),
        _buildAccountSummaryCards(financialService),
        Expanded(
          child: accounts.isEmpty
              ? _buildEmptyState('No accounts found')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: accounts.length,
                  itemBuilder: (context, index) => _buildAccountCard(accounts[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['All', 'Receivables', 'Payables', 'Overdue']
              .map((filter) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: _filterType == filter,
                      onSelected: (selected) {
                        setState(() {
                          _filterType = filter;
                        });
                      },
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildAccountSummaryCards(FinancialService financialService) {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              'Receivables',
              financialService.totalReceivables.toPKR(),
              'Money to receive',
              Icons.trending_up,
              Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryCard(
              'Payables',
              financialService.totalPayables.toPKR(),
              'Money to pay',
              Icons.trending_down,
              Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryCard(
              'Overdue',
              financialService.overdueAccounts.length.toString(),
              'Accounts overdue',
              Icons.warning,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(CreditDebitAccount account) {
    final isReceivable = account.currentBalance > 0;
    final isOverdue = account.isOverdue;
    final isCreditExceeded = account.isCreditExceeded;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOverdue
              ? Colors.red
              : isReceivable
                  ? Colors.green
                  : Colors.blue,
          child: Text(
            account.partyName.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                account.partyName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (isOverdue) ...[
              const Icon(Icons.warning, color: Colors.red, size: 16),
              const SizedBox(width: 4),
            ],
            if (isCreditExceeded) ...[
              const Icon(Icons.error, color: Colors.orange, size: 16),
              const SizedBox(width: 4),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Balance: ${account.currentBalance.abs().toPKR()} ${isReceivable ? '(Receivable)' : '(Payable)'}',
              style: TextStyle(
                color: isReceivable ? Colors.green : Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text('Credit Limit: ${account.creditLimit.toPKR()}'),
            Text('Available: ${account.availableCredit.toPKR()}'),
            if (isOverdue) 
              Text(
                'Overdue: ${account.daysOverdue} days',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleAccountAction(value, account),
          itemBuilder: (context) => [
            if (_canManageAccounts()) ...[
              const PopupMenuItem(
                value: 'add_transaction',
                child: ListTile(
                  leading: Icon(Icons.add),
                  title: Text('Add Transaction'),
                ),
              ),
              const PopupMenuItem(
                value: 'send_reminder',
                child: ListTile(
                  leading: Icon(Icons.send),
                  title: Text('Send Reminder'),
                ),
              ),
              const PopupMenuItem(
                value: 'whatsapp',
                child: ListTile(
                  leading: Icon(Icons.message),
                  title: Text('WhatsApp'),
                ),
              ),
            ],
            const PopupMenuItem(
              value: 'history',
              child: ListTile(
                leading: Icon(Icons.history),
                title: Text('View History'),
              ),
            ),
            const PopupMenuItem(
              value: 'details',
              child: ListTile(
                leading: Icon(Icons.info),
                title: Text('View Details'),
              ),
            ),
            if (_canManageAccounts())
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Edit Account'),
                ),
              ),
          ],
        ),
        onTap: () => _showAccountDetails(account),
      ),
    );
  }

  Widget _buildTransactionsTab(FinancialService financialService) {
    List<CreditDebitTransaction> allTransactions = [];
    
    // Collect all transactions from all accounts
    for (final account in financialService.accounts) {
      allTransactions.addAll(account.transactions);
    }
    
    // Sort by timestamp descending
    allTransactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return allTransactions.isEmpty
        ? _buildEmptyState('No transactions found')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allTransactions.length,
            itemBuilder: (context, index) => _buildTransactionCard(allTransactions[index], financialService),
          );
  }

  Widget _buildTransactionCard(CreditDebitTransaction transaction, FinancialService financialService) {
    final account = financialService.getAccountById(transaction.accountId);
    if (account == null) return const SizedBox.shrink();

    Color statusColor;
    IconData statusIcon;
    
    switch (transaction.status) {
      case 'paid':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'overdue':
        statusColor = Colors.red;
        statusIcon = Icons.warning;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor),
        title: Text(
          '${transaction.type.toUpperCase()}: ${transaction.amount.toPKR()}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Party: ${account.partyName}'),
            Text('Description: ${transaction.description}'),
            Text('Due: ${transaction.dueDate.toString().split(' ')[0]}'),
            if (transaction.paidDate != null)
              Text('Paid: ${transaction.paidDate!.toString().split(' ')[0]}'),
            Text('Status: ${transaction.status.toUpperCase()}', 
                 style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: transaction.status == 'pending'
            ? IconButton(
                icon: const Icon(Icons.payment, color: Colors.green),
                onPressed: () => _markTransactionAsPaid(transaction, account),
                tooltip: 'Mark as Paid',
              )
            : null,
      ),
    );
  }

  Widget _buildRemindersTab(FinancialService financialService) {
    final reminders = financialService.paymentReminders;

    return reminders.isEmpty
        ? _buildEmptyState('No payment reminders')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reminders.length,
            itemBuilder: (context, index) => _buildReminderCard(reminders[index]),
          );
  }

  Widget _buildReminderCard(PaymentReminder reminder) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: reminder.isSent ? Colors.green[50] : null,
      child: ListTile(
        leading: Icon(
          reminder.isSent ? Icons.check_circle : Icons.schedule_send,
          color: reminder.isSent ? Colors.green : Colors.orange,
        ),
        title: Text(
          '${reminder.partyName} - ${reminder.amount.toPKR()}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Due Date: ${reminder.dueDate.toString().split(' ')[0]}'),
            Text('Scheduled: ${reminder.scheduledDate.toString().split(' ')[0]}'),
            Text('Type: ${reminder.reminderType.toUpperCase()}'),
            if (reminder.isSent && reminder.sentDate != null)
              Text('Sent: ${reminder.sentDate!.toString().split(' ')[0]}',
                   style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: !reminder.isSent
            ? IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _sendReminderNow(reminder),
                tooltip: 'Send Now',
              )
            : null,
      ),
    );
  }

  Widget _buildAnalyticsTab(FinancialService financialService) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    final monthlyAnalysis = financialService.getProfitAnalysis(startOfMonth, endOfMonth);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Financial Summary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildAnalyticsRow('Total Revenue', monthlyAnalysis.totalRevenue.toPKR()),
                  _buildAnalyticsRow('Total Expenses', monthlyAnalysis.totalExpenses.toPKR()),
                  _buildAnalyticsRow('Net Profit', monthlyAnalysis.netProfit.toPKR()),
                  _buildAnalyticsRow('Profit Margin', '${monthlyAnalysis.profitMargin.toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Account Status Distribution',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildAnalyticsRow('Total Accounts', financialService.accounts.length.toString()),
                  _buildAnalyticsRow('Receivable Accounts', 
                      financialService.getAccountsByBalance(true).length.toString()),
                  _buildAnalyticsRow('Payable Accounts', 
                      financialService.getAccountsByBalance(false).length.toString()),
                  _buildAnalyticsRow('Overdue Accounts', 
                      financialService.overdueAccounts.length.toString()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Payment Summary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildAnalyticsRow('Total Receivables', 
                      financialService.totalReceivables.toPKR()),
                  _buildAnalyticsRow('Total Payables', 
                      financialService.totalPayables.toPKR()),
                  _buildAnalyticsRow('Pending Reminders', 
                      financialService.pendingReminders.length.toString()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  bool _canManageAccounts() {
    return context.read<UserManagementService>()
        .checkPermission(Permission.manageAccounts);
  }

  void _addNewAccount() {
    _showAccountDialog();
  }

  void _showAccountDialog([CreditDebitAccount? account]) {
    showDialog(
      context: context,
      builder: (context) => AccountDialog(account: account),
    ).then((result) {
      if (result == true) {
        setState(() {});
      }
    });
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Accounts'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter party name',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (value) {
            Navigator.of(context).pop();
            setState(() {});
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              Navigator.of(context).pop();
              setState(() {});
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {});
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'send_reminders':
        _sendAllPendingReminders();
        break;
      case 'export':
        _exportFinancialData();
        break;
      case 'settings':
        _showPaymentSettings();
        break;
    }
  }

  void _handleAccountAction(String action, CreditDebitAccount account) {
    switch (action) {
      case 'add_transaction':
        _showTransactionDialog(account);
        break;
      case 'send_reminder':
        _sendPaymentReminder(account);
        break;
      case 'whatsapp':
        _sendWhatsAppReminder(account);
        break;
      case 'history':
        _showAccountHistory(account);
        break;
      case 'details':
        _showAccountDetails(account);
        break;
      case 'edit':
        _showAccountDialog(account);
        break;
    }
  }

  void _showAccountDetails(CreditDebitAccount account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(account.partyName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Current Balance', account.currentBalance.toPKR()),
              _buildDetailRow('Credit Limit', account.creditLimit.toPKR()),
              _buildDetailRow('Available Credit', account.availableCredit.toPKR()),
              _buildDetailRow('Total Transactions', account.transactions.length.toString()),
              _buildDetailRow('Last Transaction', account.lastTransactionDate.toString().split(' ')[0]),
              if (account.isOverdue)
                _buildDetailRow('Days Overdue', account.daysOverdue.toString(),
                    valueColor: Colors.red),
              if (account.isCreditExceeded)
                _buildDetailRow('Status', 'Credit Exceeded', valueColor: Colors.orange),
            ],
          ),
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

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showTransactionDialog(CreditDebitAccount account) {
    showDialog(
      context: context,
      builder: (context) => TransactionDialog(account: account),
    ).then((result) {
      if (result == true) {
        setState(() {});
      }
    });
  }

  void _sendPaymentReminder(CreditDebitAccount account) async {
    // Create and send a payment reminder
    final reminder = PaymentReminder(
      id: '${account.id}_${DateTime.now().millisecondsSinceEpoch}',
      accountId: account.id,
      partyName: account.partyName,
      amount: account.currentBalance.abs(),
      dueDate: DateTime.now().add(const Duration(days: 7)),
      reminderType: 'notification',
      scheduledDate: DateTime.now(),
      message: 'Payment reminder for ${account.partyName}: ${account.currentBalance.abs().toPKR()}',
    );

    await context.read<FinancialService>().createCustomPaymentReminder(reminder);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment reminder created')),
    );
  }

  void _sendWhatsAppReminder(CreditDebitAccount account) async {
    // Implementation for WhatsApp reminder
    final whatsappService = WhatsAppService();
    
    // For demo, we'll assume the party has a phone number
    // In a real app, you'd store this in the party/account data
    const phoneNumber = '+92 300 1234567';
    
    final success = await whatsappService.sendPaymentReminderViaWhatsApp(
      phoneNumber: phoneNumber,
      customerName: account.partyName,
      amount: account.currentBalance.abs(),
      dueDate: DateTime.now().add(const Duration(days: 3)),
      invoiceNumber: 'ACC-${account.id}',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success 
            ? 'WhatsApp reminder sent successfully' 
            : 'Failed to send WhatsApp reminder'),
      ),
    );
  }

  void _showAccountHistory(CreditDebitAccount account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${account.partyName} - Transaction History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: account.transactions.isEmpty
              ? const Center(child: Text('No transactions found'))
              : ListView.builder(
                  itemCount: account.transactions.length,
                  itemBuilder: (context, index) => 
                      _buildTransactionCard(account.transactions[index], context.read<FinancialService>()),
                ),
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

  void _markTransactionAsPaid(CreditDebitTransaction transaction, CreditDebitAccount account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Paid'),
        content: Text('Mark payment of ${transaction.amount.toPKR()} as received?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Create a payment transaction
              final paymentTransaction = CreditDebitTransaction(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                accountId: account.id,
                type: 'payment',
                amount: transaction.amount,
                description: 'Payment received for ${transaction.description}',
                dueDate: DateTime.now(),
                paidDate: DateTime.now(),
                status: 'paid',
                createdAt: DateTime.now(),
              );

              await context.read<FinancialService>().addTransaction(
                account.id,
                paymentTransaction,
              );

              // Record team activity
              await context.read<CollaborationService>().recordActivity(
                activityType: ActivityType.invoiceUpdated,
                entity: 'payment',
                entityId: paymentTransaction.id,
                description: 'Payment received from ${account.partyName}: ${transaction.amount.toPKR()}',
                isImportant: true,
              );

              Navigator.of(context).pop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Transaction marked as paid')),
              );
            },
            child: const Text('Mark Paid'),
          ),
        ],
      ),
    );
  }

  void _sendReminderNow(PaymentReminder reminder) async {
    // Send the reminder immediately
    await context.read<FinancialService>().markReminderAsSent(reminder.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder sent')),
    );
  }

  void _sendAllPendingReminders() {
    // Implementation for sending all pending reminders
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sending all pending reminders...')),
    );
  }

  void _exportFinancialData() {
    // Implementation for exporting financial data
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon')),
    );
  }

  void _showPaymentSettings() {
    // Implementation for payment settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings functionality coming soon')),
    );
  }
}

// Account dialog for adding/editing accounts
class AccountDialog extends StatefulWidget {
  final CreditDebitAccount? account;

  const AccountDialog({Key? key, this.account}) : super(key: key);

  @override
  State<AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<AccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _partyNameController;
  late TextEditingController _creditLimitController;

  @override
  void initState() {
    super.initState();
    
    final account = widget.account;
    _partyNameController = TextEditingController(text: account?.partyName ?? '');
    _creditLimitController = TextEditingController(text: account?.creditLimit.toString() ?? '50000');
  }

  @override
  void dispose() {
    _partyNameController.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.account == null ? 'Add Account' : 'Edit Account'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _partyNameController,
              decoration: const InputDecoration(labelText: 'Party Name *'),
              validator: (value) => value?.isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _creditLimitController,
              decoration: const InputDecoration(labelText: 'Credit Limit (PKR) *'),
              keyboardType: TextInputType.number,
              validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid amount' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveAccount,
          child: Text(widget.account == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _saveAccount() async {
    if (_formKey.currentState!.validate()) {
      final account = CreditDebitAccount(
        id: widget.account?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        partyId: widget.account?.partyId ?? 'party_${DateTime.now().millisecondsSinceEpoch}',
        partyName: _partyNameController.text,
        name: _partyNameController.text, // Using party name as account name
        email: widget.account?.email ?? '', // Default empty email
        phone: widget.account?.phone ?? '', // Default empty phone
        accountType: AccountType.receivable, // Default to receivable
        creditLimit: double.parse(_creditLimitController.text),
        currentBalance: widget.account?.currentBalance ?? 0,
        transactions: widget.account?.transactions ?? [],
        lastTransactionDate: widget.account?.lastTransactionDate,
      );

      final financialService = context.read<FinancialService>();
      final collaborationService = context.read<CollaborationService>();

      if (widget.account == null) {
        await financialService.addCreditDebitAccount(account);
        await collaborationService.recordActivity(
          activityType: ActivityType.userLogin,
          entity: 'account',
          entityId: account.id,
          description: 'Added new account: ${account.partyName}',
          isImportant: true,
        );
      } else {
        await financialService.updateCreditDebitAccount(account);
        await collaborationService.recordActivity(
          activityType: ActivityType.userLogin,
          entity: 'account',
          entityId: account.id,
          description: 'Updated account: ${account.partyName}',
        );
      }

      Navigator.of(context).pop(true);
    }
  }
}

// Transaction dialog for adding transactions
class TransactionDialog extends StatefulWidget {
  final CreditDebitAccount account;

  const TransactionDialog({Key? key, required this.account}) : super(key: key);

  @override
  State<TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<TransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _transactionType = 'credit';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Transaction - ${widget.account.partyName}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _transactionType,
              decoration: const InputDecoration(labelText: 'Transaction Type'),
              items: const [
                DropdownMenuItem(value: 'credit', child: Text('Credit (Money they owe us)')),
                DropdownMenuItem(value: 'debit', child: Text('Debit (Money we owe them)')),
                DropdownMenuItem(value: 'payment', child: Text('Payment (Money received/paid)')),
              ],
              onChanged: (value) => setState(() => _transactionType = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (PKR) *'),
              keyboardType: TextInputType.number,
              validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid amount' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description *'),
              validator: (value) => value?.isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(_dueDate.toString().split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDueDate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveTransaction,
          child: const Text('Add'),
        ),
      ],
    );
  }

  void _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  void _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      final transaction = CreditDebitTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        accountId: widget.account.id,
        type: _transactionType,
        amount: double.parse(_amountController.text),
        description: _descriptionController.text,
        dueDate: _dueDate,
        status: _transactionType == 'payment' ? 'paid' : 'pending',
        paidDate: _transactionType == 'payment' ? DateTime.now() : null,
        createdAt: DateTime.now(),
      );

      await context.read<FinancialService>().addTransaction(
        widget.account.id,
        transaction,
      );

      // Record team activity
      await context.read<CollaborationService>().recordActivity(
        activityType: ActivityType.invoiceCreated,
        entity: 'transaction',
        entityId: transaction.id,
        description: 'Added ${transaction.type} transaction: ${widget.account.partyName} - ${transaction.amount.toPKR()}',
        isImportant: true,
      );

      Navigator.of(context).pop(true);
    }
  }
}