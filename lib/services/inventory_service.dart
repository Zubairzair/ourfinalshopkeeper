// Inventory management service - stock tracking اور alerts

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/inventory_models.dart';
import '../models/enums.dart';
import '../services/audit_service.dart';
import '../services/notification_service.dart';

class InventoryService extends ChangeNotifier {
  static final InventoryService _instance = InventoryService._internal();
  factory InventoryService() => _instance;
  InventoryService._internal();

  List<Product> _products = [];
  List<StockMovement> _stockMovements = [];
  List<LowStockAlert> _lowStockAlerts = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  List<StockMovement> get stockMovements => _stockMovements;
  List<LowStockAlert> get lowStockAlerts => _lowStockAlerts;
  bool get isLoading => _isLoading;

  // Get low stock products
  List<Product> get lowStockProducts => _products.where((p) => p.isLowStock).toList();
  
  // Get total stock value
  double get totalStockValue => _products.fold(0, (sum, product) => sum + product.stockValue);
  
  // Get product categories
  List<String> get categories => _products.map((p) => p.category).toSet().toList();

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _loadFromLocal();
    await _checkLowStockAlerts();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load products
      final productsJson = prefs.getString('products');
      if (productsJson != null) {
        final List<dynamic> productsList = jsonDecode(productsJson);
        _products = productsList.map((json) => Product.fromJson(json)).toList();
      }
      
      // Load stock movements
      final movementsJson = prefs.getString('stock_movements');
      if (movementsJson != null) {
        final List<dynamic> movementsList = jsonDecode(movementsJson);
        _stockMovements = movementsList.map((json) => StockMovement.fromJson(json)).toList();
      }
      
      // Load alerts
      final alertsJson = prefs.getString('low_stock_alerts');
      if (alertsJson != null) {
        final List<dynamic> alertsList = jsonDecode(alertsJson);
        _lowStockAlerts = alertsList.map((json) => LowStockAlert.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading inventory data: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('products', jsonEncode(_products.map((p) => p.toJson()).toList()));
      await prefs.setString('stock_movements', jsonEncode(_stockMovements.map((m) => m.toJson()).toList()));
      await prefs.setString('low_stock_alerts', jsonEncode(_lowStockAlerts.map((a) => a.toJson()).toList()));
    } catch (e) {
      debugPrint('Error saving inventory data: $e');
    }
  }

  Future<void> addProduct(Product product) async {
    _products.add(product);
    await _saveToLocal();
    
    // Log audit trail
    await AuditService().logAction(
      action: 'create',
      entity: 'product',
      entityId: product.id ?? product.name,
      newData: product.toJson(),
    );
    
    notifyListeners();
  }

  Future<void> updateProduct(Product updatedProduct) async {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      final oldProduct = _products[index];
      _products[index] = updatedProduct;
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'update',
        entity: 'product',
        entityId: updatedProduct.id ?? updatedProduct.name,
        oldData: oldProduct.toJson(),
        newData: updatedProduct.toJson(),
      );
      
      // Check for low stock after update
      await _checkLowStockAlerts();
      
