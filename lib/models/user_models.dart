// User management اور role-based access کے لیے models

enum UserRole {
  owner,
  manager,
  staff,
  accountant,
  viewer;

  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.manager:
        return 'Manager';
      case UserRole.staff:
        return 'Staff';
      case UserRole.accountant:
        return 'Accountant';
      case UserRole.viewer:
        return 'Viewer';
    }
  }
}

enum Permission {
  // Dashboard permissions
  viewDashboard,
  editDashboard,
  
  // Invoice permissions
  createInvoice,
  editInvoice,
  deleteInvoice,
  viewInvoice,
  
  // Inventory permissions
  manageInventory,
  viewInventory,
  adjustStock,
  
  // Financial permissions
  viewReports,
  editReports,
  manageAccounts,
  
  // User management
  manageUsers,
  viewUsers,
  
  // Settings
  manageSettings,
  viewSettings,
  
  // Backup/Sync
  manageBackup,
  
  // Advanced features
  accessAuditTrail,
  manageIntegrations,
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final UserRole role;
  final List<Permission> permissions;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final bool isActive;
  final Map<String, dynamic>? preferences;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.permissions,
    this.profileImageUrl,
    required this.createdAt,
    required this.lastLoginAt,
    this.isActive = true,
    this.preferences,
  });

  bool hasPermission(Permission permission) {
    return permissions.contains(permission);
  }

  bool canAccess(String feature) {
    switch (feature) {
      case 'dashboard':
        return hasPermission(Permission.viewDashboard);
      case 'inventory':
        return hasPermission(Permission.viewInventory) || hasPermission(Permission.manageInventory);
      case 'reports':
        return hasPermission(Permission.viewReports);
      case 'settings':
        return hasPermission(Permission.viewSettings) || hasPermission(Permission.manageSettings);
      case 'users':
        return hasPermission(Permission.viewUsers) || hasPermission(Permission.manageUsers);
      default:
        return false;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.toString(),
      'permissions': permissions.map((p) => p.toString()).toList(),
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
      'isActive': isActive,
      'preferences': preferences,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      role: UserRole.values.firstWhere((r) => r.toString() == json['role']),
      permissions: (json['permissions'] as List)
          .map((p) => Permission.values.firstWhere((perm) => perm.toString() == p))
          .toList(),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      lastLoginAt: DateTime.parse(json['lastLoginAt']),
      isActive: json['isActive'] ?? true,
      preferences: json['preferences'],
    );
  }
}

// Default permissions for each role
class RolePermissions {
  static List<Permission> getDefaultPermissions(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Permission.values; // All permissions
      
      case UserRole.manager:
        return [
          Permission.viewDashboard,
          Permission.editDashboard,
          Permission.createInvoice,
          Permission.editInvoice,
          Permission.viewInvoice,
          Permission.manageInventory,
          Permission.viewInventory,
          Permission.adjustStock,
          Permission.viewReports,
          Permission.editReports,
          Permission.manageAccounts,
          Permission.viewUsers,
          Permission.viewSettings,
          Permission.accessAuditTrail,
        ];
      
      case UserRole.accountant:
        return [
          Permission.viewDashboard,
          Permission.createInvoice,
          Permission.editInvoice,
          Permission.viewInvoice,
          Permission.viewInventory,
          Permission.viewReports,
          Permission.editReports,
          Permission.manageAccounts,
          Permission.viewSettings,
        ];
      
      case UserRole.staff:
        return [
          Permission.viewDashboard,
          Permission.createInvoice,
          Permission.viewInvoice,
          Permission.viewInventory,
          Permission.viewReports,
        ];
      
      case UserRole.viewer:
        return [
          Permission.viewDashboard,
          Permission.viewInvoice,
          Permission.viewInventory,
          Permission.viewReports,
        ];
    }
  }
}

class AuditTrailEntry {
  final String id;
  final String userId;
  final String userName;
  final String action;
  final String entity; // 'invoice', 'product', 'user' etc
  final String entityId;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final DateTime timestamp;
  final String? deviceInfo;
  final String? ipAddress;

  AuditTrailEntry({
    required this.id,
    required this.userId,
    required this.userName,
    required this.action,
    required this.entity,
    required this.entityId,
    this.oldData,
    this.newData,
    required this.timestamp,
    this.deviceInfo,
    this.ipAddress,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'action': action,
      'entity': entity,
      'entityId': entityId,
      'oldData': oldData,
      'newData': newData,
      'timestamp': timestamp.toIso8601String(),
      'deviceInfo': deviceInfo,
      'ipAddress': ipAddress,
    };
  }

  factory AuditTrailEntry.fromJson(Map<String, dynamic> json) {
    return AuditTrailEntry(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      action: json['action'],
      entity: json['entity'],
      entityId: json['entityId'],
      oldData: json['oldData'],
      newData: json['newData'],
      timestamp: DateTime.parse(json['timestamp']),
      deviceInfo: json['deviceInfo'],
      ipAddress: json['ipAddress'],
    );
  }
}
