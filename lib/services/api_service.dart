import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiService {

  // ============================================
  // BASE URL
  // ============================================

  static String get baseUrl => AppConfig.currentBaseUrl;

  // ============================================
  // TOKEN MANAGEMENT
  // ============================================

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ============================================
  // AUTHENTICATION
  // ============================================

  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> userData) async {

    try {

      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['token'] != null) {
        await saveToken(data['token']);
      }

      return data;

    } catch (e) {

      return {
        'success': false,
        'message': 'Network error: $e'
      };
    }
  }

  static Future<Map<String, dynamic>> login(
      String phone,
      String password,
      ) async {

    try {

      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'phone': phone,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['token'] != null) {
        await saveToken(data['token']);
      }

      return data;

    } catch (e) {

      return {
        'success': false,
        'message': 'Network error: $e'
      };
    }
  }

  static Future<void> logout() async {
    await removeToken();
  }

  static Future<bool> isLoggedIn() async {

    final token = await getToken();

    return token != null && token.isNotEmpty;
  }

  // ============================================
  // PROFILE METHODS
  // ============================================

  static Future<Map<String, dynamic>> getProfile() async {

    try {

      final token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated'
        };
      }

      final response = await http
          .get(
            Uri.parse('$baseUrl/profile'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);

    } catch (e) {

      return {
        'success': false,
        'message': 'Network error: $e'
      };
    }
  }

  static Future<bool> updateProfile(
      String field,
      String value,
      ) async {

    try {

      final token = await getToken();

      if (token == null) {
        return false;
      }

      final response = await http
          .put(
            Uri.parse('$baseUrl/profile'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'field': field,
              'value': value,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      return data['success'] == true;

    } catch (e) {

      return false;
    }
  }

  // ============================================
  // SOIL TESTS
  // ============================================

  static Future<Map<String, dynamic>> bookSoilTest(
      Map<String, dynamic> data) async {

    final token = await getToken();

    final response = await http
        .post(
          Uri.parse('$baseUrl/soil-tests'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getSoilTests() async {

    final token = await getToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/soil-tests'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // ============================================
  // CROP LISTINGS
  // ============================================

  static Future<Map<String, dynamic>> createCropListing(
      Map<String, dynamic> data) async {

    final token = await getToken();

    final response = await http
        .post(
          Uri.parse('$baseUrl/crop-listings'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMarketplace({
    String? category,
    String? search,
    String? sort,
    int limit = 50,
    int offset = 0,
  }) async {
    final params = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    if (category != null && category.toLowerCase() != 'all') {
      params['category'] = category;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (sort != null && sort.isNotEmpty) {
      params['sort'] = sort;
    }

    final uri = Uri.parse('$baseUrl/marketplace').replace(queryParameters: params);
    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMyListings() async {

    final token = await getToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/farmer/listings'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // ============================================
  // EQUIPMENT
  // ============================================

  static Future<Map<String, dynamic>> getEquipment() async {

    final response = await http
        .get(Uri.parse('$baseUrl/equipment'))
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> bookEquipment(
      Map<String, dynamic> data) async {

    final token = await getToken();

    final response = await http
        .post(
          Uri.parse('$baseUrl/equipment/book'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getEquipmentBookings() async {

    final token = await getToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/equipment/bookings'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // ============================================
  // QUESTIONS
  // ============================================

  static Future<Map<String, dynamic>> submitQuestion(
      Map<String, dynamic> data) async {

    final token = await getToken();

    final response = await http
        .post(
          Uri.parse('$baseUrl/questions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // ============================================
  // WALLET
  // ============================================

  static Future<Map<String, dynamic>> getWallet() async {

    final token = await getToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/wallet'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addTransaction({
    required double amount,
    required String type,
    required String description,
    String? idempotencyKey,
  }) async {
    final token = await getToken();
    final key = idempotencyKey ?? '${DateTime.now().microsecondsSinceEpoch}-${amount.toStringAsFixed(2)}';

    final response = await http
        .post(
          Uri.parse('$baseUrl/wallet/transaction'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
            'Idempotency-Key': key,
          },
          body: jsonEncode({
            'amount': amount,
            'type': type,
            'description': description,
            'idempotency_key': key,
          }),
        )
        .timeout(const Duration(seconds: 10));

    return jsonDecode(response.body);
  }

  // ============================================
  // TEST CONNECTION
  // ============================================

  static Future<bool> testConnection() async {

    try {

      final response = await http
          .get(Uri.parse('$baseUrl/test'))
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;

    } catch (e) {

      return false;
    }
  }
}