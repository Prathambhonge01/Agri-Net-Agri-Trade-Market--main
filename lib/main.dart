import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/farmer_dashboard.dart';
import 'screens/buyer_dashboard.dart';
import 'screens/quality_check_screen.dart';
import 'screens/farmer/soil_tests_screen.dart';
import 'screens/farmer/crop_advisory_screen.dart';
import 'screens/farmer/equipment_booking_screen.dart';
import 'screens/farmer/training_videos_screen.dart';
import 'screens/farmer/farmer_payments_screen.dart';
import 'screens/buyer/delivery_tracking_screen.dart';
import 'screens/common/profile_screen.dart';
import 'screens/farmer/equipment_history_screen.dart';
import 'screens/common/wallet_screen.dart';
import 'widgets/animated_effects.dart';

void main() {
  runApp(const AgriNetApp());
}

class AgriNetApp extends StatelessWidget {
  const AgriNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'AgriNet',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: FadeSlidePageTransitionsBuilder(),
              TargetPlatform.iOS: FadeSlidePageTransitionsBuilder(),
              TargetPlatform.windows: FadeSlidePageTransitionsBuilder(),
              TargetPlatform.macOS: FadeSlidePageTransitionsBuilder(),
              TargetPlatform.linux: FadeSlidePageTransitionsBuilder(),
            },
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/home': (context) => const HomeScreen(),
          '/register': (context) => const RegisterScreen(),
          '/login': (context) => const LoginScreen(),
          '/farmer-dashboard': (context) => const FarmerDashboard(),
          '/buyer-dashboard': (context) => const BuyerDashboard(),
          // CropListingScreen uses Navigator.push with params, not pushNamed
          '/quality-check': (context) => const QualityCheckScreen(),
          '/soil-tests': (context) => const SoilTestsScreen(),
          '/crop-advisory': (context) => const CropAdvisoryScreen(),
          '/equipment-booking': (context) => const EquipmentBookingScreen(),
          '/training-videos': (context) => const TrainingVideosScreen(),
          '/farmer-payments': (context) => const FarmerPaymentsScreen(),
          '/delivery-tracking': (context) => const DeliveryTrackingScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/equipment-history': (context) => const EquipmentHistoryScreen(),
          '/wallet': (context) => const WalletScreen(),
        },
      ),
    );
  }
}