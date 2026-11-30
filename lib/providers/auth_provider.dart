import '../config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  Map<String, dynamic>? _profileData;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _token;
  
  // Getters - REMOVED duplicate profileData
  Map<String, dynamic>? get currentUser => _currentUser;
  Map<String, dynamic>? get profileData => _profileData;  // ← Keep only ONE
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get token => _token;
  
  String get baseUrl => AppConfig.currentBaseUrl;
  
  AuthProvider() {
    _checkAuthStatus();
  }
  
  // ============================================
  // TOKEN PERSISTENCE
  // ============================================
  
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  Future<String?> _getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  Future<void> _saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user));
  }
  
  Future<Map<String, dynamic>?> _getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }
  
  Future<void> _removeUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
  }
  
  // ============================================
  // AUTH STATUS CHECK
  // ============================================
  
  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    
    final token = await _getStoredToken();
    final user = await _getStoredUser();
    
    if (token != null && user != null) {
      _token = token;
      _currentUser = user;
      _isLoggedIn = true;
      await fetchProfile();
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // ============================================
  // LOGIN
  // ============================================
  
  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      print('📤 Login request for: $phone');
      
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));
      
      print('📥 Login response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _token = data['token'];
          _currentUser = data['user'];
          _isLoggedIn = true;
          
          await _saveToken(_token!);
          await _saveUser(_currentUser!);
          await fetchProfile();
          
          _isLoading = false;
          notifyListeners();
          print('✅ Login successful for: ${_currentUser?['name']}');
          return true;
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
      
    } catch (e) {
      print('❌ Login error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // ============================================
  // REGISTER
  // ============================================
  
  Future<bool> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      print('📝 Register: ${userData['full_name']}, ${userData['phone']}, ${userData['role']}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(userData),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        
        if (data['success'] == true) {
          _token = data['token'];
          _currentUser = data['user'];
          _isLoggedIn = true;
          
          await _saveToken(_token!);
          await _saveUser(_currentUser!);
          await fetchProfile();
          
          _isLoading = false;
          notifyListeners();
          print('✅ Registration successful!');
          return true;
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
      
    } catch (e) {
      print('❌ Registration error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // ============================================
  // LOGOUT
  // ============================================
  
  Future<void> logout() async {
    await _removeToken();
    await _removeUser();
    _token = null;
    _currentUser = null;
    _profileData = null;
    _isLoggedIn = false;
    notifyListeners();
    print('🔓 User logged out');
  }
  
  // ============================================
  // PROFILE METHODS
  // ============================================
  
  Future<void> fetchProfile() async {
    if (_token == null) return;
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _profileData = data['data'];
          notifyListeners();
          print('✅ Profile fetched successfully');
        }
      }
    } catch (e) {
      print('❌ Fetch profile error: $e');
    }
  }
  
  Future<bool> updateProfileField(String field, String value) async {
    if (_token == null) return false;
    
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({field: value}),
      ).timeout(const Duration(seconds: 10));
      
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        await fetchProfile();
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Update profile error: $e');
      return false;
    }
  }
  
  // ============================================
  // FEATURE ACCESS CHECKS
  // ============================================
  
  bool canSellCrops() {
    if (!isFarmer()) return false;
    final farmerData = _profileData?['farmer'];
    final address = farmerData?['address'];
    return address != null && address.toString().isNotEmpty;
  }
  
  bool canWithdraw() {
    if (!isFarmer()) return false;
    final bankData = _profileData?['bank'];
    final accountNumber = bankData?['bank_account_number'];
    return accountNumber != null && accountNumber.toString().isNotEmpty;
  }
  
  bool canPlaceOrder() {
    if (!isBuyer()) return false;
    final buyerData = _profileData?['buyer'];
    final address = buyerData?['address'];
    return address != null && address.toString().isNotEmpty;
  }
  
  bool canBulkOrder() {
    if (!isBuyer()) return false;
    final buyerData = _profileData?['buyer'];
    final gstNumber = buyerData?['gst_number'];
    return gstNumber != null && gstNumber.toString().isNotEmpty;
  }
  
  // ============================================
  // ROLE CHECKS
  // ============================================
  
  bool isFarmer() {
    return _currentUser?['role'] == 'farmer';
  }
  
  bool isBuyer() {
    return _currentUser?['role'] == 'buyer';
  }
}