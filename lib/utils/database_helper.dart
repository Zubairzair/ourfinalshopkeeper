// Database Helper for HisaabPlus v3.0
// SQLite database management with advanced features

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  static DatabaseHelper get instance => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb) {
      // Web platform doesn't support file system
      throw UnsupportedError('Database not supported on web platform');
    }

    // Initialize FFI for desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path = join(await getDatabasesPath(), 'hisaab_plus_v3.db');
    
    if (kDebugMode) {
      debugPrint('🗄️ Database path: $path');
    }

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Enable foreign key constraints
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    if (kDebugMode) {
      debugPrint('✅ Database created with version $version');
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (kDebugMode) {
      debugPrint('🔄 Upgrading database from version $oldVersion to $newVersion');
    }

    if (oldVersion < 2) {
      // Add new columns for v2
      await db.execute('ALTER TABLE parties ADD COLUMN priority TEXT DEFAULT "medium"');
      await db.execute('ALTER TABLE products ADD COLUMN low_stock_alert INTEGER DEFAULT 5');
    }

    if (oldVersion < 3) {
      // Add audit trail table for v3
      await db.execute('''
        CREATE TABLE IF NOT EXISTS audit_trail (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          user_name TEXT NOT NULL,
          action TEXT NOT NULL,
          entity TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          old_data TEXT,
          new_data TEXT,
          timestamp TEXT NOT NULL,
          device_info TEXT,
          ip_address TEXT
        )
      ''');
    }
  }

  Future<void> _createTables(Database db) async {
    // Parties table (Customers and Vendors)
    await db.execute('''
      CREATE TABLE parties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT DEFAULT '',
        address TEXT DEFAULT '',
        company_name TEXT,
        tax_id TEXT,
        credit_limit REAL DEFAULT 0.0,
        current_balance REAL DEFAULT 0.0,
        payment_terms TEXT DEFAULT 'Net 30',
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        notes TEXT,
        website TEXT,
        contact_person TEXT DEFAULT '',
        category TEXT DEFAULT 'General',
        priority TEXT DEFAULT 'medium'
      )
    ''');

    // Party transactions table
    await db.execute('''
      CREATE TABLE party_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        party_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        balance_before REAL NOT NULL,
        balance_after REAL NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        reference_number TEXT,
        payment_method TEXT,
        FOREIGN KEY (party_id) REFERENCES parties (id) ON DELETE CASCADE
      )
    ''');

    // Products table
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT DEFAULT 'General',
        unit TEXT DEFAULT 'Piece',
        purchase_price REAL DEFAULT 0.0,
        sale_price REAL NOT NULL,
        current_stock INTEGER DEFAULT 0,
        minimum_stock INTEGER DEFAULT 5,
        low_stock_alert INTEGER DEFAULT 5,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        description TEXT,
        barcode TEXT,
        supplier_id INTEGER,
        tax_rate REAL DEFAULT 0.0,
        FOREIGN KEY (supplier_id) REFERENCES parties (id)
      )
    ''');

    // Stock transactions table
    await db.execute('''
      CREATE TABLE stock_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL DEFAULT 0.0,
        stock_before INTEGER NOT NULL,
        stock_after INTEGER NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        reference_number TEXT,
        user_id TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    // Invoices table
    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT NOT NULL UNIQUE,
        party_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        due_date TEXT,
        subtotal REAL NOT NULL,
        tax_amount REAL DEFAULT 0.0,
        discount_amount REAL DEFAULT 0.0,
        total_amount REAL NOT NULL,
        paid_amount REAL DEFAULT 0.0,
        status TEXT DEFAULT 'pending',
        payment_method TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        created_by TEXT,
        FOREIGN KEY (party_id) REFERENCES parties (id)
      )
    ''');

    // Invoice items table
    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        total_price REAL NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // Expenses table
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        payment_method TEXT DEFAULT 'cash',
        vendor_id INTEGER,
        receipt_image TEXT,
        is_recurring INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (vendor_id) REFERENCES parties (id)
      )
    ''');

    // Financial accounts table
    await db.execute('''
      CREATE TABLE financial_accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        current_balance REAL DEFAULT 0.0,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        description TEXT
      )
    ''');

    // Account transactions table
    await db.execute('''
      CREATE TABLE account_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        account_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        balance_before REAL NOT NULL,
        balance_after REAL NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        reference_number TEXT,
        party_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (account_id) REFERENCES financial_accounts (id) ON DELETE CASCADE,
        FOREIGN KEY (party_id) REFERENCES parties (id)
      )
    ''');

    // Settings table
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Audit trail table
    await db.execute('''
      CREATE TABLE audit_trail (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        user_name TEXT NOT NULL,
        action TEXT NOT NULL,
        entity TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        old_data TEXT,
        new_data TEXT,
        timestamp TEXT NOT NULL,
        device_info TEXT,
        ip_address TEXT
      )
    ''');

    // Create indexes for better performance
    await _createIndexes(db);

    // Insert default data
    await _insertDefaultData(db);
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('CREATE INDEX idx_parties_type ON parties(type)');
    await db.execute('CREATE INDEX idx_parties_name ON parties(name)');
    await db.execute('CREATE INDEX idx_party_transactions_party_id ON party_transactions(party_id)');
    await db.execute('CREATE INDEX idx_party_transactions_date ON party_transactions(date)');
    await db.execute('CREATE INDEX idx_products_category ON products(category)');
    await db.execute('CREATE INDEX idx_products_name ON products(name)');
    await db.execute('CREATE INDEX idx_stock_transactions_product_id ON stock_transactions(product_id)');
    await db.execute('CREATE INDEX idx_invoices_number ON invoices(invoice_number)');
    await db.execute('CREATE INDEX idx_invoices_party_id ON invoices(party_id)');
    await db.execute('CREATE INDEX idx_invoices_date ON invoices(date)');
    await db.execute('CREATE INDEX idx_invoice_items_invoice_id ON invoice_items(invoice_id)');
    await db.execute('CREATE INDEX idx_expenses_category ON expenses(category)');
    await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
    await db.execute('CREATE INDEX idx_account_transactions_account_id ON account_transactions(account_id)');
    await db.execute('CREATE INDEX idx_audit_trail_entity ON audit_trail(entity, entity_id)');
    await db.execute('CREATE INDEX idx_audit_trail_timestamp ON audit_trail(timestamp)');
  }

  Future<void> _insertDefaultData(Database db) async {
    // Insert default settings
    final defaultSettings = {
      'business_name': 'My Business',
      'currency': 'PKR',
      'tax_rate': '0.0',
      'invoice_prefix': 'INV',
      'theme_mode': 'system',
      'backup_enabled': 'true',
      'low_stock_alerts': 'true',
      'payment_reminders': 'true',
    };

    for (final entry in defaultSettings.entries) {
      await db.insert('settings', {
        'key': entry.key,
        'value': entry.value,
        'updated_at': DateTime.now().toIso8601String(),
      });
    }

    // Insert default financial account (Cash)
    await db.insert('financial_accounts', {
      'name': 'Cash',
      'type': 'asset',
      'current_balance': 0.0,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'description': 'Cash on hand',
    });

    if (kDebugMode) {
      debugPrint('✅ Default data inserted');
    }
  }

  // Utility methods
  Future<void> clearAllData() async {
    final db = await database;
    final tables = [
      'party_transactions',
      'parties',
      'stock_transactions',
      'products',
      'invoice_items',
      'invoices',
      'expenses',
      'account_transactions',
      'financial_accounts',
      'audit_trail',
    ];

    for (final table in tables) {
      await db.delete(table);
    }

    if (kDebugMode) {
      debugPrint('🗑️ All data cleared');
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      if (kDebugMode) {
        debugPrint('🔒 Database closed');
      }
    }
  }

  // Backup and restore methods
  Future<String> getDatabasePath() async {
    final db = await database;
    return db.path;
  }

  Future<Map<String, List<Map<String, dynamic>>>> exportAllData() async {
    final db = await database;
    final data = <String, List<Map<String, dynamic>>>{};

    final tables = [
      'parties',
      'party_transactions',
      'products',
      'stock_transactions',
      'invoices',
      'invoice_items',
      'expenses',
      'financial_accounts',
      'account_transactions',
      'settings',
    ];

    for (final table in tables) {
      data[table] = await db.query(table);
    }

    return data;
  }

  // Transaction helpers
  Future<T> executeInTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return await db.transaction(action);
  }

  // Health check
  Future<bool> isDatabaseHealthy() async {
    try {
      final db = await database;
      await db.rawQuery('SELECT 1');
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Database health check failed: $e');
      }
      return false;
    }
  }
}