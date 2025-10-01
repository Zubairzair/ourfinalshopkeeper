// Enhanced Product Model - HisaabPlus v3.0 PKR Edition
// Unified with inventory models for consistency

import '../utils/currency_formatter.dart';

class Product {
  final String? id;
  final String name;
  final String description;
  final String category;
  final double sellingPrice;
  final double costPrice;
  final int currentStock;
  final int minStockLevel;
  final int maxStockLevel;
  final String unit; // 'pcs', 'kg', 'ltr', etc.
  final String? barcode;
  final String? sku;
  final String? supplierId; // Reference to supplier party
  final String? brand;
  final String? model;
  final String? location; // Storage location
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final String? imageUrl;

  Product({
    this.id,
    required this.name,
    this.description = '',
    required this.category,
    required this.sellingPrice,
    this.costPrice = 0.0,
    required this.currentStock,
    required this.minStockLevel,
    this.maxStockLevel = 1000,
    required this.unit,
    this.barcode,
    this.sku,
    this.supplierId,
    this.brand,
    this.model,
    this.location,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.notes,
    this.imageUrl,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Business logic getters
  double get profitMargin => sellingPrice > 0 ? ((sellingPrice - costPrice) / sellingPrice * 100) : 0;
  double get profitAmount => sellingPrice - costPrice;
  bool get isLowStock => currentStock <= minStockLevel;
  bool get isOutOfStock => currentStock <= 0;
  double get stockValue => currentStock * costPrice;
  double get totalValue => currentStock * sellingPrice;

  // PKR formatting methods
  String get sellingPricePKR => sellingPrice.toPKR();
  String get costPricePKR => costPrice.toPKR();
  String get profitAmountPKR => profitAmount.toPKR();
  String get stockValuePKR => stockValue.toPKR();
  String get totalValuePKR => totalValue.toPKR();
  String get stockValueCompactPKR => stockValue.toPKRCompact();

  // Stock status
  String get stockStatus {
    if (isOutOfStock) return 'Out of Stock';
    if (isLowStock) return 'Low Stock';
    if (currentStock >= maxStockLevel) return 'Overstocked';
    return 'In Stock';
  }

  // Stock status color
  String get stockStatusColor {
    if (isOutOfStock) return 'red';
    if (isLowStock) return 'orange';
    if (currentStock >= maxStockLevel) return 'blue';
    return 'green';
  }

  // Database conversion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'selling_price': sellingPrice,
      'cost_price': costPrice,
      'stock_quantity': currentStock,
      'min_stock_level': minStockLevel,
      'max_stock_level': maxStockLevel,
      'unit': unit,
      'barcode': barcode,
      'sku': sku,
      'supplier_id': supplierId,
      'brand': brand,
      'model': model,
      'location': location,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'notes': notes,
      'image_path': imageUrl,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      sellingPrice: (map['selling_price'] ?? 0.0).toDouble(),
      costPrice: (map['cost_price'] ?? 0.0).toDouble(),
      currentStock: map['stock_quantity'] ?? 0,
      minStockLevel: map['min_stock_level'] ?? 0,
      maxStockLevel: map['max_stock_level'] ?? 1000,
      unit: map['unit'] ?? 'pcs',
      barcode: map['barcode'],
      sku: map['sku'],
      supplierId: map['supplier_id']?.toString(),
      brand: map['brand'],
      model: map['model'],
      location: map['location'],
      isActive: (map['is_active'] ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      notes: map['notes'],
      imageUrl: map['image_path'],
    );
  }

  // JSON conversion for API/export
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'sellingPrice': sellingPrice,
      'costPrice': costPrice,
      'currentStock': currentStock,
      'minStockLevel': minStockLevel,
      'maxStockLevel': maxStockLevel,
      'unit': unit,
      'barcode': barcode,
      'sku': sku,
      'supplierId': supplierId,
      'brand': brand,
      'model': model,
      'location': location,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
      'imageUrl': imageUrl,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      sellingPrice: (json['sellingPrice'] ?? 0.0).toDouble(),
      costPrice: (json['costPrice'] ?? 0.0).toDouble(),
      currentStock: json['currentStock'] ?? 0,
      minStockLevel: json['minStockLevel'] ?? 0,
      maxStockLevel: json['maxStockLevel'] ?? 1000,
      unit: json['unit'] ?? 'pcs',
      barcode: json['barcode'],
      sku: json['sku'],
      supplierId: json['supplierId'],
      brand: json['brand'],
      model: json['model'],
      location: json['location'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      notes: json['notes'],
      imageUrl: json['imageUrl'],
    );
  }

  // Copy with modifications
  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? sellingPrice,
    double? costPrice,
    int? currentStock,
    int? minStockLevel,
    int? maxStockLevel,
    String? unit,
    String? barcode,
    String? sku,
    String? supplierId,
    String? brand,
    String? model,
    String? location,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      currentStock: currentStock ?? this.currentStock,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      maxStockLevel: maxStockLevel ?? this.maxStockLevel,
      unit: unit ?? this.unit,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      supplierId: supplierId ?? this.supplierId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  // Validation
  bool get isValid {
    return name.isNotEmpty && 
           category.isNotEmpty && 
           sellingPrice >= 0 && 
           costPrice >= 0 &&
           currentStock >= 0 &&
           minStockLevel >= 0;
  }

  List<String> get validationErrors {
    List<String> errors = [];
    if (name.isEmpty) errors.add('Product name is required');
    if (category.isEmpty) errors.add('Category is required');
    if (sellingPrice < 0) errors.add('Selling price cannot be negative');
    if (costPrice < 0) errors.add('Cost price cannot be negative');
    if (currentStock < 0) errors.add('Stock quantity cannot be negative');
    if (minStockLevel < 0) errors.add('Minimum stock level cannot be negative');
    return errors;
  }

  @override
  String toString() {
    return 'Product{id: $id, name: $name, category: $category, stock: $currentStock, price: ${sellingPrice.toPKR()}}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
