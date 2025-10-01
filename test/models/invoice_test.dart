import 'package:flutter_test/flutter_test.dart';
import '../../lib/models/invoice.dart';
import '../../lib/models/party.dart';
import '../../lib/models/product.dart';
import '../../lib/models/enums.dart';

void main() {
  group('Invoice Model Tests', () {
    late Party testCustomer;
    late Product testProduct;
    
    setUp(() {
      testCustomer = Party(
        id: 1,
        name: 'Test Customer',
        type: PartyType.customer,
        phone: '03001234567',
        email: 'test@customer.com',
        address: 'Test Address',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      testProduct = Product(
        id: '1',
        name: 'Test Product',
        category: 'Electronics',
        sellingPrice: 1000.0,
        currentStock: 100,
        minStockLevel: 10,
        unit: 'pcs',
      );
    });

    test('Create invoice with basic details', () {
      final invoice = Invoice(
        invoiceNumber: 'INV-001',
        customerId: testCustomer.id!,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
      );
      
      expect(invoice.customerId, equals(1));
      expect(invoice.invoiceNumber, equals('INV-001'));
      expect(invoice.status, equals(InvoiceStatus.draft));
      expect(invoice.items, isEmpty);
      expect(invoice.total, equals(0.0));
    });

    test('Add items to invoice and calculate total', () {
      final invoice = Invoice(
        invoiceNumber: 'INV-002',
        customerId: testCustomer.id!,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
      );
      
      final item = InvoiceItem(
        productId: testProduct.id!,
        productName: testProduct.name,
        quantity: 2.0,
        unitPrice: testProduct.sellingPrice,
      );
      
      invoice.addItem(item);
      
      expect(invoice.items.length, equals(1));
      expect(invoice.calculatedTotal, equals(2000.0));
    });

    test('Convert invoice to JSON and back', () {
      final invoice = Invoice(
        id: '1',
        invoiceNumber: 'INV-003',
        customerId: testCustomer.id!,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.sent,
      );
      
      final json = invoice.toJson();
      final recreatedInvoice = Invoice.fromJson(json);
      
      expect(recreatedInvoice.id, equals(invoice.id));
      expect(recreatedInvoice.customerId, equals(invoice.customerId));
      expect(recreatedInvoice.invoiceNumber, equals(invoice.invoiceNumber));
      expect(recreatedInvoice.status, equals(invoice.status));
    });

    test('Validate invoice status transitions', () {
      final invoice = Invoice(
        invoiceNumber: 'INV-004',
        customerId: testCustomer.id!,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
      );
      
      // Valid transitions
      expect(invoice.canTransitionTo(InvoiceStatus.sent), isTrue);
      expect(invoice.canTransitionTo(InvoiceStatus.cancelled), isTrue);
      
      final sentInvoice = invoice.copyWith(status: InvoiceStatus.sent);
      expect(sentInvoice.canTransitionTo(InvoiceStatus.paid), isTrue);
      expect(sentInvoice.canTransitionTo(InvoiceStatus.overdue), isTrue);
      
      // Invalid transitions
      final paidInvoice = invoice.copyWith(status: InvoiceStatus.paid);
      expect(paidInvoice.canTransitionTo(InvoiceStatus.draft), isFalse);
      expect(paidInvoice.canTransitionTo(InvoiceStatus.sent), isFalse);
    });

    test('PKR formatting in invoice', () {
      final invoice = Invoice(
        invoiceNumber: 'INV-005',
        customerId: testCustomer.id!,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        total: 125000.0,
      );
      
      expect(invoice.totalPKR, contains('Rs.'));
      expect(invoice.totalPKR, contains('1,25,000'));
      expect(invoice.totalCompactPKR, contains('Lac'));
    });
  });
}