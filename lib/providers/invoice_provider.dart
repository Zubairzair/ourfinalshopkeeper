// Enhanced Invoice Provider - HisaabPlus v3.0 PKR Edition
// Professional invoice management with PKR integration

import 'package:flutter/foundation.dart';
import '../models/invoice.dart';
import '../models/enums.dart';
import '../utils/database_helper.dart';
import '../utils/currency_formatter.dart';

class InvoiceProvider with ChangeNotifier {
  List<Invoice> _invoices = [];
  bool _isLoading = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;

  // Business analytics with PKR formatting
  double get totalRevenue {
    return _invoices
        .where((invoice) => invoice.isPaid)
        .fold(0.0, (sum, invoice) => sum + invoice.total);
  }

  double get pendingAmount {
    return _invoices
        .where((invoice) => invoice.isPending)
        .fold(0.0, (sum, invoice) => sum + invoice.total);
  }

  double get overdueAmount {
    return _invoices
        .where((invoice) => invoice.isOverdue)
        .fold(0.0, (sum, invoice) => sum + invoice.total);
  }

  // PKR formatted analytics
  String get totalRevenuePKR => totalRevenue.toPKRCompact();
  String get pendingAmountPKR => pendingAmount.toPKRCompact();
  String get overdueAmountPKR => overdueAmount.toPKRCompact();

  // Invoice categorization
  List<Invoice> get draftInvoices => _invoices.where((i) => i.isDraft).toList();
  List<Invoice> get sentInvoices => _invoices.where((i) => i.isPending).toList();
  List<Invoice> get paidInvoices => _invoices.where((i) => i.isPaid).toList();
  
  List<Invoice> get overdueInvoices {
    final now = DateTime.now();
    return _invoices
        .where((invoice) => 
            invoice.status == InvoiceStatus.sent && 
            invoice.dueDate.isBefore(now))
        .toList();
  }

  // Load invoices from database
  Future<void> loadInvoices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> invoiceMaps = await db.query(
        'invoices',
        orderBy: 'created_at DESC',
      );
      
