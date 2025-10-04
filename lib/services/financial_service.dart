// Financial service - credit/debit management اور expenses

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/financial_models.dart';
import '../services/audit_service.dart';
import '../services/notification_service.dart';

class FinancialService extends ChangeNotifier {
  static final FinancialService _instance = FinancialService._internal();
  factory FinancialService() => _instance;
  FinancialService._internal();

  List<CreditDebitAccount> _accounts = [];
  List<Expense> _expenses = [];
  List<PaymentReminder> _paymentReminders = [];
  List<CashFlowEntry> _cashFlowEntries = [];
  bool _isLoading = false;

  List<CreditDebitAccount> get accounts => _accounts;
  List<Expense> get expenses => _expenses;
  List<PaymentReminder> get paymentReminders => _paymentReminders;
  List<CashFlowEntry> get cashFlowEntries => _cashFlowEntries;
  bool get isLoading => _isLoading;

  // Analytics getters
  double get totalReceivables => _accounts.where((a) => a.currentBalance > 0).fold(0.0, (double sum, a) => sum + a.currentBalance);
  double get totalPayables => _accounts.where((a) => a.currentBalance < 0).fold(0.0, (double sum, a) => sum + a.currentBalance.abs());
  double get totalExpenses => _expenses.fold(0.0, (double sum, e) => sum + e.amount);
  List<CreditDebitAccount> get overdueAccounts => _accounts.where((a) => a.isOverdue).toList();
  List<PaymentReminder> get pendingReminders => _paymentReminders.where((r) => !r.isSent).toList();

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _loadFromLocal();
    await _checkPaymentReminders();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load accounts
      final accountsJson = prefs.getString('credit_debit_accounts');
      if (accountsJson != null) {
        final List<dynamic> accountsList = jsonDecode(accountsJson);
        _accounts = accountsList.map((json) => CreditDebitAccount.fromJson(json)).toList();
      }
      
      // Load expenses
      final expensesJson = prefs.getString('expenses');
      if (expensesJson != null) {
        final List<dynamic> expensesList = jsonDecode(expensesJson);
        _expenses = expensesList.map((json) => Expense.fromJson(json)).toList();
      }
      
      // Load payment reminders
      final remindersJson = prefs.getString('payment_reminders');
      if (remindersJson != null) {
        final List<dynamic> remindersList = jsonDecode(remindersJson);
        _paymentReminders = remindersList.map((json) => PaymentReminder.fromJson(json)).toList();
      }
      
