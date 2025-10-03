// Advanced Invoice Screen - HisaabPlus v3.0 PKR Edition
// PKR Optimized | Professional Design | Enhanced Features

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/currency_formatter.dart';

class AdvancedInvoiceScreen extends StatefulWidget {
  const AdvancedInvoiceScreen({super.key});

  @override
  State<AdvancedInvoiceScreen> createState() => _AdvancedInvoiceScreenState();
}

class _AdvancedInvoiceScreenState extends State<AdvancedInvoiceScreen>
    with TickerProviderStateMixin {
  
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Invoice Data
  final TextEditingController _invoiceNumberController = TextEditingController(text: 'INV-1046');
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _customerAddressController = TextEditingController();
  final TextEditingController _customerPhoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  String _paymentTerms = 'Net 30';
  String _invoiceStatus = 'Draft';
  
  List<InvoiceItem> _items = [];
  double _subtotal = 0.0;
  double _discount = 0.0;
  double _total = 0.0;

  final List<String> _paymentTermsOptions = [
    'Cash on Delivery',
    'Net 15',
    'Net 30',
    'Net 45',
    'Net 60',
    'Advance Payment'
  ];

  final List<String> _statusOptions = [
    'Draft',
    'Sent',
    'Paid',
    'Overdue',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.forward();
    _addSampleItem();
    PKRFormatter.initialize();
  }

  void _addSampleItem() {
    _items.add(InvoiceItem(
      description: 'Sample Product',
      quantity: 1,
      rate: 5000.0,
    ));
    _calculateTotal();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _invoiceNumberController.dispose();
    _customerController.dispose();
    _customerAddressController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    _subtotal = _items.fold(0.0, (sum, item) => sum + item.total);
    _total = _subtotal - _discount;
    setState(() {});
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'sent':
        return Colors.blue;
      case 'overdue':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Create Invoice',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.indigo[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.preview, color: Colors.white),
            onPressed: _previewInvoice,
          ),
          IconButton(
            icon: Icon(Icons.save, color: Colors.white),
            onPressed: _saveInvoice,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Container(
            color: Colors.indigo[700],
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: [
                Tab(icon: Icon(Icons.info), text: 'Details'),
                Tab(icon: Icon(Icons.list), text: 'Items'),
                Tab(icon: Icon(Icons.preview), text: 'Preview'),
              ],
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildDetailsTab(),
            _buildItemsTab(),
            _buildPreviewTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Invoice Header
          _buildSectionCard(
            'Invoice Information',
            Icons.receipt_long,
            Colors.indigo,
            [
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      'Invoice Number',
                      _invoiceNumberController,
                      Icons.numbers,
                      readOnly: true,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _invoiceStatus,
                          isExpanded: true,
                          items: _statusOptions.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(status),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(status),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _invoiceStatus = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      'Invoice Date',
                      _invoiceDate,
                      Icons.calendar_today,
                      (date) => setState(() => _invoiceDate = date),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildDateField(
                      'Due Date',
                      _dueDate,
                      Icons.event,
                      (date) => setState(() => _dueDate = date),
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 16),

          // Customer Information
          _buildSectionCard(
            'Customer Information',
            Icons.person,
            Colors.teal,
            [
              _buildTextField(
                'Customer Name',
                _customerController,
                Icons.business,
                hint: 'Enter customer/company name',
              ),
              SizedBox(height: 16),
              _buildTextField(
                'Customer Address',
                _customerAddressController,
                Icons.location_on,
                maxLines: 3,
                hint: 'Complete address',
              ),
              SizedBox(height: 16),
              _buildTextField(
                'Phone Number',
                _customerPhoneController,
                Icons.phone,
                keyboardType: TextInputType.phone,
                hint: '+92 300 1234567',
              ),
            ],
          ),

          SizedBox(height: 16),

          // Payment Terms
          _buildSectionCard(
            'Payment Terms',
            Icons.payment,
            Colors.orange,
            [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _paymentTerms,
                    isExpanded: true,
                    items: _paymentTermsOptions.map((term) {
                      return DropdownMenuItem(
                        value: term,
                        child: Text(term),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _paymentTerms = value!;
                        // Auto-calculate due date based on payment terms
                        if (value.contains('15')) {
                          _dueDate = _invoiceDate.add(Duration(days: 15));
                        } else if (value.contains('30')) {
                          _dueDate = _invoiceDate.add(Duration(days: 30));
                        } else if (value.contains('45')) {
                          _dueDate = _invoiceDate.add(Duration(days: 45));
                        } else if (value.contains('60')) {
                          _dueDate = _invoiceDate.add(Duration(days: 60));
                        }
                      });
                    },
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Notes
          _buildSectionCard(
            'Additional Notes',
            Icons.note,
            Colors.purple,
            [
              _buildTextField(
                'Notes & Terms',
                _notesController,
                Icons.text_snippet,
                maxLines: 4,
                hint: 'Thank you for your business! Payment terms and conditions...',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsTab() {
    return Column(
      children: [
        // Items Header
        Container(
          padding: EdgeInsets.all(16),
          color: Colors.indigo[50],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invoice Items',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo[700],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addItem,
                icon: Icon(Icons.add),
                label: Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // Items List
        Expanded(
          child: _items.isEmpty
              ? _buildEmptyItemsState()
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) => _buildItemCard(_items[index], index),
                ),
        ),

        // Total Summary
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 0,
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal:', style: TextStyle(fontSize: 16)),
                  Text(_subtotal.toPKR(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Discount:', style: TextStyle(fontSize: 16, color: Colors.red[600])),
                  GestureDetector(
                    onTap: _editDiscount,
                    child: Text(
                      '-${_discount.toPKR()}',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.red[600]),
                    ),
                  ),
                ],
              ),
              Divider(thickness: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _total.toPKR(),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green[700]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Invoice Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INVOICE',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[700],
                        ),
                      ),
                      Text(
                        _invoiceNumberController.text,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(_invoiceStatus),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _invoiceStatus.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 32),

              // Dates and Customer Info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bill To:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          _customerController.text.isNotEmpty
                              ? _customerController.text
                              : 'Customer Name',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (_customerAddressController.text.isNotEmpty)
                          Text(_customerAddressController.text, style: TextStyle(color: Colors.grey[600])),
                        if (_customerPhoneController.text.isNotEmpty)
                          Text(_customerPhoneController.text, style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildPreviewField('Invoice Date:', '${_invoiceDate.day}/${_invoiceDate.month}/${_invoiceDate.year}'),
                      _buildPreviewField('Due Date:', '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}'),
                      _buildPreviewField('Terms:', _paymentTerms),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 32),

              // Items Table
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text('Description', style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 1, child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                          Expanded(flex: 2, child: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                          Expanded(flex: 2, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                        ],
                      ),
                    ),
                    ..._items.map((item) => Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: Colors.grey[200]!)),
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text(item.description)),
                          Expanded(flex: 1, child: Text('${item.quantity}', textAlign: TextAlign.center)),
                          Expanded(flex: 2, child: Text(item.unitPrice.toPKR(), textAlign: TextAlign.right)),
                          Expanded(flex: 2, child: Text(item.total.toPKR(), textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600))),
                        ],
                      ),
                    )).toList(),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Totals
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildTotalRow('Subtotal:', _subtotal.toPKR()),
                      if (_discount > 0) _buildTotalRow('Discount:', '-${_discount.toPKR()}', color: Colors.red[600]),
                      Divider(thickness: 2),
                      _buildTotalRow('Total:', _total.toPKR(), isTotal: true),
                    ],
                  ),
                ],
              ),

              if (_notesController.text.isNotEmpty) ...[
                SizedBox(height: 32),
                Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
                ),
                SizedBox(height: 8),
                Text(_notesController.text, style: TextStyle(color: Colors.grey[600])),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, Color color, List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool readOnly = false,
    int maxLines = 1,
    String? hint,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.indigo[600]!, width: 2),
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, IconData icon, Function(DateTime) onChanged) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600]),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyItemsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'No items added yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap "Add Item" to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(InvoiceItem item, int index) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item ${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _editItem(index),
                      icon: Icon(Icons.edit, color: Colors.blue[600]),
                    ),
                    IconButton(
                      onPressed: () => _removeItem(index),
                      icon: Icon(Icons.delete, color: Colors.red[600]),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              item.description,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Qty: ${item.quantity}'),
                Text('Rate: ${item.unitPrice.toPKR()}'),
                Text(
                  'Total: ${item.total.toPKR()}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewField(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label ',
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String amount, {Color? color, bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100),
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              fontSize: isTotal ? 18 : 16,
            ),
          ),
          SizedBox(width: 12),
          Text(
            amount,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              fontSize: isTotal ? 20 : 16,
              color: color ?? (isTotal ? Colors.green[700] : Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (context) => ItemDialog(
        onSave: (item) {
          setState(() {
            _items.add(item);
            _calculateTotal();
          });
        },
      ),
    );
  }

  void _editItem(int index) {
    showDialog(
      context: context,
      builder: (context) => ItemDialog(
        item: _items[index],
        onSave: (item) {
          setState(() {
            _items[index] = item;
            _calculateTotal();
          });
        },
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
      _calculateTotal();
    });
  }

  void _editDiscount() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: _discount.toString());
        return AlertDialog(
          title: Text('Edit Discount'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Discount Amount',
              prefixText: 'Rs. ',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _discount = double.tryParse(controller.text) ?? 0.0;
                  _calculateTotal();
                });
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _previewInvoice() {
    _tabController.animateTo(2);
  }

  void _saveInvoice() {
    // TODO: Implement save functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invoice saved successfully!'),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

// Invoice Item Model
class InvoiceItem {
  String description;
  int quantity;
  double rate;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.rate,
  });

  double get total => quantity * rate;
}

// Item Dialog for adding/editing items
class ItemDialog extends StatefulWidget {
  final InvoiceItem? item;
  final Function(InvoiceItem) onSave;

  const ItemDialog({super.key, this.item, required this.onSave});

  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  late TextEditingController _descriptionController;
  late TextEditingController _quantityController;
  late TextEditingController _rateController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.item?.description ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.item?.quantity.toString() ?? '1',
    );
    _rateController = TextEditingController(
      text: widget.item?.rate.toString() ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add Item' : 'Edit Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _rateController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Rate',
                    prefixText: 'Rs. ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final description = _descriptionController.text.trim();
            final quantity = int.tryParse(_quantityController.text) ?? 1;
            final rate = double.tryParse(_rateController.text) ?? 0.0;

            if (description.isNotEmpty && rate > 0) {
              widget.onSave(InvoiceItem(
                description: description,
                quantity: quantity,
                rate: rate,
              ));
              Navigator.pop(context);
            }
          },
          child: Text('Save'),
        ),
      ],
    );
  }
}