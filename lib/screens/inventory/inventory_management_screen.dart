// Advanced Inventory Management Screen - Stock tracking اور management

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/inventory_models.dart';
import '../../models/enums.dart';
import '../../services/inventory_service.dart';
import '../../services/user_management_service.dart';
import '../../services/collaboration_service.dart';
import '../../utils/currency_formatter.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({Key? key}) : super(key: key);

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _showLowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Initialize inventory service if not already done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventoryService>(context, listen: false).initialize();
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
        title: const Text('📦 Inventory Management'),
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.inventory), text: 'Products'),
            Tab(icon: Icon(Icons.warning), text: 'Alerts'),
            Tab(icon: Icon(Icons.history), text: 'Movements'),
            Tab(icon: Icon(Icons.analytics), text: 'Analytics'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _canManageInventory() ? _addNewProduct : null,
            tooltip: 'Add Product',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuSelection,
            itemBuilder: (context) => [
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
                  title: Text('Inventory Settings'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<InventoryService>(
        builder: (context, inventoryService, child) {
          if (inventoryService.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildProductsTab(inventoryService),
              _buildAlertsTab(inventoryService),
              _buildMovementsTab(inventoryService),
              _buildAnalyticsTab(inventoryService),
            ],
          );
        },
      ),
      floatingActionButton: _canManageInventory()
          ? FloatingActionButton(
              onPressed: _addNewProduct,
              child: const Icon(Icons.add),
              tooltip: 'Add Product',
            )
          : null,
    );
  }

  Widget _buildProductsTab(InventoryService inventoryService) {
    List<Product> products = inventoryService.products;

    // Apply filters
    if (_selectedCategory != 'All') {
      products = products.where((p) => p.category == _selectedCategory).toList();
    }
    
    if (_showLowStockOnly) {
      products = products.where((p) => p.isLowStock).toList();
    }

    if (_searchController.text.isNotEmpty) {
      products = inventoryService.searchProducts(_searchController.text);
    }

    return Column(
      children: [
        _buildFilterBar(inventoryService),
        _buildStockSummaryCards(inventoryService),
        Expanded(
          child: products.isEmpty
              ? _buildEmptyState('No products found')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, index) => _buildProductCard(products[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(InventoryService inventoryService) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              items: ['All', ...inventoryService.categories]
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          FilterChip(
            label: const Text('Low Stock'),
            selected: _showLowStockOnly,
            onSelected: (selected) {
              setState(() {
                _showLowStockOnly = selected;
              });
            },
            avatar: _showLowStockOnly ? const Icon(Icons.warning, size: 18) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStockSummaryCards(InventoryService inventoryService) {
    return Container(
      height: 100,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              'Total Products',
              inventoryService.products.length.toString(),
              Icons.inventory,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryCard(
              'Stock Value',
              inventoryService.totalStockValue.toPKR(),
              Icons.attach_money,
              Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryCard(
              'Low Stock',
              inventoryService.lowStockProducts.length.toString(),
              Icons.warning,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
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

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: product.isLowStock ? Colors.red : Colors.green,
          child: Text(
            product.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${product.category}'),
            Row(
              children: [
                Text('Stock: ${product.currentStock} ${product.unit}'),
                if (product.isLowStock) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.warning, color: Colors.red, size: 16),
                  const Text(' LOW STOCK', style: TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
            Text('Value: ${product.stockValue.toPKR()}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleProductAction(value, product),
          itemBuilder: (context) => [
            if (_canManageInventory()) ...[
              const PopupMenuItem(
                value: 'adjust',
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Adjust Stock'),
                ),
              ),
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Edit Product'),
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
            if (_canManageInventory())
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ),
          ],
        ),
        onTap: () => _showProductDetails(product),
      ),
    );
  }

  Widget _buildAlertsTab(InventoryService inventoryService) {
    final alerts = inventoryService.lowStockAlerts;

    return alerts.isEmpty
        ? _buildEmptyState('No stock alerts')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            itemBuilder: (context, index) => _buildAlertCard(alerts[index], inventoryService),
          );
  }

  Widget _buildAlertCard(LowStockAlert alert, InventoryService inventoryService) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: alert.isRead ? null : Colors.red[50],
      child: ListTile(
        leading: Icon(
          Icons.warning,
          color: alert.isResolved ? Colors.green : Colors.red,
        ),
        title: Text(
          alert.productName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Stock: ${alert.currentStock}'),
            Text('Minimum Required: ${alert.minStockLevel}'),
            Text('Alert Date: ${alert.alertDate.toString().split(' ')[0]}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!alert.isRead)
              IconButton(
                icon: const Icon(Icons.mark_email_read),
                onPressed: () => inventoryService.markAlertAsRead(alert.id ?? ''),
                tooltip: 'Mark as Read',
              ),
            if (!alert.isResolved)
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: () => inventoryService.resolveAlert(alert.id ?? ''),
                tooltip: 'Resolve',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementsTab(InventoryService inventoryService) {
    final movements = inventoryService.stockMovements;

    return movements.isEmpty
        ? _buildEmptyState('No stock movements')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: movements.length,
            itemBuilder: (context, index) => _buildMovementCard(movements[index]),
          );
  }

  Widget _buildMovementCard(StockMovement movement) {
    Color typeColor;
    IconData typeIcon;
    
    switch (movement.type) {
      case StockMovementType.stockIn:
        typeColor = Colors.green;
        typeIcon = Icons.add;
        break;
      case StockMovementType.stockOut:
        typeColor = Colors.red;
        typeIcon = Icons.remove;
        break;
      default:
        typeColor = Colors.blue;
        typeIcon = Icons.sync;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(typeIcon, color: typeColor),
        title: Text('${movement.type.toString().split('.').last.toUpperCase()}: ${movement.quantity}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reason: ${movement.reason}'),
            Text('Date: ${movement.date.toString().split(' ')[0]}'),
            if (movement.unitCost != null)
              Text('Unit Price: ${movement.unitCost.toPKR()}'),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab(InventoryService inventoryService) {
    final categoryValues = inventoryService.getCategoryWiseStockValue();
    final categoryCounts = inventoryService.getCategoryWiseProductCount();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stock Value by Category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...categoryValues.entries.map((entry) => Card(
            child: ListTile(
              title: Text(entry.key),
              trailing: Text(
                entry.value.toPKR(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          )),
          const SizedBox(height: 24),
          const Text(
            'Product Count by Category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...categoryCounts.entries.map((entry) => Card(
            child: ListTile(
              title: Text(entry.key),
              trailing: Text(
                entry.value.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          )),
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
            Icons.inventory_2_outlined,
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

  bool _canManageInventory() {
    return context.read<UserManagementService>()
        .checkPermission(Permission.manageInventory);
  }

  void _addNewProduct() {
    _showProductDialog();
  }

  void _showProductDialog([Product? product]) {
    showDialog(
      context: context,
      builder: (context) => ProductDialog(product: product),
    ).then((result) {
      if (result == true) {
        // Refresh the screen
        setState(() {});
      }
    });
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter product name, category, or barcode',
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
      case 'export':
        _exportInventoryData();
        break;
      case 'settings':
        _showInventorySettings();
        break;
    }
  }

  void _handleProductAction(String action, Product product) {
    switch (action) {
      case 'adjust':
        _showStockAdjustmentDialog(product);
        break;
      case 'edit':
        _showProductDialog(product);
        break;
      case 'history':
        _showProductHistory(product);
        break;
      case 'delete':
        _deleteProduct(product);
        break;
    }
  }

  void _showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Category', product.category),
              _buildDetailRow('Barcode', product.barcode ?? '-'),
              _buildDetailRow('Current Stock', '${product.currentStock} ${product.unit}'),
              _buildDetailRow('Min Stock Level', '${product.minStockLevel} ${product.unit}'),
              _buildDetailRow('Selling Price', product.sellingPrice.toPKR()),
              _buildDetailRow('Buying Price', product.costPrice.toPKR()),
              _buildDetailRow('Profit Margin', '${product.profitMargin.toStringAsFixed(1)}%'),
              _buildDetailRow('Stock Value', product.stockValue.toPKR()),
              if (product.description.isNotEmpty)
                _buildDetailRow('Description', product.description),
              _buildDetailRow('Created', product.createdAt.toString().split(' ')[0]),
              _buildDetailRow('Updated', product.updatedAt.toString().split(' ')[0]),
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

  Widget _buildDetailRow(String label, String value) {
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
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showStockAdjustmentDialog(Product product) {
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();
    String adjustmentType = 'in';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Adjust Stock - ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Stock: ${product.currentStock} ${product.unit}'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: adjustmentType,
              decoration: const InputDecoration(labelText: 'Adjustment Type'),
              items: const [
                DropdownMenuItem(value: 'in', child: Text('Stock In')),
                DropdownMenuItem(value: 'out', child: Text('Stock Out')),
                DropdownMenuItem(value: 'adjustment', child: Text('Adjustment')),
              ],
              onChanged: (value) => adjustmentType = value!,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              decoration: InputDecoration(labelText: 'Quantity (${product.unit})'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(labelText: 'Reason'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text) ?? 0;
              if (quantity > 0 && reasonController.text.isNotEmpty) {
                final adjustedQuantity = adjustmentType == 'out' ? -quantity : quantity;
                
                await context.read<InventoryService>().adjustStock(
                  product.id ?? '',
                  adjustedQuantity,
                  reasonController.text,
                  context.read<UserManagementService>().currentUser!.id,
                );

                // Record team activity
                await context.read<CollaborationService>().recordActivity(
                  activityType: ActivityType.stockAdjusted,
                  entity: 'product',
                  entityId: product.id ?? '',
                  description: 'Adjusted stock for ${product.name}: $adjustedQuantity ${product.unit}',
                  isImportant: true,
                );

                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stock adjusted successfully')),
                );
              }
            },
            child: const Text('Adjust'),
          ),
        ],
      ),
    );
  }

  void _showProductHistory(Product product) {
    final movements = context.read<InventoryService>().getMovementsByProduct(product.id ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${product.name} - History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: movements.isEmpty
              ? const Center(child: Text('No movements found'))
              : ListView.builder(
                  itemCount: movements.length,
                  itemBuilder: (context, index) => _buildMovementCard(movements[index]),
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
          TextButton(
            onPressed: () async {
              await context.read<InventoryService>().deleteProduct(product.id ?? '');
              
              // Record team activity
              await context.read<CollaborationService>().recordActivity(
                activityType: ActivityType.productAdded,
                entity: 'product',
                entityId: product.id ?? '',
                description: 'Deleted product: ${product.name}',
                isImportant: true,
              );

              Navigator.of(context).pop();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Product deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _exportInventoryData() {
    // Implementation for exporting inventory data
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon')),
    );
  }

  void _showInventorySettings() {
    // Implementation for inventory settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings functionality coming soon')),
    );
  }
}

// Product dialog for adding/editing products
class ProductDialog extends StatefulWidget {
  final Product? product;

  const ProductDialog({Key? key, this.product}) : super(key: key);

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _barcodeController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _buyingPriceController;
  late TextEditingController _currentStockController;
  late TextEditingController _minStockController;
  late TextEditingController _unitController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    
    final product = widget.product;
    
    _nameController = TextEditingController(text: product?.name ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _barcodeController = TextEditingController(text: product?.barcode ?? '');
    _sellingPriceController = TextEditingController(text: product?.sellingPrice.toString() ?? '');
    _buyingPriceController = TextEditingController(text: product?.costPrice.toString() ?? '');
    _currentStockController = TextEditingController(text: product?.currentStock.toString() ?? '0');
    _minStockController = TextEditingController(text: product?.minStockLevel.toString() ?? '5');
    _unitController = TextEditingController(text: product?.unit ?? 'pieces');
    _descriptionController = TextEditingController(text: product?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _barcodeController.dispose();
    _sellingPriceController.dispose();
    _buyingPriceController.dispose();
    _currentStockController.dispose();
    _minStockController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product Name *'),
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category *'),
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                decoration: const InputDecoration(labelText: 'Barcode'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _sellingPriceController,
                      decoration: const InputDecoration(labelText: 'Selling Price *'),
                      keyboardType: TextInputType.number,
                      validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _buyingPriceController,
                      decoration: const InputDecoration(labelText: 'Buying Price *'),
                      keyboardType: TextInputType.number,
                      validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _currentStockController,
                      decoration: const InputDecoration(labelText: 'Current Stock'),
                      keyboardType: TextInputType.number,
                      validator: (value) => int.tryParse(value ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _minStockController,
                      decoration: const InputDecoration(labelText: 'Min Stock Level'),
                      keyboardType: TextInputType.number,
                      validator: (value) => int.tryParse(value ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(labelText: 'Unit (pieces, kg, liters)'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveProduct,
          child: Text(widget.product == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final product = Product(
        id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        category: _categoryController.text,
        barcode: _barcodeController.text.isEmpty ? 
            DateTime.now().millisecondsSinceEpoch.toString() : 
            _barcodeController.text,
        sellingPrice: double.parse(_sellingPriceController.text),
        costPrice: double.parse(_buyingPriceController.text),
        currentStock: int.parse(_currentStockController.text),
        minStockLevel: int.parse(_minStockController.text),
        unit: _unitController.text.isEmpty ? 'pieces' : _unitController.text,
        description: _descriptionController.text,
        createdAt: widget.product?.createdAt ?? now,
        updatedAt: now,
      );

      final inventoryService = context.read<InventoryService>();
      final collaborationService = context.read<CollaborationService>();

      if (widget.product == null) {
        await inventoryService.addProduct(product);
        await collaborationService.recordActivity(
          activityType: ActivityType.productAdded,
          entity: 'product',
          entityId: product.id ?? '',
          description: 'Added new product: ${product.name}',
          isImportant: true,
        );
      } else {
        await inventoryService.updateProduct(product);
        await collaborationService.recordActivity(
          activityType: ActivityType.productAdded,
          entity: 'product',
          entityId: product.id ?? '',
          description: 'Updated product: ${product.name}',
        );
      }

      Navigator.of(context).pop(true);
    }
  }
}