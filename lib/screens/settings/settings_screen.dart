// Advanced Settings Screen - HisaabPlus v3.0 PKR Edition
// PKR Only | Modern UI | Enhanced Business Features

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  
  // Settings State
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _autoBackup = true;
  bool _biometricAuth = false;
  bool _cloudSync = false;
  bool _showCurrencySymbol = true;
  bool _useThousandSeparator = true;
  int _decimalPlaces = 2;
  
  String _businessCategory = 'General Trading';
  String _invoicePrefix = 'INV';
  int _invoiceStartNumber = 1001;
  String _defaultPaymentTerms = 'Net 30';
  String _companyName = 'Your Business Name';
  String _businessEmail = 'business@email.com';
  String _businessPhone = '+92 300 1234567';
  String _businessAddress = 'Pakistan';
  String _ntnnumber = '';
  String _strnnumber = '';

  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<String> _businessCategories = [
    'General Trading', 'Retail', 'Wholesale', 'Manufacturing', 
    'Services', 'Technology', 'Healthcare', 'Education', 'Import/Export',
    'Textile', 'Electronics', 'Food & Beverages', 'Other'
  ];
  
  final List<String> _paymentTerms = [
    'Cash on Delivery', 'Net 15', 'Net 30', 'Net 45', 'Net 60', 'Advance Payment'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _loadSettings();
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
      _autoBackup = prefs.getBool('auto_backup') ?? true;
      _biometricAuth = prefs.getBool('biometric_auth') ?? false;
      _cloudSync = prefs.getBool('cloud_sync') ?? false;
      _showCurrencySymbol = prefs.getBool('show_currency_symbol') ?? true;
      _useThousandSeparator = prefs.getBool('use_thousand_separator') ?? true;
      _decimalPlaces = prefs.getInt('decimal_places') ?? 2;
      
      _businessCategory = prefs.getString('business_category') ?? 'General Trading';
      _invoicePrefix = prefs.getString('invoice_prefix') ?? 'INV';
      _invoiceStartNumber = prefs.getInt('invoice_start_number') ?? 1001;
      _defaultPaymentTerms = prefs.getString('default_payment_terms') ?? 'Net 30';
      _companyName = prefs.getString('company_name') ?? 'Your Business Name';
      _businessEmail = prefs.getString('business_email') ?? 'business@email.com';
      _businessPhone = prefs.getString('business_phone') ?? '+92 300 1234567';
      _businessAddress = prefs.getString('business_address') ?? 'Pakistan';
      _ntnnumber = prefs.getString('ntn_number') ?? '';
      _strnnumber = prefs.getString('strn_number') ?? '';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('dark_mode_enabled', _darkModeEnabled);
    await prefs.setBool('auto_backup', _autoBackup);
    await prefs.setBool('biometric_auth', _biometricAuth);
    await prefs.setBool('cloud_sync', _cloudSync);
    await prefs.setBool('show_currency_symbol', _showCurrencySymbol);
    await prefs.setBool('use_thousand_separator', _useThousandSeparator);
    await prefs.setInt('decimal_places', _decimalPlaces);
    
    await prefs.setString('business_category', _businessCategory);
    await prefs.setString('invoice_prefix', _invoicePrefix);
    await prefs.setInt('invoice_start_number', _invoiceStartNumber);
    await prefs.setString('default_payment_terms', _defaultPaymentTerms);
    await prefs.setString('company_name', _companyName);
    await prefs.setString('business_email', _businessEmail);
    await prefs.setString('business_phone', _businessPhone);
    await prefs.setString('business_address', _businessAddress);
    await prefs.setString('ntn_number', _ntnnumber);
    await prefs.setString('strn_number', _strnnumber);
  }

  String _formatPreviewAmount(double amount) {
    String formatted = amount.toStringAsFixed(_decimalPlaces);
    
    if (_useThousandSeparator) {
      // Pakistani number formatting (1,00,000)
      List<String> parts = formatted.split('.');
      String wholePart = parts[0];
      String decimalPart = parts.length > 1 ? parts[1] : '';
      
      // Reverse the string for easier insertion
      String reversed = wholePart.split('').reversed.join();
      String result = '';
      
      for (int i = 0; i < reversed.length; i++) {
        if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) {
          result += ',';
        }
        result += reversed[i];
      }
      
      wholePart = result.split('').reversed.join();
      formatted = decimalPart.isNotEmpty ? '$wholePart.$decimalPart' : wholePart;
    }
    
    return _showCurrencySymbol ? '₨ $formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkModeEnabled ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Advanced Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _darkModeEnabled ? Colors.white : Colors.black87,
          ),
        ),
        backgroundColor: _darkModeEnabled ? Colors.grey[800] : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(
          color: _darkModeEnabled ? Colors.white : Colors.black87,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.green[600]),
            onPressed: () {
              _saveSettings();
              _showSnackBar('Settings saved successfully!');
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Container(
            color: _darkModeEnabled ? Colors.grey[800] : Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.blue[700],
              unselectedLabelColor: Colors.grey[500],
              indicatorColor: Colors.blue[700],
              indicatorWeight: 3,
              tabs: [
                Tab(icon: Icon(Icons.business), text: 'Business'),
                Tab(icon: Icon(Icons.currency_rupee), text: 'PKR Settings'),
                Tab(icon: Icon(Icons.receipt_long), text: 'Invoice'),
                Tab(icon: Icon(Icons.settings), text: 'App'),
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
            _buildBusinessProfileTab(),
            _buildPKRSettingsTab(),
            _buildInvoiceSettingsTab(),
            _buildAppSettingsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessProfileTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[600]!, Colors.blue[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.business_center,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Business Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Manage your business information',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Business Information Card
          _buildAdvancedCard(
            'Company Information',
            Icons.info_outline,
            Colors.orange[600]!,
            [
              _buildTextField(
                'Company Name',
                _companyName,
                Icons.business,
                (value) => _companyName = value,
              ),
              SizedBox(height: 16),
              _buildTextField(
                'Business Email',
                _businessEmail,
                Icons.email,
                (value) => _businessEmail = value,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),
              _buildTextField(
                'Business Phone',
                _businessPhone,
                Icons.phone,
                (value) => _businessPhone = value,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),
              _buildTextField(
                'Business Address',
                _businessAddress,
                Icons.location_on,
                (value) => _businessAddress = value,
                maxLines: 3,
              ),
            ],
          ),

          SizedBox(height: 16),

          // Tax Information Card
          _buildAdvancedCard(
            'Tax Information (Optional)',
            Icons.receipt,
            Colors.purple[600]!,
            [
              _buildTextField(
                'NTN Number',
                _ntnnumber,
                Icons.numbers,
                (value) => _ntnnumber = value,
                hint: 'National Tax Number',
              ),
              SizedBox(height: 16),
              _buildTextField(
                'STRN Number',
                _strnnumber,
                Icons.confirmation_number,
                (value) => _strnnumber = value,
                hint: 'Sales Tax Registration Number',
              ),
            ],
          ),

          SizedBox(height: 16),

          // Business Category Card
          _buildAdvancedCard(
            'Business Category',
            Icons.category,
            Colors.green[600]!,
            [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _businessCategory,
                    isExpanded: true,
                    icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                    items: _businessCategories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _businessCategory = value ?? 'General Trading';
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPKRSettingsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PKR Header Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[700]!, Colors.green[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.currency_rupee,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pakistani Rupee (PKR)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Primary Business Currency',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 20),
          
          // PKR Display Settings
          _buildAdvancedCard(
            'Currency Display Options',
            Icons.settings,
            Colors.blue[700]!,
            [
              _buildSwitchTile(
                'Show Currency Symbol (₨)',
                'Display ₨ before amounts',
                _showCurrencySymbol,
                (value) {
                  setState(() {
                    _showCurrencySymbol = value;
                  });
                },
              ),
              
              _buildSwitchTile(
                'Thousand Separators',
                'Format as 1,00,000 (Pakistani numbering)',
                _useThousandSeparator,
                (value) {
                  setState(() {
                    _useThousandSeparator = value;
                  });
                },
              ),
              
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Decimal Places',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Number of decimal places to show',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _decimalPlaces,
                        items: [0, 1, 2].map((places) {
                          return DropdownMenuItem(
                            value: places,
                            child: Text(places.toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _decimalPlaces = value ?? 2;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Sample Display
          _buildAdvancedCard(
            'Preview',
            Icons.preview,
            Colors.purple[700]!,
            [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.grey[100]!, Colors.grey[50]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Text(
                      'Sample Amount',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _formatPreviewAmount(125000.50),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceSettingsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Invoice Header Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple[600]!, Colors.purple[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invoice Settings',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Customize invoice generation',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Invoice Numbering Card
          _buildAdvancedCard(
            'Invoice Numbering',
            Icons.format_list_numbered,
            Colors.indigo[600]!,
            [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTextField(
                      'Invoice Prefix',
                      _invoicePrefix,
                      Icons.label,
                      (value) => _invoicePrefix = value,
                      hint: 'INV',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: _buildTextField(
                      'Starting Number',
                      _invoiceStartNumber.toString(),
                      Icons.numbers,
                      (value) => _invoiceStartNumber = int.tryParse(value) ?? 1001,
                      keyboardType: TextInputType.number,
                      hint: '1001',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[600], size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Next invoice will be: $_invoicePrefix-${_invoiceStartNumber.toString().padLeft(4, '0')}',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Payment Terms Card
          _buildAdvancedCard(
            'Default Payment Terms',
            Icons.payment,
            Colors.teal[600]!,
            [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _defaultPaymentTerms,
                    isExpanded: true,
                    icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                    items: _paymentTerms.map((term) {
                      return DropdownMenuItem(
                        value: term,
                        child: Text(term),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _defaultPaymentTerms = value ?? 'Net 30';
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppSettingsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Settings Header Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal[600]!, Colors.teal[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withValues(alpha: 0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.settings,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'App Preferences',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Personalize your experience',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // General Settings Card
          _buildAdvancedCard(
            'General Settings',
            Icons.tune,
            Colors.orange[600]!,
            [
              _buildSwitchTile(
                'Notifications',
                'Receive app notifications',
                _notificationsEnabled,
                (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
              
              _buildSwitchTile(
                'Dark Mode',
                'Use dark theme',
                _darkModeEnabled,
                (value) {
                  setState(() {
                    _darkModeEnabled = value;
                  });
                },
              ),
            ],
          ),

          SizedBox(height: 16),

          // Security Settings Card
          _buildAdvancedCard(
            'Security & Backup',
            Icons.security,
            Colors.red[600]!,
            [
              _buildSwitchTile(
                'Biometric Authentication',
                'Use fingerprint/face unlock',
                _biometricAuth,
                (value) {
                  setState(() {
                    _biometricAuth = value;
                  });
                },
              ),
              
              _buildSwitchTile(
                'Auto Backup',
                'Automatically backup data',
                _autoBackup,
                (value) {
                  setState(() {
                    _autoBackup = value;
                  });
                },
              ),
              
              _buildSwitchTile(
                'Cloud Sync',
                'Sync data across devices',
                _cloudSync,
                (value) {
                  setState(() {
                    _cloudSync = value;
                  });
                },
              ),
            ],
          ),

          SizedBox(height: 16),

          // About Section
          _buildAdvancedCard(
            'About',
            Icons.info,
            Colors.blue[600]!,
            [
              _buildInfoTile('Version', '3.0.0 PKR Edition'),
              _buildInfoTile('Build', 'PKR.2025.001'),
              _buildInfoTile('Developer', 'MavCodeAI'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _showAboutDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 8),
                    Text('App Information'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedCard(String title, IconData icon, Color accentColor, List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: _darkModeEnabled ? Colors.grey[800] : Colors.white,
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
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _darkModeEnabled ? Colors.white : accentColor,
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
    String value,
    IconData icon,
    Function(String) onChanged, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? hint,
  }) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
        ),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: _darkModeEnabled ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.green[600],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: _darkModeEnabled ? Colors.white70 : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _darkModeEnabled ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.currency_rupee, color: Colors.green[600]),
            SizedBox(width: 8),
            Text('HisaabPlus PKR Edition'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version 3.0.0 PKR Edition',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text('🇵🇰 Designed specifically for Pakistani businesses'),
            Text('💰 Optimized for PKR currency'),
            Text('📊 Advanced business management'),
            Text('🔒 Enhanced security features'),
            Text('📱 Modern mobile-first design'),
            SizedBox(height: 16),
            Text(
              '🚀 Key Features:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text('• PKR-only currency system'),
            Text('• Advanced invoice generation'),
            Text('• Customer & vendor management'),
            Text('• Comprehensive reporting'),
            Text('• Gemini AI integration'),
            Text('• Professional PDF invoices'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}