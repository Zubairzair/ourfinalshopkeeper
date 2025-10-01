import 'package:flutter_test/flutter_test.dart';
import '../../lib/services/inventory_service.dart';
import '../../lib/models/product.dart';

void main() {
  group('Inventory Service Tests', () {
    late InventoryService inventoryService;
    
    setUp(() {
      inventoryService = InventoryService();
    });

    test('Add product to inventory', () async {
      final product = Product(
        id: 'TEST001',
        name: 'Test Product',
        category: 'Electronics',
        sellingPrice: 1500.0,
        costPrice: 1000.0,
        currentStock: 50,
        minStockLevel: 10,
        unit: 'pcs',
        description: 'Test product description',
      );
      
      await inventoryService.addProduct(product);
      
      expect(inventoryService.products.length, equals(1));
      expect(inventoryService.products.first.name, equals('Test Product'));
    });

    test('Update product stock', () async {
      final product = Product(
        id: 'TEST002',
        name: 'Test Product',
        category: 'Electronics',
        sellingPrice: 1500.0,
        costPrice: 1000.0,
        currentStock: 50,
        minStockLevel: 10,
        unit: 'pcs',
      );
      
      await inventoryService.addProduct(product);
      await inventoryService.adjustStock('TEST002', 25, 'Stock adjustment', 'user1');
      
      final updatedProduct = inventoryService.getProductById('TEST002');
      expect(updatedProduct?.currentStock, equals(75));
    });

    test('Check low stock products', () async {
      final product1 = Product(
        id: 'LOW001',
        name: 'Low Stock Product',
        category: 'Electronics',
        sellingPrice: 1000.0,
        costPrice: 600.0,
        currentStock: 5, // Below threshold
        minStockLevel: 10,
        unit: 'pcs',
      );
      
      final product2 = Product(
        id: 'NORMAL001',
        name: 'Normal Stock Product',
        category: 'Electronics',
        sellingPrice: 2000.0,
        costPrice: 1200.0,
        currentStock: 50,
        minStockLevel: 10,
        unit: 'pcs',
      );
      
      await inventoryService.addProduct(product1);
      await inventoryService.addProduct(product2);
      
      final lowStockProducts = inventoryService.lowStockProducts;
      
      expect(lowStockProducts.length, equals(1));
      expect(lowStockProducts.first.name, equals('Low Stock Product'));
    });

    test('Calculate total inventory value', () async {
      final product1 = Product(
        id: 'VAL001',
        name: 'Product 1',
        category: 'Electronics',
        sellingPrice: 1500.0,
        costPrice: 1000.0,
        currentStock: 10,
        minStockLevel: 5,
        unit: 'pcs',
      );
      
      final product2 = Product(
        id: 'VAL002',
        name: 'Product 2',
        category: 'Electronics',
        sellingPrice: 3000.0,
        costPrice: 2000.0,
        currentStock: 5,
        minStockLevel: 2,
        unit: 'pcs',
      );
      
      await inventoryService.addProduct(product1);
      await inventoryService.addProduct(product2);
      
      final totalValue = inventoryService.totalStockValue;
      
      expect(totalValue, equals(20000.0)); // (1000*10) + (2000*5)
    });

    test('Search products by name', () async {
      final products = [
        Product(
          id: 'SEARCH001',
          name: 'iPhone 14',
          category: 'Mobile',
          sellingPrice: 150000.0,
          costPrice: 120000.0,
          currentStock: 10,
          minStockLevel: 3,
          unit: 'pcs',
        ),
        Product(
          id: 'SEARCH002',
          name: 'Samsung Galaxy',
          category: 'Mobile',
          sellingPrice: 120000.0,
          costPrice: 95000.0,
          currentStock: 15,
          minStockLevel: 5,
          unit: 'pcs',
        ),
        Product(
          id: 'SEARCH003',
          name: 'MacBook Pro',
          category: 'Laptop',
          sellingPrice: 300000.0,
          costPrice: 250000.0,
          currentStock: 5,
          minStockLevel: 2,
          unit: 'pcs',
        ),
      ];
      
      for (final product in products) {
        await inventoryService.addProduct(product);
      }
      
      final searchResults = inventoryService.searchProducts('iPhone');
      
      expect(searchResults.length, equals(1));
      expect(searchResults.first.name, equals('iPhone 14'));
    });

    test('Filter products by category', () async {
      final products = [
        Product(
          id: 'CAT001',
          name: 'Product 1',
          category: 'Electronics',
          sellingPrice: 1000.0,
          costPrice: 700.0,
          currentStock: 10,
          minStockLevel: 3,
          unit: 'pcs',
        ),
        Product(
          id: 'CAT002',
          name: 'Product 2',
          category: 'Clothing',
          sellingPrice: 2000.0,
          costPrice: 1200.0,
          currentStock: 5,
          minStockLevel: 2,
          unit: 'pcs',
        ),
        Product(
          id: 'CAT003',
          name: 'Product 3',
          category: 'Electronics',
          sellingPrice: 1500.0,
          costPrice: 1000.0,
          currentStock: 8,
          minStockLevel: 3,
          unit: 'pcs',
        ),
      ];
      
      for (final product in products) {
        await inventoryService.addProduct(product);
      }
      
      final electronicsProducts = inventoryService.getProductsByCategory('Electronics');
      
      expect(electronicsProducts.length, equals(2));
      expect(electronicsProducts.every((p) => p.category == 'Electronics'), isTrue);
    });

    test('PKR formatting in inventory values', () async {
      final product = Product(
        id: 'PKR001',
        name: 'PKR Test Product',
        category: 'Test',
        sellingPrice: 125000.0,
        costPrice: 100000.0,
        currentStock: 10,
        minStockLevel: 3,
        unit: 'pcs',
      );
      
      await inventoryService.addProduct(product);
      
      expect(product.sellingPricePKR, contains('Rs.'));
      expect(product.sellingPricePKR, contains('1,25,000'));
      expect(product.stockValueCompactPKR, contains('Lac'));
    });
  });
}