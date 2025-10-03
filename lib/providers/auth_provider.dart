// lib/providers/auth_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import '../screens/auth/login_screen.dart';
import '../screens/customer/home_screen.dart';
import '../screens/vendor/vendor_dashboard_screen.dart';
import '../screens/delivery/delivery_dashboard_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../main.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  
  late StreamSubscription<User?> _userSubscription;
  
  AuthProvider() {
    _initializeUserStream();
    checkAuthStatus();
  }
  
  void _initializeUserStream() {
    _userSubscription = _authService.currentUserStream.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    _currentUser = await _authService.tryAutoLogin(); 
    _isLoading = false;
    notifyListeners();
  }
  
  void navigateBasedOnUserRole() {
    final role = _currentUser?.userType;
    if (role == null) {
      navigateToLogin();
      return;
    }

    final context = navigatorKey.currentContext;
    if (context == null) return;
    
    Widget destination;
    switch (role) {
      case UserType.customer:
        destination = const HomeScreen();
        break;
      case UserType.vendor:
        destination = const VendorDashboardScreen();
        break;
      case UserType.deliveryPartner:
        destination = const DeliveryDashboardScreen();
        break;
      case UserType.admin:
        destination = const AdminDashboardScreen();
        break;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => destination),
      (route) => false,
    );
  }
  
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isCustomer => _currentUser?.userType == UserType.customer;
  bool get isVendor => _currentUser?.userType == UserType.vendor;
  bool get isDeliveryPartner => _currentUser?.userType == UserType.deliveryPartner;
  bool get isAdmin => _currentUser?.userType == UserType.admin;
  
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.signInWithEmailAndPassword(email, password);
      _setLoading(false);
      if (_currentUser != null) {
        navigateBasedOnUserRole();
        return true;
      }
      _setError("Login failed. Please check your credentials.");
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
  
  Future<bool> register(
    String email, 
    String password, 
    String name, 
    String phoneNumber,
    UserType userType,
  ) async {
    _setLoading(true);
    _clearError();
    
    try {
      _currentUser = await _authService.registerWithEmailAndPassword(
        email, password, name, phoneNumber, userType,
      );
      _setLoading(false);
      if (_currentUser != null) {
        navigateBasedOnUserRole();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
  
  void navigateToLogin() {
    final context = navigatorKey.currentContext;
    if (context != null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentUser = null;
      notifyListeners();
      navigateToLogin();
    } catch (e) {
      _setError(e.toString());
    }
  }
  
  Future<bool> updateUserProfile({
    required String name,
    required String email,
  }) async {
    if (_currentUser == null) {
      _setError('Not authenticated');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      _currentUser = _currentUser!.copyWith(name: name, email: email);
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
  
  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      _setError('Not authenticated');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
  
  Future<bool> deleteAccount({
    required String password,
  }) async {
    if (_currentUser == null) {
      _setError('Not authenticated');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      await Future.delayed(const Duration(milliseconds: 1000));
      await signOut();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _userSubscription.cancel();
    _authService.dispose();
    super.dispose();
  }
}