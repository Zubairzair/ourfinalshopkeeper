import 'package:flutter_test/flutter_test.dart';
import '../../lib/providers/invoice_provider.dart';
import '../../lib/models/invoice.dart';
import '../../lib/models/party.dart';
import '../../lib/models/enums.dart';

void main() {
  group('Invoice Provider Tests', () {
    late InvoiceProvider invoiceProvider;
    late Party testCustomer;
    
    setUp(() {
      invoiceProvider = InvoiceProvider();
      testCustomer = Party(
        id: 1,
        name: 'Test Customer',
        email: 'test@customer.com',
        phone: '03001234567',
        address: 'Test Address, Karachi',
        type: PartyType.customer,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    });

    test('Create new invoice', () async {
      final invoice = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-001',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await invoiceProvider.addInvoice(invoice);
      
      expect(invoiceProvider.invoices.length, equals(1));
      expect(invoiceProvider.invoices.first.invoiceNumber, equals('INV-001'));
    });

    test('Update invoice status', () async {
      final invoice = Invoice(
        id: '1',
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-002',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await invoiceProvider.addInvoice(invoice);
      await invoiceProvider.updateInvoiceStatus('1', InvoiceStatus.sent);
      
      final updatedInvoice = invoiceProvider.getInvoiceById('1');
      expect(updatedInvoice?.status, equals(InvoiceStatus.sent));
    });

    test('Calculate total revenue', () async {
      final invoice1 = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-003',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.paid,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      invoice1.addItem(InvoiceItem(
        productId: '1',
        productName: 'Product 1',
        quantity: 2,
        unitPrice: 1000.0,
      ));
      
      final invoice2 = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-004',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.paid,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      invoice2.addItem(InvoiceItem(
        productId: '2',
        productName: 'Product 2',
        quantity: 1,
        unitPrice: 1500.0,
      ));
      
      await invoiceProvider.addInvoice(invoice1);
      await invoiceProvider.addInvoice(invoice2);
      
      final totalRevenue = invoiceProvider.totalRevenue;
      expect(totalRevenue, equals(3500.0)); // (2*1000) + (1*1500)
    });

    test('Get overdue invoices', () async {
      final overdueDate = DateTime.now().subtract(const Duration(days: 31));
      
      final overdueInvoice = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-005',
        date: overdueDate,
        dueDate: overdueDate.add(const Duration(days: 30)),
        status: InvoiceStatus.sent,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final currentInvoice = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-006',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.sent,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await invoiceProvider.addInvoice(overdueInvoice);
      await invoiceProvider.addInvoice(currentInvoice);
      
      final overdueInvoices = invoiceProvider.overdueInvoices;
      
      expect(overdueInvoices.length, equals(1));
      expect(overdueInvoices.first.invoiceNumber, equals('INV-005'));
    });

    test('Search invoices by customer', () async {
      final customer2 = Party(
        id: 2,
        name: 'Another Customer',
        email: 'another@customer.com',
        phone: '03009876543',
        address: 'Another Address, Lahore',
        type: PartyType.customer,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final invoice1 = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: 'INV-007',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final invoice2 = Invoice(
        customerId: customer2.id!,
        invoiceNumber: 'INV-008',
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
        customerName: customer2.name,
        customerPhone: customer2.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await invoiceProvider.addInvoice(invoice1);
      await invoiceProvider.addInvoice(invoice2);
      
      final customer1Invoices = invoiceProvider.getInvoicesByCustomer(testCustomer.id!);
      
      expect(customer1Invoices.length, equals(1));
      expect(customer1Invoices.first.invoiceNumber, equals('INV-007'));
    });

    test('Generate next invoice number', () {
      final invoiceNumber1 = invoiceProvider.generateNextInvoiceNumber();
      expect(invoiceNumber1, startsWith('INV-'));
      
      // Add an invoice and generate next number
      final invoice = Invoice(
        customerId: testCustomer.id!,
        invoiceNumber: invoiceNumber1,
        date: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        status: InvoiceStatus.draft,
        customerName: testCustomer.name,
        customerPhone: testCustomer.phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      invoiceProvider.addInvoice(invoice);
      
      final invoiceNumber2 = invoiceProvider.generateNextInvoiceNumber();
      expect(invoiceNumber2, isNot(equals(invoiceNumber1)));
      expect(invoiceNumber2, startsWith('INV-'));
    });
  });
}