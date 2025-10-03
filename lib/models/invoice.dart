// Advanced Invoice Model - HisaabPlus v3.0 PKR Edition
// Professional invoicing system with PKR integration

import '../models/enums.dart';
import '../utils/currency_formatter.dart';

class Invoice {
  final String? id;
  final String invoiceNumber;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final DateTime date;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final double subtotal;
  final double discountAmount;
  final double total;
  final InvoiceStatus status;
  final String currency;
  final String paymentTerms;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Additional properties for backward compatibility
  final double gstRate;
  final double gstAmount;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail = '',
    required this.date,
    required this.dueDate,
    this.items = const [],
    this.subtotal = 0.0,
    this.discountAmount = 0.0,
    this.total = 0.0,
    this.status = InvoiceStatus.draft,
    this.currency = 'PKR',
    this.paymentTerms = 'Net 30',
    this.notes,
    this.gstRate = 0.0,
    this.gstAmount = 0.0,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Calculate totals from items
  double get calculatedSubtotal => items.fold(0.0, (sum, item) => sum + item.lineTotal);
  double get calculatedTotal => calculatedSubtotal - discountAmount;

  // PKR formatting methods
  String get subtotalPKR => subtotal.toPKR();
  String get discountPKR => discountAmount.toPKR();
  String get totalPKR => total.toPKR();
  String get totalCompactPKR => total.toPKRCompact();

  // Status helpers
  bool get isPaid => status == InvoiceStatus.paid;
  bool get isOverdue => status == InvoiceStatus.overdue || 
                      (status == InvoiceStatus.sent && DateTime.now().isAfter(dueDate));
  bool get isPending => status == InvoiceStatus.sent;
  bool get isDraft => status == InvoiceStatus.draft;

  // Add item to invoice
  void addItem(InvoiceItem item) {
    items.add(item);
  }

  // Remove item from invoice
  void removeItem(String itemId) {
    items.removeWhere((item) => item.id == itemId);
  }

  // Update item in invoice
  void updateItem(InvoiceItem updatedItem) {
    final index = items.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      items[index] = updatedItem;
    }
  }

  // Status transition validation
  bool canTransitionTo(InvoiceStatus newStatus) {
    switch (status) {
      case InvoiceStatus.draft:
        return [InvoiceStatus.sent, InvoiceStatus.cancelled].contains(newStatus);
      case InvoiceStatus.sent:
        return [InvoiceStatus.paid, InvoiceStatus.overdue, InvoiceStatus.cancelled].contains(newStatus);
      case InvoiceStatus.overdue:
        return [InvoiceStatus.paid, InvoiceStatus.cancelled].contains(newStatus);
      case InvoiceStatus.paid:
      case InvoiceStatus.cancelled:
        return false; // Final states
    }
  }

  // Database conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'party_id': customerId,
      'party_name': customerName,
      'party_phone': customerPhone,
      'party_email': customerEmail,
      'date': date.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'total': total,
      'status': status.name,
      'currency': currency,
      'payment_terms': paymentTerms,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id'],
      invoiceNumber: map['invoice_number'] ?? '',
      customerId: map['party_id'] ?? 0,
      customerName: map['party_name'] ?? '',
      customerPhone: map['party_phone'] ?? '',
      customerEmail: map['party_email'] ?? '',
      date: DateTime.parse(map['date']),
      dueDate: DateTime.parse(map['due_date']),
      items: [], // Items loaded separately
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      discountAmount: (map['discount_amount'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      status: InvoiceStatus.fromString(map['status'] ?? 'draft'),
      currency: map['currency'] ?? 'PKR',
      paymentTerms: map['payment_terms'] ?? 'Net 30',
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  // JSON conversion for API/export
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'date': date.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'total': total,
      'status': status.name,
      'currency': currency,
      'paymentTerms': paymentTerms,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      customerId: json['customerId'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      customerEmail: json['customerEmail'] ?? '',
      date: DateTime.parse(json['date']),
      dueDate: DateTime.parse(json['dueDate']),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => InvoiceItem.fromJson(item))
          .toList() ?? [],
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0.0).toDouble(),
      total: (json['total'] ?? 0.0).toDouble(),
      status: InvoiceStatus.fromString(json['status'] ?? 'draft'),
      currency: json['currency'] ?? 'PKR',
      paymentTerms: json['paymentTerms'] ?? 'Net 30',
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  // Copy with modifications
  Invoice copyWith({
    String? id,
    String? invoiceNumber,
    int? customerId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    DateTime? date,
    DateTime? dueDate,
    List<InvoiceItem>? items,
    double? subtotal,
    double? discountAmount,
    double? total,
    InvoiceStatus? status,
    String? currency,
    String? paymentTerms,
    String? notes,
    double? gstRate,
    double? gstAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      total: total ?? this.total,
      status: status ?? this.status,
      currency: currency ?? this.currency,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      notes: notes ?? this.notes,
      gstRate: gstRate ?? this.gstRate,
      gstAmount: gstAmount ?? this.gstAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Invoice{id: $id, number: $invoiceNumber, customer: $customerName, total: ${total.toPKR()}, status: ${status.displayName}}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class InvoiceItem {
  final String? id;
  final String? invoiceId;
  final String? productId;
  final String productName;
  final String description;
  final double quantity;
  final double unitPrice;
  final String unit;
  final double lineTotal;

  // Getter aliases for backward compatibility
  double get rate => unitPrice;
  double get amount => lineTotal;
  double get total => lineTotal;

  InvoiceItem({
    this.id,
    this.invoiceId,
    this.productId,
    required this.productName,
    this.description = '',
    required this.quantity,
    required this.unitPrice,
    this.unit = 'pcs',
    double? lineTotal,
  }) : lineTotal = lineTotal ?? (quantity * unitPrice);

  // PKR formatting
  String get unitPricePKR => unitPrice.toPKR();
  String get lineTotalPKR => lineTotal.toPKR();

  // Database conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'product_name': productName,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'unit': unit,
      'line_total': lineTotal,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      invoiceId: map['invoice_id'],
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      description: map['description'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      unitPrice: (map['unit_price'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? 'pcs',
      lineTotal: (map['line_total'] ?? 0.0).toDouble(),
    );
  }

  // JSON conversion
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'productId': productId,
      'productName': productName,
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unit': unit,
      'lineTotal': lineTotal,
    };
  }

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      id: json['id'],
      invoiceId: json['invoiceId'],
      productId: json['productId'],
      productName: json['productName'],
      description: json['description'] ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      unitPrice: (json['unitPrice'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? 'pcs',
      lineTotal: (json['lineTotal'] ?? 0.0).toDouble(),
    );
  }

  // Copy with modifications
  InvoiceItem copyWith({
    String? id,
    String? invoiceId,
    String? productId,
    String? productName,
    String? description,
    double? quantity,
    double? unitPrice,
    String? unit,
    double? lineTotal,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }

  @override
  String toString() {
    return 'InvoiceItem{id: $id, product: $productName, qty: $quantity, price: ${unitPrice.toPKR()}, total: ${lineTotal.toPKR()}}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvoiceItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
