// User management service - staff accounts اور roles

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_models.dart';
import '../services/audit_service.dart';

class UserManagementService extends ChangeNotifier {
  static final UserManagementService _instance = UserManagementService._internal();
  factory UserManagementService() => _instance;
  UserManagementService._internal();

  List<AppUser> _users = [];
  AppUser? _currentUser;
  bool _isLoading = false;

  List<AppUser> get users => _users;
  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  
  List<AppUser> get activeUsers => _users.where((user) => user.isActive).toList();
  List<AppUser> get staffUsers => _users.where((user) => user.role != UserRole.owner).toList();

  // Get role distribution for statistics
  Map<UserRole, int> getRoleDistribution() {
    final Map<UserRole, int> distribution = {};
    for (final user in _users) {
      distribution[user.role] = (distribution[user.role] ?? 0) + 1;
    }
    return distribution;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _loadFromLocal();
    await _createDefaultOwnerIfNeeded();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load users
      final usersJson = prefs.getString('app_users');
      if (usersJson != null) {
        final List<dynamic> usersList = jsonDecode(usersJson);
        _users = usersList.map((json) => AppUser.fromJson(json)).toList();
      }
      
      // Load current user
      final currentUserJson = prefs.getString('current_user');
      if (currentUserJson != null) {
        _currentUser = AppUser.fromJson(jsonDecode(currentUserJson));
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('app_users', jsonEncode(_users.map((u) => u.toJson()).toList()));
      if (_currentUser != null) {
        await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
      }
    } catch (e) {
      debugPrint('Error saving user data: $e');
    }
  }

  Future<void> _createDefaultOwnerIfNeeded() async {
    if (_users.isEmpty) {
      final owner = AppUser(
        id: 'owner_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Business Owner',
        email: 'owner@business.com',
        role: UserRole.owner,
        permissions: RolePermissions.getDefaultPermissions(UserRole.owner),
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        preferences: {
          'theme': 'system',
          'language': 'ur',
          'notifications': true,
        },
      );
      
      _users.add(owner);
      _currentUser = owner;
      await _saveToLocal();
    }
  }

  Future<bool> addUser(AppUser user) async {
    try {
      // Check if email already exists
      if (_users.any((u) => u.email == user.email)) {
        return false;
      }
      
      _users.add(user);
      await _saveToLocal();
      
      // Log audit trail
      await AuditService().logAction(
        action: 'create',
        entity: 'user',
        entityId: user.id,
        newData: user.toJson(),
      );
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding user: $e');
      return false;
    }
  }

  Future<bool> updateUser(AppUser updatedUser) async {
    try {
      final index = _users.indexWhere((u) => u.id == updatedUser.id);
      if (index != -1) {
        final oldUser = _users[index];
        _users[index] = updatedUser;
        
        // Update current user if it's the same user
        if (_currentUser?.id == updatedUser.id) {
          _currentUser = updatedUser;
        }
        
        await _saveToLocal();
        
        // Log audit trail
        await AuditService().logAction(
          action: 'update',
          entity: 'user',
          entityId: updatedUser.id,
          oldData: oldUser.toJson(),
          newData: updatedUser.toJson(),
        );
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating user: $e');
      return false;
    }
  }

  Future<bool> deactivateUser(String userId) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId);
      if (user.role == UserRole.owner) {
        return false; // Cannot deactivate owner
      }
      
      final updatedUser = AppUser(
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        permissions: user.permissions,
        profileImageUrl: user.profileImageUrl,
        createdAt: user.createdAt,
        lastLoginAt: user.lastLoginAt,
        isActive: false,
        preferences: user.preferences,
      );
      
