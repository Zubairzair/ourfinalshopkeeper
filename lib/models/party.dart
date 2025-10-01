// Advanced Parties Model - Customers & Vendors Management
// HisaabPlus v3.0 Professional Edition

import 'enums.dart';
import '../utils/currency_formatter.dart';

class Party {
  final int? id;
  final String name;
  final PartyType type;
  final String phone;
  final String email;
  final String address;
  final String? companyName;
  final String? taxId; // Business registration number
  final double creditLimit;
  final double currentBalance; // Outstanding amount
  final String paymentTerms; // e.g., "Net 30", "COD", "Advance"
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final String? website;
  final String contactPerson;
  final String category; // e.g., "Retail", "Wholesale", "Supplier"
  final Priority priority;

  Party({
    this.id,
    required this.name,
    required this.type,
    required this.phone,
    this.email = '',
    this.address = '',
    this.companyName,
    this.taxId,
    this.creditLimit = 0.0,
    this.currentBalance = 0.0,
    this.paymentTerms = 'Net 30',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.website,
    this.contactPerson = '',
    this.category = 'General',
    this.priority = Priority.medium,
  });

  // Convert Party to Map (for database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'phone': phone,
      'email': email,
      'address': address,
      'company_name': companyName,
      'tax_id': taxId,
      'credit_limit': creditLimit,
      'current_balance': currentBalance,
      'payment_terms': paymentTerms,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'notes': notes,
      'website': website,
      'contact_person': contactPerson,
      'category': category,
      'priority': priority.name,
    };
  }

  // Create Party from Map (from database)
  factory Party.fromMap(Map<String, dynamic> map) {
    return Party(
      id: map['id'],
      name: map['name'] ?? '',
      type: PartyType.fromString(map['type'] ?? 'customer'),
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      companyName: map['company_name'],
      taxId: map['tax_id'],
      creditLimit: (map['credit_limit'] ?? 0.0).toDouble(),
      currentBalance: (map['current_balance'] ?? 0.0).toDouble(),
      paymentTerms: map['payment_terms'] ?? 'Net 30',
      isActive: (map['is_active'] ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      notes: map['notes'],
      website: map['website'],
      contactPerson: map['contact_person'] ?? '',
      category: map['category'] ?? 'General',
      priority: map['priority'] != null 
          ? Priority.values.firstWhere((p) => p.name == map['priority'], orElse: () => Priority.medium)
          : Priority.medium,
    );
  }

  // Copy with modifications
  Party copyWith({
    int? id,
    String? name,
    PartyType? type,
    String? phone,
    String? email,
    String? address,
    String? companyName,
    String? taxId,
    double? creditLimit,
    double? currentBalance,
    String? paymentTerms,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? website,
    String? contactPerson,
    String? category,
    Priority? priority,
  }) {
    return Party(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      companyName: companyName ?? this.companyName,
      taxId: taxId ?? this.taxId,
      creditLimit: creditLimit ?? this.creditLimit,
      currentBalance: currentBalance ?? this.currentBalance,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      website: website ?? this.website,
      contactPerson: contactPerson ?? this.contactPerson,
      category: category ?? this.category,
      priority: priority ?? this.priority,
    );
  }

  // Get display name (company or person name)
  String get displayName {
    if (companyName != null && companyName!.isNotEmpty) {
      return companyName!;
    }
    return name;
  }

  // Get balance status
  String get balanceStatus {
    if (currentBalance == 0) return 'Settled';
    if (currentBalance > 0) return type == PartyType.customer ? 'Receivable' : 'Payable';
    return type == PartyType.customer ? 'Credit' : 'Advance';
  }

  // Check if credit limit exceeded (for customers)
  bool get isCreditLimitExceeded {
    return type == PartyType.customer && creditLimit > 0 && currentBalance > creditLimit;
  }

  // Get formatted balance in PKR
  String get formattedBalance => currentBalance.toPKR();
  String get formattedCreditLimit => creditLimit.toPKR();

  // Validation methods
  bool get isValid {
    return name.isNotEmpty && phone.isNotEmpty;
  }

  List<String> get validationErrors {
    List<String> errors = [];
    if (name.isEmpty) errors.add('Name is required');
    if (phone.isEmpty) errors.add('Phone number is required');
    if (email.isNotEmpty && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      errors.add('Invalid email format');
    }
    return errors;
  }

  @override
  String toString() {
    return 'Party{id: $id, name: $name, type: ${type.displayName}, balance: ${currentBalance.toPKR()}}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Party && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Party Transaction Model for tracking payment history
class PartyTransaction {
  final int? id;
  final int partyId;
  final String type; // 'payment', 'invoice', 'credit', 'debit'
  final double amount;
  final double balanceBefore;
  final double balanceAfter;
  final DateTime date;
  final String description;
  final String? referenceNumber; // Invoice number, receipt number, etc.
  final PaymentMethod? paymentMethod;

  PartyTransaction({
    this.id,
    required this.partyId,
    required this.type,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.date,
    required this.description,
    this.referenceNumber,
    this.paymentMethod,
  });

  // PKR formatting
  String get amountPKR => amount.toPKR();
  String get balanceBeforePKR => balanceBefore.toPKR();
  String get balanceAfterPKR => balanceAfter.toPKR();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'party_id': partyId,
      'type': type,
      'amount': amount,
      'balance_before': balanceBefore,
      'balance_after': balanceAfter,
      'date': date.toIso8601String(),
      'description': description,
      'reference_number': referenceNumber,
      'payment_method': paymentMethod?.name,
    };
  }

  factory PartyTransaction.fromMap(Map<String, dynamic> map) {
    return PartyTransaction(
      id: map['id'],
      partyId: map['party_id'],
      type: map['type'],
      amount: (map['amount'] ?? 0.0).toDouble(),
      balanceBefore: (map['balance_before'] ?? 0.0).toDouble(),
      balanceAfter: (map['balance_after'] ?? 0.0).toDouble(),
      date: DateTime.parse(map['date']),
      description: map['description'] ?? '',
      referenceNumber: map['reference_number'],
      paymentMethod: map['payment_method'] != null 
          ? PaymentMethod.values.firstWhere((pm) => pm.name == map['payment_method'], 
              orElse: () => PaymentMethod.cash)
          : null,
    );
  }
}