      // Load cash flow entries
      final cashFlowJson = prefs.getString('cash_flow_entries');
      if (cashFlowJson != null) {
        final List<dynamic> cashFlowList = jsonDecode(cashFlowJson);
        _cashFlowEntries = cashFlowList.map((json) => CashFlowEntry.fromJson(json)).toList();
      }
      
    } catch (e) {
      debugPrint('Error loading financial data: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('credit_debit_accounts', jsonEncode(_accounts.map((a) => a.toJson()).toList()));
      await prefs.setString('expenses', jsonEncode(_expenses.map((e) => e.toJson()).toList()));
      await prefs.setString('payment_reminders', jsonEncode(_paymentReminders.map((r) => r.toJson()).toList()));
      await prefs.setString('cash_flow_entries', jsonEncode(_cashFlowEntries.map((c) => c.toJson()).toList()));
      
    } catch (e) {
      debugPrint('Error saving financial data: $e');
    }
  }

  // Credit/Debit Account Management
  Future<void> addCreditDebitAccount(CreditDebitAccount account) async {
    _accounts.add(account);
    await _saveToLocal();
    
    // Log audit trail
    await AuditService().logAction(
      action: 'create',
      entity: 'credit_account',
      entityId: account.id,
      newData: account.toJson(),
    );
    
    notifyListeners();
  }

  Future<void> updateCreditDebitAccount(CreditDebitAccount updatedAccount) async {
    final index = _accounts.indexWhere((a) => a.id == updatedAccount.id);
    if (index != -1) {
      final oldAccount = _accounts[index];
      _accounts[index] = updatedAccount;
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'update',
        entity: 'credit_account',
        entityId: updatedAccount.id,
        oldData: oldAccount.toJson(),
        newData: updatedAccount.toJson(),
      );
      
      notifyListeners();
    }
  }

  Future<void> addTransaction(String accountId, CreditDebitTransaction transaction) async {
    final accountIndex = _accounts.indexWhere((a) => a.id == accountId);
    if (accountIndex != -1) {
      final account = _accounts[accountIndex];
      final updatedTransactions = List<CreditDebitTransaction>.from(account.transactions);
      updatedTransactions.add(transaction);
      
      // Update account balance
      double newBalance = account.currentBalance;
      if (transaction.type == 'credit') {
        newBalance += transaction.amount;
      } else if (transaction.type == 'debit') {
        newBalance -= transaction.amount;
      } else if (transaction.type == 'payment') {
        newBalance -= transaction.amount;
      }
      
      final updatedAccount = CreditDebitAccount(
        id: account.id,
        partyId: account.partyId,
        partyName: account.partyName,
        name: account.name,
        email: account.email,
        phone: account.phone,
        accountType: account.accountType,
        creditLimit: account.creditLimit,
        currentBalance: newBalance,
        transactions: updatedTransactions,
        lastTransactionDate: DateTime.now(),
        daysOverdue: account.daysOverdue,
        isActive: account.isActive,
      );
      
      await updateCreditDebitAccount(updatedAccount);
      
      // Add to cash flow
      await addCashFlowEntry(CashFlowEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: transaction.type == 'credit' ? 'income' : 'expense',
        category: 'Account Transaction',
        description: '${account.partyName}: ${transaction.description}',
        amount: transaction.amount,
        date: DateTime.now(),
        referenceId: transaction.id,
        source: 'account',
      ));
      
      // Create payment reminder if needed
      if (transaction.type == 'credit' && transaction.dueDate.isAfter(DateTime.now())) {
        await _createPaymentReminder(accountId, transaction);
      }
    }
  }

  Future<void> _createPaymentReminder(String accountId, CreditDebitTransaction transaction) async {
    final account = _accounts.firstWhere((a) => a.id == accountId);
    
    final reminder = PaymentReminder(
      id: '${accountId}_${transaction.id}',
      accountId: accountId,
      partyName: account.partyName,
      amount: transaction.amount,
      dueDate: transaction.dueDate,
      reminderType: 'notification',
      scheduledDate: transaction.dueDate.subtract(const Duration(days: 1)),
      message: 'Payment reminder: Rs. ${transaction.amount.toStringAsFixed(0)} due tomorrow for ${account.partyName}',
    );
    
    _paymentReminders.add(reminder);
    await _saveToLocal();
  }

  // Expense Management
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    await _saveToLocal();
    
    // Add to cash flow
    await addCashFlowEntry(CashFlowEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'expense',
      category: expense.category.toString().split('.').last,
      description: expense.description,
      amount: expense.amount,
      date: expense.date,
      referenceId: expense.id,
      source: 'expense',
    ));
    
    // Log audit trail
    await AuditService().logAction(
      action: 'create',
      entity: 'expense',
      entityId: expense.id,
      newData: expense.toJson(),
    );
    
    notifyListeners();
  }

  Future<void> updateExpense(Expense updatedExpense) async {
    final index = _expenses.indexWhere((e) => e.id == updatedExpense.id);
    if (index != -1) {
      final oldExpense = _expenses[index];
      _expenses[index] = updatedExpense;
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'update',
        entity: 'expense',
        entityId: updatedExpense.id,
        oldData: oldExpense.toJson(),
        newData: updatedExpense.toJson(),
      );
      
      notifyListeners();
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    final expenseIndex = _expenses.indexWhere((e) => e.id == expenseId);
    if (expenseIndex != -1) {
      final expense = _expenses[expenseIndex];
      _expenses.removeAt(expenseIndex);
      _cashFlowEntries.removeWhere((c) => c.referenceId == expenseId);
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'delete',
        entity: 'expense',
        entityId: expenseId,
        oldData: expense.toJson(),
      );
      
      notifyListeners();
    }
  }

  // Cash Flow Management
  Future<void> addCashFlowEntry(CashFlowEntry entry) async {
    _cashFlowEntries.add(entry);
    await _saveToLocal();
    notifyListeners();
  }

  // Payment Reminders
  Future<void> _checkPaymentReminders() async {
    final now = DateTime.now();
    final todayReminders = _paymentReminders.where((r) => 
        !r.isSent && 
        r.scheduledDate.isBefore(now) &&
        r.dueDate.isAfter(now)
    ).toList();
    
    for (final reminder in todayReminders) {
      await NotificationService().sendPaymentReminder(reminder);
      await markReminderAsSent(reminder.id);
    }
  }

  Future<void> markReminderAsSent(String reminderId) async {
    final index = _paymentReminders.indexWhere((r) => r.id == reminderId);
    if (index != -1) {
      final reminder = _paymentReminders[index];
      _paymentReminders[index] = PaymentReminder(
        id: reminder.id,
        accountId: reminder.accountId,
        partyName: reminder.partyName,
        amount: reminder.amount,
        dueDate: reminder.dueDate,
        reminderType: reminder.reminderType,
        scheduledDate: reminder.scheduledDate,
        isSent: true,
        sentDate: DateTime.now(),
        message: reminder.message,
      );
      
      await _saveToLocal();
    }
  }

  Future<void> createCustomPaymentReminder(PaymentReminder reminder) async {
    _paymentReminders.add(reminder);
    await _saveToLocal();
    notifyListeners();
  }

  // Analytics Methods
  ProfitAnalysis getProfitAnalysis(DateTime startDate, DateTime endDate) {
    final periodCashFlow = _cashFlowEntries.where((c) => 
        c.date.isAfter(startDate) && c.date.isBefore(endDate)
    ).toList();
    
    final totalRevenue = periodCashFlow.where((c) => c.type == 'income').fold(0.0, (sum, c) => sum + c.amount);
    final totalExpenses = periodCashFlow.where((c) => c.type == 'expense').fold(0.0, (sum, c) => sum + c.amount);
    final netProfit = totalRevenue - totalExpenses;
    final profitMargin = totalRevenue > 0 ? (netProfit / totalRevenue) * 100 : 0;
    
    // Category-wise analysis
    final Map<String, double> categoryWiseProfit = {};
    final Map<String, double> productWiseProfit = {};
    
    for (final entry in periodCashFlow) {
      categoryWiseProfit[entry.category] = 
          (categoryWiseProfit[entry.category] ?? 0.0) + 
          (entry.type == 'income' ? entry.amount : -entry.amount);
    }
    
    return ProfitAnalysis(
      startDate: startDate,
      endDate: endDate,
      totalRevenue: totalRevenue,
      totalCosts: 0, // Would need inventory integration
      grossProfit: totalRevenue, // Simplified
      totalExpenses: totalExpenses,
      netProfit: netProfit,
      profitMargin: profitMargin,
      categoryWiseProfit: categoryWiseProfit,
      productWiseProfit: productWiseProfit,
    );
  }

  Map<String, double> getCategoryWiseStockValue() {
    final Map<String, double> categoryValues = {};
    
    for (final product in _products) {
      categoryValues[product.category] = 
          (categoryValues[product.category] ?? 0.0) + product.stockValue.toDouble();
    }
    
    return categoryValues;
  }

  List<CashFlowEntry> getCashFlowForPeriod(DateTime startDate, DateTime endDate) {
    return _cashFlowEntries.where((entry) => 
        entry.date.isAfter(startDate) && entry.date.isBefore(endDate)
{{ ... }}
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double getCashFlowBalance(DateTime startDate, DateTime endDate) {
    final periodEntries = getCashFlowForPeriod(startDate, endDate);
    double balance = 0.0;
    
    for (final entry in periodEntries) {
      if (entry.type == 'income') {
        balance += entry.amount;
      } else {
        balance -= entry.amount;
      }
    }
    
    return balance;
  }

  List<CreditDebitAccount> searchAccounts(String query) {
    if (query.isEmpty) return _accounts;
    
    return _accounts.where((account) {
      return account.partyName.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Expense> searchExpenses(String query) {
    if (query.isEmpty) return _expenses;
    
    return _expenses.where((expense) {
      return expense.description.toLowerCase().contains(query.toLowerCase()) ||
             expense.category.toString().toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  CreditDebitAccount? getAccountById(String id) {
    try {
      return _accounts.firstWhere((account) => account.id == id);
    } catch (e) {
      return null;
    }
  }

  List<CreditDebitAccount> getAccountsByBalance(bool isPositive) {
    return _accounts.where((account) => 
        isPositive ? account.currentBalance > 0 : account.currentBalance < 0
    ).toList();
  }
}