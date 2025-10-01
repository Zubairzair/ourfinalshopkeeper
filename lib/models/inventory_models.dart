// Inventory Management Models - HisaabPlus v3.0 PKR Edition
// Stock movements and alerts system

import '../models/enums.dart';
import '../utils/currency_formatter.dart';

// Export the main Product model for consistency
export '../models/product.dart';

class StockMovement {
  final String? id;
  final String productId;
  final String productName;
  final StockMovementType type;
  final double quantity;
  final double previousStock;
  final double newStock;
  final double unitCost;
  final double totalValue;
  final String reason;
  final String? referenceType; // 'invoice', 'purchase', 'adjustment'
  final String? referenceId;
  final String? partyId;
  final String performedBy;
  final DateTime date;
  final String? notes;

  StockMovement({
    this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.unitCost,
    required this.totalValue,
    required this.reason,
    this.referenceType,
    this.referenceId,
    this.partyId,
    required this.performedBy,
    DateTime? date,
    this.notes,
  }) : date = date ?? DateTime.now();

  // PKR formatting
  String get unitCostPKR => unitCost.toPKR();
  String get totalValuePKR => totalValue.toPKR();
  String get totalValueCompactPKR => totalValue.toPKRCompact();

  // Stock change indicator
  bool get isStockIn => type == StockMovementType.stockIn;
  bool get isStockOut => type == StockMovementType.stockOut;
  bool get isAdjustment => type == StockMovementType.adjustment;

  // Database conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'movement_type': type.name,
      'quantity': quantity,
      'previous_stock': previousStock,
      'new_stock': newStock,
      'unit_cost': unitCost,
      'total_value': totalValue,
      'reason': reason,
      'reference_type': referenceType,
      'reference_id': referenceId,
      'party_id': partyId,
      'performed_by': performedBy,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map['id'],
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      type: StockMovementType.values.firstWhere(
        (t) => t.name == map['movement_type'],
        orElse: () => StockMovementType.adjustment,
      ),
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      previousStock: (map['previous_stock'] ?? 0.0).toDouble(),
      newStock: (map['new_stock'] ?? 0.0).toDouble(),
      unitCost: (map['unit_cost'] ?? 0.0).toDouble(),
      totalValue: (map['total_value'] ?? 0.0).toDouble(),
      reason: map['reason'] ?? '',
      referenceType: map['reference_type'],
      referenceId: map['reference_id'],
      partyId: map['party_id']?.toString(),
      performedBy: map['performed_by'] ?? '',
      date: DateTime.parse(map['date']),
      notes: map['notes'],
    );
  }

  // JSON conversion
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'type': type.name,
      'quantity': quantity,
      'previousStock': previousStock,
      'newStock': newStock,
      'unitCost': unitCost,
      'totalValue': totalValue,
      'reason': reason,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'partyId': partyId,
      'performedBy': performedBy,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'],
      productId: json['productId'],
      productName: json['productName'] ?? '',
      type: StockMovementType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => StockMovementType.adjustment,
      ),
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      previousStock: (json['previousStock'] ?? 0.0).toDouble(),
      newStock: (json['newStock'] ?? 0.0).toDouble(),
      unitCost: (json['unitCost'] ?? 0.0).toDouble(),
      totalValue: (json['totalValue'] ?? 0.0).toDouble(),
      reason: json['reason'] ?? '',
      referenceType: json['referenceType'],
      referenceId: json['referenceId'],
      partyId: json['partyId'],
      performedBy: json['performedBy'] ?? '',
      date: DateTime.parse(json['date']),
      notes: json['notes'],
    );
  }

  @override
  String toString() {
    return 'StockMovement{id: $id, product: $productName, type: ${type.displayName}, qty: $quantity, value: ${totalValue.toPKR()}}';
  }
}

class LowStockAlert {
  final String? id;
  final String productId;
  final String productName;
  final int currentStock;
  final int minStockLevel;
  final DateTime alertDate;
  final bool isRead;
  final bool isResolved;

  LowStockAlert({
    this.id,
    required this.productId,
    required this.productName,
    required this.currentStock,
    required this.minStockLevel,
    DateTime? alertDate,
    this.isRead = false,
    this.isResolved = false,
  }) : alertDate = alertDate ?? DateTime.now();

  // Alert severity
  String get severity {
    if (currentStock <= 0) return 'Critical'; // Out of stock
    if (currentStock <= minStockLevel * 0.5) return 'High'; // Very low
    return 'Medium'; // Low stock
  }

  String get severityColor {
    switch (severity) {
      case 'Critical':
        return 'red';
      case 'High':
        return 'orange';
      default:
        return 'yellow';
    }
  }

  // Days since alert
  int get daysSinceAlert => DateTime.now().difference(alertDate).inDays;

  // Database conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'current_stock': currentStock,
      'min_stock_level': minStockLevel,
      'alert_date': alertDate.toIso8601String(),
      'is_read': isRead ? 1 : 0,
      'is_resolved': isResolved ? 1 : 0,
    };
  }

  factory LowStockAlert.fromMap(Map<String, dynamic> map) {
    return LowStockAlert(
      id: map['id'],
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      currentStock: map['current_stock'] ?? 0,
      minStockLevel: map['min_stock_level'] ?? 0,
      alertDate: DateTime.parse(map['alert_date']),
      isRead: (map['is_read'] ?? 0) == 1,
      isResolved: (map['is_resolved'] ?? 0) == 1,
    );
  }

  // JSON conversion
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'currentStock': currentStock,
      'minStockLevel': minStockLevel,
      'alertDate': alertDate.toIso8601String(),
      'isRead': isRead,
      'isResolved': isResolved,
    };
  }

  factory LowStockAlert.fromJson(Map<String, dynamic> json) {
    return LowStockAlert(
      id: json['id'],
      productId: json['productId'],
      productName: json['productName'] ?? '',
      currentStock: json['currentStock'] ?? 0,
      minStockLevel: json['minStockLevel'] ?? 0,
      alertDate: DateTime.parse(json['alertDate']),
      isRead: json['isRead'] ?? false,
      isResolved: json['isResolved'] ?? false,
    );
  }

  // Copy with modifications
  LowStockAlert copyWith({
    String? id,
    String? productId,
    String? productName,
    int? currentStock,
    int? minStockLevel,
    DateTime? alertDate,
    bool? isRead,
    bool? isResolved,
  }) {
    return LowStockAlert(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      currentStock: currentStock ?? this.currentStock,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      alertDate: alertDate ?? this.alertDate,
      isRead: isRead ?? this.isRead,
      isResolved: isResolved ?? this.isResolved,
    );
  }

  @override
  String toString() {
    return 'LowStockAlert{id: $id, product: $productName, stock: $currentStock/$minStockLevel, severity: $severity}';
  }
}