      return await updateUser(updatedUser);
    } catch (e) {
      debugPrint('Error deactivating user: $e');
      return false;
    }
  }

  Future<bool> changeUserRole(String userId, UserRole newRole) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId);
      if (user.role == UserRole.owner && newRole != UserRole.owner) {
        return false; // Cannot change owner role
      }
      
      final updatedUser = AppUser(
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: newRole,
        permissions: RolePermissions.getDefaultPermissions(newRole),
        profileImageUrl: user.profileImageUrl,
        createdAt: user.createdAt,
        lastLoginAt: user.lastLoginAt,
        isActive: user.isActive,
        preferences: user.preferences,
      );
      
      return await updateUser(updatedUser);
    } catch (e) {
      debugPrint('Error changing user role: $e');
      return false;
    }
  }

  Future<bool> updateUserPermissions(String userId, List<Permission> permissions) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId);
      if (user.role == UserRole.owner) {
        return false; // Owner always has all permissions
      }
      
      final updatedUser = AppUser(
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        permissions: permissions,
        profileImageUrl: user.profileImageUrl,
        createdAt: user.createdAt,
        lastLoginAt: user.lastLoginAt,
        isActive: user.isActive,
        preferences: user.preferences,
      );
      
      return await updateUser(updatedUser);
    } catch (e) {
      debugPrint('Error updating permissions: $e');
      return false;
    }
  }

  bool checkPermission(Permission permission) {
    return _currentUser?.hasPermission(permission) ?? false;
  }

  bool canAccess(String feature) {
    return _currentUser?.canAccess(feature) ?? false;
  }

  Future<bool> switchUser(String userId) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId && u.isActive);
      
      // Update last login time
      final updatedUser = AppUser(
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        permissions: user.permissions,
        profileImageUrl: user.profileImageUrl,
        createdAt: user.createdAt,
        lastLoginAt: DateTime.now(),
        isActive: user.isActive,
        preferences: user.preferences,
      );
      
      await updateUser(updatedUser);
      _currentUser = updatedUser;
      
      // Log audit trail
      await AuditService().logAction(
        action: 'login',
        entity: 'user',
        entityId: user.id,
        newData: {'loginTime': DateTime.now().toIso8601String()},
      );
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error switching user: $e');
      return false;
    }
  }

  Future<void> updateUserPreferences(Map<String, dynamic> preferences) async {
    if (_currentUser == null) return;
    
    final updatedUser = AppUser(
      id: _currentUser!.id,
      name: _currentUser!.name,
      email: _currentUser!.email,
      phone: _currentUser!.phone,
      role: _currentUser!.role,
      permissions: _currentUser!.permissions,
      profileImageUrl: _currentUser!.profileImageUrl,
      createdAt: _currentUser!.createdAt,
      lastLoginAt: _currentUser!.lastLoginAt,
      isActive: _currentUser!.isActive,
      preferences: {...?_currentUser!.preferences, ...preferences},
    );
    
    await updateUser(updatedUser);
  }

  List<AppUser> searchUsers(String query) {
    if (query.isEmpty) return _users;
    
    return _users.where((user) {
      return user.name.toLowerCase().contains(query.toLowerCase()) ||
             user.email.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<AppUser> getUsersByRole(UserRole role) {
    return _users.where((user) => user.role == role).toList();
  }

  AppUser? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  Map<UserRole, int> getRoleDistribution() {
    final Map<UserRole, int> distribution = {};
    
    for (final user in _users.where((u) => u.isActive)) {
      distribution[user.role] = (distribution[user.role] ?? 0) + 1;
    }
    
    return distribution;
  }

  List<AppUser> getRecentlyActiveUsers() {
    final sortedUsers = List<AppUser>.from(_users.where((u) => u.isActive));
    sortedUsers.sort((a, b) => b.lastLoginAt.compareTo(a.lastLoginAt));
    return sortedUsers.take(10).toList();
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      // Log audit trail
      await AuditService().logAction(
        action: 'logout',
        entity: 'user',
        entityId: _currentUser!.id,
        newData: {'logoutTime': DateTime.now().toIso8601String()},
      );
    }
    
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    notifyListeners();
  }
}