      _invoices = [];
      for (final invoiceMap in invoiceMaps) {
        final invoice = Invoice.fromMap(invoiceMap);
        
        // Load invoice items
        final List<Map<String, dynamic>> itemMaps = await db.query(
          'invoice_items',
          where: 'invoice_id = ?',
          whereArgs: [invoice.id],
        );
        
        final items = itemMaps.map((itemMap) => InvoiceItem.fromMap(itemMap)).toList();
        
        // Create invoice with items
        final invoiceWithItems = invoice.copyWith(items: items);
        _invoices.add(invoiceWithItems);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading invoices: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add new invoice
  Future<void> addInvoice(Invoice invoice) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.transaction((txn) async {
        // Insert invoice
        await txn.insert('invoices', invoice.toMap());
        
        // Insert invoice items
        for (final item in invoice.items) {
          await txn.insert('invoice_items', item.toMap());
        }
      });
      
      _invoices.insert(0, invoice); // Add to beginning for chronological order
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error adding invoice: $e');
      }
      rethrow;
    }
  }

  // Update existing invoice
  Future<void> updateInvoice(Invoice updatedInvoice) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.transaction((txn) async {
        // Update the invoice
        await txn.update(
          'invoices',
          updatedInvoice.toMap(),
          where: 'id = ?',
          whereArgs: [updatedInvoice.id],
        );
        
        // Delete existing invoice items
        await txn.delete(
          'invoice_items',
          where: 'invoice_id = ?',
          whereArgs: [updatedInvoice.id],
        );
        
        // Insert updated invoice items
        for (final item in updatedInvoice.items) {
          await txn.insert('invoice_items', item.toMap());
        }
      });
      
      final index = _invoices.indexWhere((invoice) => invoice.id == updatedInvoice.id);
      if (index != -1) {
        _invoices[index] = updatedInvoice;
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating invoice: $e');
      }
      rethrow;
    }
  }

  // Update invoice status
  Future<void> updateInvoiceStatus(String invoiceId, InvoiceStatus newStatus) async {
    try {
      final invoice = getInvoiceById(invoiceId);
      if (invoice == null) return;

      // Validate status transition
      if (!invoice.canTransitionTo(newStatus)) {
        throw Exception('Cannot transition from ${invoice.status.displayName} to ${newStatus.displayName}');
      }

      final db = await DatabaseHelper.instance.database;
      await db.update(
        'invoices',
        {
          'status': newStatus.name,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [invoiceId],
      );

      final index = _invoices.indexWhere((inv) => inv.id == invoiceId);
      if (index != -1) {
        _invoices[index] = _invoices[index].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating invoice status: $e');
      }
      rethrow;
    }
  }

  // Delete invoice
  Future<void> deleteInvoice(String invoiceId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      await db.transaction((txn) async {
        await txn.delete('invoices', where: 'id = ?', whereArgs: [invoiceId]);
        await txn.delete('invoice_items', where: 'invoice_id = ?', whereArgs: [invoiceId]);
      });
      
      _invoices.removeWhere((invoice) => invoice.id == invoiceId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting invoice: $e');
      }
      rethrow;
    }
  }

  // Get invoice by ID
  Invoice? getInvoiceById(String id) {
    try {
      return _invoices.firstWhere((invoice) => invoice.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get invoices by customer
  List<Invoice> getInvoicesByCustomer(int customerId) {
    return _invoices.where((invoice) => invoice.customerId == customerId).toList();
  }

  // Search invoices
  List<Invoice> searchInvoices(String query) {
    if (query.isEmpty) return _invoices;
    
    return _invoices.where((invoice) {
      return invoice.invoiceNumber.toLowerCase().contains(query.toLowerCase()) ||
             invoice.customerName.toLowerCase().contains(query.toLowerCase()) ||
             invoice.customerPhone.contains(query);
    }).toList();
  }

  // Filter invoices by status
  List<Invoice> getInvoicesByStatus(InvoiceStatus status) {
    return _invoices.where((invoice) => invoice.status == status).toList();
  }

  // Filter invoices by date range
  List<Invoice> getInvoicesByDateRange(DateTime startDate, DateTime endDate) {
    return _invoices.where((invoice) {
      return invoice.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             invoice.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  // Generate unique invoice number
  String generateInvoiceNumber() {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');
    
    // Get today's invoice count
    final today = DateTime(now.year, now.month, now.day);
    final todayInvoices = _invoices.where((invoice) {
      final invoiceDate = DateTime(invoice.date.year, invoice.date.month, invoice.date.day);
      return invoiceDate.isAtSameMomentAs(today);
    }).length;
    
    final count = todayInvoices + 1;
    return 'INV$year$month${count.toString().padLeft(3, '0')}';
  }

  // Alias for backward compatibility
  String generateNextInvoiceNumber() => generateInvoiceNumber();

  // Calculate monthly revenue
  double getMonthlyRevenue(int year, int month) {
    return _invoices
        .where((invoice) => 
            invoice.isPaid && 
            invoice.date.year == year && 
            invoice.date.month == month)
        .fold(0.0, (sum, invoice) => sum + invoice.total);
  }

  // Get top customers by revenue
  Map<String, double> getTopCustomers({int limit = 10}) {
    final Map<String, double> customerRevenue = {};
    
    for (final invoice in _invoices.where((i) => i.isPaid)) {
      customerRevenue[invoice.customerName] = 
          (customerRevenue[invoice.customerName] ?? 0) + invoice.total;
    }
    
    final sortedEntries = customerRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Map.fromEntries(sortedEntries.take(limit));
  }

  // Monthly growth calculation
  double getMonthlyGrowth() {
    final now = DateTime.now();
    final currentMonth = getMonthlyRevenue(now.year, now.month);
    final lastMonth = getMonthlyRevenue(
      now.month == 1 ? now.year - 1 : now.year,
      now.month == 1 ? 12 : now.month - 1,
    );
    
    if (lastMonth == 0) return 0;
    return ((currentMonth - lastMonth) / lastMonth) * 100;
  }

  // Clear all invoices (for testing)
  void clearInvoices() {
    _invoices.clear();
    notifyListeners();
  }
}
