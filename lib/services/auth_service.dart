import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final StreamController<User?> _userController = StreamController<User?>.broadcast();
  
  Stream<User?> get currentUserStream => _userController.stream;

  // ======== NEW METHOD ADDED HERE ========
  Future<User?> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if (token == null) {
      return null;
    }

    // Validate token with the backend
    final response = await ApiService.getProfile();
    
    if (response['success'] == true) {
      final userData = response['data']['user'];
      final user = User.fromMap(userData);
      _userController.add(user);
      return user;
    } else {
      // If token is invalid, clear it
      await signOut();
      return null;
    }
  }
  
  Future<User> signInWithEmailAndPassword(String email, String password) async {
    final response = await ApiService.login(email, password);
    
    if (response['success'] == true) {
      final userData = response['data']['user'];
      print('DEBUG: User data from backend: $userData'); // <-- ADD THIS LINE
      final user = User.fromMap(userData);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response['token']); 
      
      _userController.add(user);
      return user;
    } else {
      throw Exception(response['message'] ?? 'Login failed');
    }
  }
  
  Future<User> registerWithEmailAndPassword(
    String email, 
    String password, 
    String name, 
    String phoneNumber,
    UserType userType,
  ) async {
    final response = await ApiService.register({
      'name': name,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber, // Match backend key if different
      'userType': userType.name, // Match backend key if different
    });
    
    if (response['success'] == true) {
      final userData = response['data']['user'];
      final user = User.fromMap(userData);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response['token']); // Correctly access nested token
      
      _userController.add(user);
      return user;
    } else {
      throw Exception(response['message'] ?? 'Registration failed');
    }
  }
  
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _userController.add(null);
  }
  
  // This can be removed as tryAutoLogin provides better functionality
  // Future<User?> getCurrentUser() async { ... }
  
  void dispose() {
    _userController.close();
  }
}