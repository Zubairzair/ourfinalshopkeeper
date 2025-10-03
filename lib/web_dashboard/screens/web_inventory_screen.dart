// Web Inventory Screen - Desktop-optimized inventory management

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart';
import '../../services/inventory_service.dart';
import '../../models/inventory_models.dart';
import '../../utils/currency_formatter.dart';

class WebInventoryScreen extends StatefulWidget {
  const WebInventoryScreen({super.key});

  @override
  State<WebInventoryScreen> createState() => _WebInventoryScreenState();
}

class _WebInventoryScreenState extends State<WebInventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All Categories';
  String _sortBy = 'Name';
  bool _showLowStockOnly = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryService>(
      builder: (context, inventoryService, child) {
        final filteredProducts = _getFilteredProducts(inventoryService.products);
        
        return Column(
          children: [
            // Filters and search bar
            _buildFiltersBar(inventoryService),
            
            const SizedBox(height: 24),
            
            // Stats cards row
            _buildStatsRow(inventoryService),
            
            const SizedBox(height: 24),
            
            // Products table
            Expanded(
              child: _buildProductsTable(filteredProducts),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersBar(InventoryService inventoryService) {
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
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Category filter
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'All Categories',
                    ...inventoryService.categories,
                  ].map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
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
                  items: ['Name', 'Stock', 'Price', 'Category'].map((sort) {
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
              
              // Low stock filter
              FilterChip(
                label: const Text('Low Stock Only'),
                selected: _showLowStockOnly,
                onSelected: (selected) {
                  setState(() {
                    _showLowStockOnly = selected;
                  });
                },
              ),
              
              const SizedBox(width: 16),
              
              // Add product button
              ElevatedButton.icon(
                onPressed: () {
                  _showAddProductDialog();
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(InventoryService inventoryService) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Total Products',
            value: '${inventoryService.products.length}',
            icon: Icons.inventory_2,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Low Stock Items',
            value: '${inventoryService.lowStockProducts.length}',
            icon: Icons.warning,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Total Stock Value',
            value: inventoryService.totalStockValue.toPKR(),
            icon: Icons.account_balance,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            title: 'Categories',
            value: '${inventoryService.categories.length}',
            icon: Icons.category,
            color: Colors.purple,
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
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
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

  Widget _buildProductsTable(List<Product> products) {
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
                child: Row(
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Text(
                        'Product',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Category',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Stock',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Expanded(
                      flex: 2,
                      child: Text(
                        'Price',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Expanded(
                      flex: 2,
                      child: Text(
                        'Total Value',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 100), // Actions column
                  ],
                ),
              ),
              
              // Table content
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _buildProductRow(product, index);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductRow(Product product, int index) {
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
          // Product info
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (product.description.isNotEmpty)
                  Text(
                    product.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          
          // Category
          Expanded(
            child: Text(
              product.category,
              textAlign: TextAlign.center,
            ),
          ),
          
          // Stock with low stock indicator
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${product.currentStock}',
                  style: TextStyle(
                    color: product.isLowStock ? Colors.red : null,
                    fontWeight: product.isLowStock ? FontWeight.bold : null,
                  ),
                ),
                if (product.isLowStock) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.warning,
                    color: Colors.red,
                    size: 16,
                  ),
                ],
              ],
            ),
          ),
          
          // Price
          Expanded(
            flex: 2,
            child: Text(
              PKRFormatter.formatPKR(product.sellingPrice),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Total value
          Expanded(
            flex: 2,
            child: Text(
              PKRFormatter.formatPKR(product.stockValue),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          
          // Actions
          SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () => _editProduct(product),
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18),
                  onPressed: () => _deleteProduct(product),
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

  List<Product> _getFilteredProducts(List<Product> products) {
    List<Product> filtered = products;
    
    // Search filter
    if (_searchController.text.isNotEmpty) {
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
               product.description.toLowerCase().contains(_searchController.text.toLowerCase());
      }).toList();
    }
    
    // Category filter
    if (_selectedCategory != 'All Categories') {
      filtered = filtered.where((product) => product.category == _selectedCategory).toList();
    }
    
    // Low stock filter
    if (_showLowStockOnly) {
      filtered = filtered.where((product) => product.isLowStock).toList();
    }
    
    // Sort
    switch (_sortBy) {
      case 'Name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Stock':
        filtered.sort((a, b) => b.currentStock.compareTo(a.currentStock));
        break;
      case 'Price':
        filtered.sort((a, b) => b.sellingPrice.compareTo(a.sellingPrice));
        break;
      case 'Category':
        filtered.sort((a, b) => a.category.compareTo(b.category));
        break;
    }
    
    return filtered;
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Product'),
        content: const SizedBox(
          width: 400,
          child: Text('Add product functionality would be implemented here with a form.'),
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
                const SnackBar(content: Text('Product add functionality coming soon')),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editProduct(Product product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit functionality for ${product.name} coming soon')),
    );
  }

  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} would be deleted')),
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