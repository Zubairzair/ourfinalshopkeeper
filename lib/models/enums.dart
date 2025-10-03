// Business Enums for HisaabPlus v3.0 PKR Edition
// Common enums used across the application

// Party Types (Customer or Vendor)
enum PartyType {
  customer,
  vendor;

  String get displayName {
    switch (this) {
      case PartyType.customer:
        return 'Customer';
      case PartyType.vendor:
        return 'Vendor';
    }
  }

  static PartyType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'customer':
        return PartyType.customer;
      case 'vendor':
        return PartyType.vendor;
      default:
        return PartyType.customer;
    }
  }
}

// Invoice Status Types
enum InvoiceStatus {
  draft,
  sent,
  paid,
  overdue,
  cancelled;

  String get displayName {
    switch (this) {
      case InvoiceStatus.draft:
        return 'Draft';
      case InvoiceStatus.sent:
        return 'Sent';
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.overdue:
        return 'Overdue';
      case InvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get color {
    switch (this) {
      case InvoiceStatus.draft:
        return 'grey';
      case InvoiceStatus.sent:
        return 'blue';
      case InvoiceStatus.paid:
        return 'green';
      case InvoiceStatus.overdue:
        return 'red';
      case InvoiceStatus.cancelled:
        return 'orange';
    }
  }

  static InvoiceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'draft':
        return InvoiceStatus.draft;
      case 'sent':
        return InvoiceStatus.sent;
      case 'paid':
        return InvoiceStatus.paid;
      case 'overdue':
        return InvoiceStatus.overdue;
      case 'cancelled':
        return InvoiceStatus.cancelled;
      default:
        return InvoiceStatus.draft;
    }
  }
}

// Payment Methods
enum PaymentMethod {
  cash,
  bank,
  card,
  cheque,
  online;

  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.bank:
        return 'Bank Transfer';
      case PaymentMethod.card:
        return 'Credit/Debit Card';
      case PaymentMethod.cheque:
        return 'Cheque';
      case PaymentMethod.online:
        return 'Online Payment';
    }
  }
}

// Priority Levels
enum Priority {
  low,
  medium,
  high;

  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
    }
  }

  String get color {
    switch (this) {
      case Priority.low:
        return 'green';
      case Priority.medium:
        return 'orange';
      case Priority.high:
        return 'red';
    }
  }
}

// Stock Movement Types
enum StockMovementType {
  stockIn,
  stockOut,
  adjustment;

  String get displayName {
    switch (this) {
      case StockMovementType.stockIn:
        return 'Stock In';
      case StockMovementType.stockOut:
        return 'Stock Out';
      case StockMovementType.adjustment:
        return 'Adjustment';
    }
  }
}

// User Permissions
enum Permission {
  viewDashboard,
  editDashboard,
  createInvoice,
  viewInvoice,
  editInvoice,
  deleteInvoice,
  viewReports,
  editReports,
  manageInventory,
  viewInventory,
  adjustStock,
  manageCustomers,
  manageVendors,
  manageAccounts,
  viewSettings,
  editSettings,
  manageSettings,
  manageUsers,
  viewUsers,
  exportData,
  importData,
  manageBackup,
  accessAuditTrail,
  manageIntegrations;

  String get displayName {
    switch (this) {
      case Permission.viewDashboard:
        return 'View Dashboard';
      case Permission.editDashboard:
        return 'Edit Dashboard';
      case Permission.createInvoice:
        return 'Create Invoice';
      case Permission.viewInvoice:
        return 'View Invoice';
      case Permission.editInvoice:
        return 'Edit Invoice';
      case Permission.deleteInvoice:
        return 'Delete Invoice';
      case Permission.viewReports:
        return 'View Reports';
      case Permission.editReports:
        return 'Edit Reports';
      case Permission.manageInventory:
        return 'Manage Inventory';
      case Permission.viewInventory:
        return 'View Inventory';
      case Permission.adjustStock:
        return 'Adjust Stock';
      case Permission.manageCustomers:
        return 'Manage Customers';
      case Permission.manageVendors:
        return 'Manage Vendors';
      case Permission.manageAccounts:
        return 'Manage Accounts';
      case Permission.viewSettings:
        return 'View Settings';
      case Permission.editSettings:
        return 'Edit Settings';
      case Permission.manageSettings:
        return 'Manage Settings';
      case Permission.manageUsers:
        return 'Manage Users';
      case Permission.viewUsers:
        return 'View Users';
      case Permission.exportData:
        return 'Export Data';
      case Permission.importData:
        return 'Import Data';
      case Permission.manageBackup:
        return 'Manage Backup';
      case Permission.accessAuditTrail:
        return 'Access Audit Trail';
      case Permission.manageIntegrations:
        return 'Manage Integrations';
    }
  }
}

// User Roles
enum UserRole {
  admin,
  manager,
  staff,
  viewer;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.manager:
        return 'Manager';
      case UserRole.staff:
        return 'Staff';
      case UserRole.viewer:
        return 'Viewer';
    }
  }

  List<Permission> get permissions {
    switch (this) {
      case UserRole.admin:
        return Permission.values; // All permissions
      case UserRole.manager:
        return [
          Permission.viewDashboard,
          Permission.createInvoice,
          Permission.viewInvoice,
          Permission.editInvoice,
          Permission.viewReports,
          Permission.manageInventory,
          Permission.manageCustomers,
          Permission.manageVendors,
          Permission.viewSettings,
          Permission.exportData,
        ];
      case UserRole.staff:
        return [
          Permission.viewDashboard,
          Permission.createInvoice,
          Permission.viewInvoice,
          Permission.editInvoice,
          Permission.manageInventory,
          Permission.manageCustomers,
        ];
      case UserRole.viewer:
        return [
          Permission.viewDashboard,
          Permission.viewInvoice,
          Permission.viewReports,
        ];
    }
  }
}

// Currency Types (for future expansion)
enum CurrencyType {
  pkr,
  usd,
  eur,
  gbp;

  String get symbol {
    switch (this) {
      case CurrencyType.pkr:
        return 'Rs.';
      case CurrencyType.usd:
        return '\$';
      case CurrencyType.eur:
        return '€';
      case CurrencyType.gbp:
        return '£';
    }
  }

  String get code {
    switch (this) {
      case CurrencyType.pkr:
        return 'PKR';
      case CurrencyType.usd:
        return 'USD';
      case CurrencyType.eur:
        return 'EUR';
      case CurrencyType.gbp:
        return 'GBP';
    }
  }

  String get name {
    switch (this) {
      case CurrencyType.pkr:
        return 'Pakistani Rupee';
      case CurrencyType.usd:
        return 'US Dollar';
      case CurrencyType.eur:
        return 'Euro';
      case CurrencyType.gbp:
        return 'British Pound';
    }
  }
}

// Account Types for Credit/Debit management
enum AccountType {
  receivable,
  payable;

  String get displayName {
    switch (this) {
      case AccountType.receivable:
        return 'Receivable';
      case AccountType.payable:
        return 'Payable';
    }
  }
}