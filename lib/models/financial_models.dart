// Financial management کے لیے advanced models

import 'enums.dart';

class CreditDebitAccount {
  final String id;
  final String partyId;
  final String partyName;
  final String name; // Account display name
  final String email;
  final String phone;
  final AccountType accountType;
  final double creditLimit;
  final double currentBalance; // Positive = they owe us, Negative = we owe them
  final List<CreditDebitTransaction> transactions;
  final DateTime? lastTransactionDate;
  final int daysOverdue;
  final bool isActive;

  CreditDebitAccount({
    required this.id,
    required this.partyId,
    required this.partyName,
    required this.name,
    required this.email,
    required this.phone,
    required this.accountType,
    required this.creditLimit,
    required this.currentBalance,
    required this.transactions,
    this.lastTransactionDate,
    this.daysOverdue = 0,
    this.isActive = true,
  });

  bool get isOverdue => daysOverdue > 0;
  bool get isCreditExceeded => currentBalance > creditLimit;
  double get availableCredit => creditLimit - currentBalance;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'partyName': partyName,
      'name': name,
      'email': email,
      'phone': phone,
      'accountType': accountType.toString(),
      'creditLimit': creditLimit,
      'currentBalance': currentBalance,
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'lastTransactionDate': lastTransactionDate?.toIso8601String(),
      'daysOverdue': daysOverdue,
      'isActive': isActive,
    };
  }

  factory CreditDebitAccount.fromJson(Map<String, dynamic> json) {
    return CreditDebitAccount(
      id: json['id'],
      partyId: json['partyId'],
      partyName: json['partyName'],
      name: json['name'] ?? json['partyName'], // fallback to partyName
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      accountType: AccountType.values.firstWhere(
        (type) => type.toString() == json['accountType'],
        orElse: () => AccountType.receivable,
      ),
      creditLimit: json['creditLimit'].toDouble(),
      currentBalance: json['currentBalance'].toDouble(),
      transactions: (json['transactions'] as List)
          .map((t) => CreditDebitTransaction.fromJson(t))
          .toList(),
      lastTransactionDate: json['lastTransactionDate'] != null 
          ? DateTime.parse(json['lastTransactionDate'])
          : null,
      daysOverdue: json['daysOverdue'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }
}

class CreditDebitTransaction {
  final String id;
  final String accountId;
  final String type; // 'credit', 'debit', 'payment'
  final double amount;
  final String description;
  final String? referenceId; // invoice id etc
  final DateTime dueDate;
  final DateTime? paidDate;
  final String status; // 'pending', 'paid', 'overdue'
  final DateTime createdAt;

  CreditDebitTransaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.description,
    this.referenceId,
    required this.dueDate,
    this.paidDate,
    required this.status,
    required this.createdAt,
  });

  bool get isPaid => paidDate != null;
  bool get isOverdue => DateTime.now().isAfter(dueDate) && !isPaid;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'type': type,
      'amount': amount,
      'description': description,
      'referenceId': referenceId,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CreditDebitTransaction.fromJson(Map<String, dynamic> json) {
    return CreditDebitTransaction(
      id: json['id'],
      accountId: json['accountId'],
      type: json['type'],
      amount: json['amount'].toDouble(),
      description: json['description'],
      referenceId: json['referenceId'],
      dueDate: DateTime.parse(json['dueDate']),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class PaymentReminder {
  final String id;
  final String accountId;
  final String partyName;
  final double amount;
  final DateTime dueDate;
  final String reminderType; // 'email', 'sms', 'whatsapp'
  final DateTime scheduledDate;
  final bool isSent;
  final DateTime? sentDate;
  final String? message;

  PaymentReminder({
    required this.id,
    required this.accountId,
    required this.partyName,
    required this.amount,
    required this.dueDate,
    required this.reminderType,
    required this.scheduledDate,
    this.isSent = false,
    this.sentDate,
    this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'partyName': partyName,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'reminderType': reminderType,
      'scheduledDate': scheduledDate.toIso8601String(),
      'isSent': isSent,
      'sentDate': sentDate?.toIso8601String(),
      'message': message,
    };
  }

  factory PaymentReminder.fromJson(Map<String, dynamic> json) {
    return PaymentReminder(
      id: json['id'],
      accountId: json['accountId'],
      partyName: json['partyName'],
      amount: json['amount'].toDouble(),
      dueDate: DateTime.parse(json['dueDate']),
      reminderType: json['reminderType'],
      scheduledDate: DateTime.parse(json['scheduledDate']),
      isSent: json['isSent'] ?? false,
      sentDate: json['sentDate'] != null ? DateTime.parse(json['sentDate']) : null,
      message: json['message'],
    );
  }
}

enum ExpenseCategory {
  office,
  utilities,
  marketing,
  travel,
  supplies,
  equipment,
  rent,
  salary,
  insurance,
  maintenance,
  fuel,
  communication,
  legal,
  miscellaneous
}

class Expense {
  final String id;
  final ExpenseCategory category;
  final String description;
  final double amount;
  final DateTime date;
  final String? receipt;
  final String? notes;
  final String userId;
  final bool isRecurring;
  final String? recurringInterval; // 'monthly', 'yearly'
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    this.receipt,
    this.notes,
    required this.userId,
    this.isRecurring = false,
    this.recurringInterval,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.toString(),
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'receipt': receipt,
      'notes': notes,
      'userId': userId,
      'isRecurring': isRecurring,
      'recurringInterval': recurringInterval,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      category: ExpenseCategory.values.firstWhere((c) => c.toString() == json['category']),
      description: json['description'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      receipt: json['receipt'],
      notes: json['notes'],
      userId: json['userId'],
      isRecurring: json['isRecurring'] ?? false,
      recurringInterval: json['recurringInterval'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class CashFlowEntry {
  final String id;
  final String type; // 'income', 'expense'
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final String? referenceId;
  final String source; // 'invoice', 'expense', 'manual'

  CashFlowEntry({
    required this.id,
    required this.type,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    this.referenceId,
    required this.source,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'category': category,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'referenceId': referenceId,
      'source': source,
    };
  }

  factory CashFlowEntry.fromJson(Map<String, dynamic> json) {
    return CashFlowEntry(
      id: json['id'],
      type: json['type'],
      category: json['category'],
      description: json['description'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      referenceId: json['referenceId'],
      source: json['source'],
    );
  }
}

class ProfitAnalysis {
  final DateTime startDate;
  final DateTime endDate;
  final double totalRevenue;
  final double totalCosts;
  final double grossProfit;
  final double totalExpenses;
  final double netProfit;
  final double profitMargin;
  final Map<String, double> categoryWiseProfit;
  final Map<String, double> productWiseProfit;

  ProfitAnalysis({
    required this.startDate,
    required this.endDate,
    required this.totalRevenue,
    required this.totalCosts,
    required this.grossProfit,
    required this.totalExpenses,
    required this.netProfit,
    required this.profitMargin,
    required this.categoryWiseProfit,
    required this.productWiseProfit,
  });

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'totalRevenue': totalRevenue,
      'totalCosts': totalCosts,
      'grossProfit': grossProfit,
      'totalExpenses': totalExpenses,
      'netProfit': netProfit,
      'profitMargin': profitMargin,
      'categoryWiseProfit': categoryWiseProfit,
      'productWiseProfit': productWiseProfit,
    };
  }

  factory ProfitAnalysis.fromJson(Map<String, dynamic> json) {
    return ProfitAnalysis(
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      totalRevenue: json['totalRevenue'].toDouble(),
      totalCosts: json['totalCosts'].toDouble(),
      grossProfit: json['grossProfit'].toDouble(),
      totalExpenses: json['totalExpenses'].toDouble(),
      netProfit: json['netProfit'].toDouble(),
      profitMargin: json['profitMargin'].toDouble(),
      categoryWiseProfit: Map<String, double>.from(json['categoryWiseProfit']),
      productWiseProfit: Map<String, double>.from(json['productWiseProfit']),
    );
  }
}
