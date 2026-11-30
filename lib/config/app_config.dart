import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'AgriNet';
  static const String appVersion = '1.0.0';

  // Environment-configurable base URL
  // For production, set via --dart-define=API_BASE_URL=https://your-api.com/api
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String devBaseUrl = 'http://localhost:5000/api';
  static const String emulatorBaseUrl = 'http://10.0.2.2:5000/api';
  static const String prodBaseUrl = 'https://api.agrinet.com/api';

  static String get currentBaseUrl {
    // 1. If explicitly set via --dart-define, use that
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;

    // 2. Production build
    if (const bool.fromEnvironment('dart.vm.product')) {
      return prodBaseUrl;
    }

    // 3. Web always uses localhost directly
    if (kIsWeb) return devBaseUrl;

    // 4. Android emulator uses special IP
    if (defaultTargetPlatform == TargetPlatform.android) {
      return emulatorBaseUrl;
    }

    // 5. iOS simulator / desktop
    return devBaseUrl;
  }
}

class ApiEndpoints {
  static String get baseUrl => AppConfig.currentBaseUrl;

  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';

  // Soil Tests
  static const String soilTests = '/soil-tests';

  // Crop Listings
  static const String cropListings = '/crop-listings';
  static const String marketplace = '/marketplace';
  static const String farmerListings = '/farmer/listings';

  // Equipment
  static const String equipment = '/equipment';
  static const String equipmentBook = '/equipment/book';
  static const String equipmentBookings = '/equipment/bookings';

  // Questions
  static const String questions = '/questions';

  // Wallet
  static const String wallet = '/wallet';
  static const String walletTransaction = '/wallet/transaction';

  // Test
  static const String test = '/test';
}