      notifyListeners();
    }
  }

  Future<void> adjustStock(String productId, int quantity, String reason, String userId) async {
    final product = _products.firstWhere((p) => p.id == productId);
    final oldStock = product.currentStock;
    
    // Create updated product with new stock
    final updatedProduct = product.copyWith(
      currentStock: oldStock + quantity, // Can be negative for stock out
      updatedAt: DateTime.now(),
    );
    
    await updateProduct(updatedProduct);
    
    // Record stock movement
    final movement = StockMovement(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: productId,
      productName: product.name,
      type: quantity > 0 ? StockMovementType.stockIn : StockMovementType.stockOut,
      quantity: quantity.abs().toDouble(),
      previousStock: oldStock.toDouble(),
      newStock: (oldStock + quantity).toDouble(),
      unitCost: product.costPrice,
      totalValue: quantity.abs() * product.costPrice,
      reason: reason,
      performedBy: userId,
      date: DateTime.now(),
    );
    
    _stockMovements.add(movement);
    await _saveToLocal();
    
    // Check for low stock
    await _checkLowStockAlerts();
    
    notifyListeners();
  }

  Future<void> _checkLowStockAlerts() async {
    final now = DateTime.now();
    
    // Clear old alerts for products that are no longer low stock
    _lowStockAlerts.removeWhere((alert) {
      Product? product;
      try {
        product = _products.firstWhere((p) => p.id == alert.productId);
      } catch (_) {
        product = null;
      }
      return product == null || !product.isLowStock;
    });
    
    // Check for new low stock alerts
    for (final product in _products.where((p) => p.isLowStock)) {
      final existingAlerts = _lowStockAlerts.where(
        (alert) => alert.productId == product.id && !alert.isResolved,
      );
      
      if (existingAlerts.isEmpty) {
        final alert = LowStockAlert(
          id: '${product.id}_${now.millisecondsSinceEpoch}',
          productId: product.id ?? product.name,
          productName: product.name,
          currentStock: product.currentStock,
          minStockLevel: product.minStockLevel,
          alertDate: now,
        );
        
        _lowStockAlerts.add(alert);
        
        // Send notification
        await NotificationService().sendLowStockAlert(product);
      }
    }
    
    await _saveToLocal();
  }

  Future<void> markAlertAsRead(String alertId) async {
    final index = _lowStockAlerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      final alert = _lowStockAlerts[index];
      _lowStockAlerts[index] = LowStockAlert(
        id: alert.id,
        productId: alert.productId,
        productName: alert.productName,
        currentStock: alert.currentStock,
        minStockLevel: alert.minStockLevel,
        alertDate: alert.alertDate,
        isRead: true,
        isResolved: alert.isResolved,
      );
      
      await _saveToLocal();
      notifyListeners();
    }
  }

  Future<void> resolveAlert(String alertId) async {
    final index = _lowStockAlerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      final alert = _lowStockAlerts[index];
      _lowStockAlerts[index] = LowStockAlert(
        id: alert.id,
        productId: alert.productId,
        productName: alert.productName,
        currentStock: alert.currentStock,
        minStockLevel: alert.minStockLevel,
        alertDate: alert.alertDate,
        isRead: true,
        isResolved: true,
      );
      
      await _saveToLocal();
      notifyListeners();
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;
    
    return _products.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
             product.category.toLowerCase().contains(query.toLowerCase()) ||
             (product.barcode?.contains(query) ?? false);
    }).toList();
  }

  List<Product> getProductsByCategory(String category) {
    return _products.where((product) => product.category == category).toList();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  List<StockMovement> getMovementsByProduct(String productId) {
    return _stockMovements
        .where((movement) => movement.productId == productId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> deleteProduct(String productId) async {
    final product = getProductById(productId);
    if (product != null) {
      _products.removeWhere((p) => p.id == productId);
      _stockMovements.removeWhere((m) => m.productId == productId);
      _lowStockAlerts.removeWhere((a) => a.productId == productId);
      
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'delete',
        entity: 'product',
        entityId: productId,
        oldData: product.toJson(),
      );
      
      notifyListeners();
    }
  }

  // Analytics methods
  Map<String, double> getCategoryWiseStockValue() {
    final Map<String, double> categoryValues = {};
    
    for (final product in _products) {
      categoryValues[product.category] = 
          (categoryValues[product.category] ?? 0) + product.stockValue;
    }
    
    return categoryValues;
  }

  Map<String, int> getCategoryWiseProductCount() {
    final Map<String, int> categoryCounts = {};
    
    for (final product in _products) {
      categoryCounts[product.category] = 
          (categoryCounts[product.category] ?? 0) + 1;
    }
    
    return categoryCounts;
  }

  List<Product> getTopSellingProducts() {
    // This would need sales data integration
    // For now, return products with highest stock value
    final sortedProducts = List<Product>.from(_products);
    sortedProducts.sort((a, b) => b.stockValue.compareTo(a.stockValue));
    return sortedProducts.take(10).toList();
  }
}
