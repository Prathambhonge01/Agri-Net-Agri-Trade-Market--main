import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:agrinet/providers/auth_provider.dart';
import 'package:agrinet/screens/splash_screen.dart';
import 'package:agrinet/screens/home_screen.dart';
import 'package:agrinet/screens/login_screen.dart';
import 'package:agrinet/screens/register_screen.dart';
import 'package:agrinet/screens/buyer_dashboard.dart';

Widget _wrapWithApp(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
    ],
    child: MaterialApp(
      home: child,
      routes: {
        '/home': (_) => const HomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
      },
    ),
  );
}

void main() {
  testWidgets('SplashScreen displays branding and navigates after delay', (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithApp(const SplashScreen()));

    expect(find.text('AgriNet'), findsOneWidget);
    expect(find.text('Connecting Farmers & Buyers'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Welcome to AgriNet'), findsOneWidget);
  });

  testWidgets('HomeScreen displays stats, features, and How It Works', (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithApp(const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Welcome to AgriNet'), findsOneWidget);
    expect(find.text('50,000+'), findsOneWidget);
    expect(find.text('Soil Testing'), findsAtLeastNWidgets(1));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('How It Works'), findsOneWidget);
  });

  testWidgets('LoginScreen validates phone number and password', (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithApp(const LoginScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter phone number'), findsOneWidget);
    expect(find.text('Please enter password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '123');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Enter valid 10-digit phone number'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('RegisterScreen renders form and validates inputs', (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithApp(const RegisterScreen()));
    await tester.pump();

    expect(find.text('Create Account'), findsOneWidget);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.text('Register'));
    await tester.pump();

    expect(find.text('Please enter phone number'), findsOneWidget);
  });

  testWidgets('BuyerDashboard renders marketplace items, empty, and error states', (WidgetTester tester) async {
    // Loaded state
    await tester.pumpWidget(
      _wrapWithApp(
        BuyerDashboard(
          key: const ValueKey('loaded'),
          marketplaceLoader: ({category, search, sort}) async => {
            'success': true,
            'data': [
              {
                'id': 1,
                'crop_type': 'Wheat',
                'farmer_name': 'Ram Singh',
                'price': 25,
                'unit': 'kg',
                'quality_grade': 'A',
                'rating': 4.8,
              },
            ],
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Wheat'), findsAtLeastNWidgets(1));
    expect(find.text('₹25/kg'), findsOneWidget);

    // Empty state
    await tester.pumpWidget(
      _wrapWithApp(
        BuyerDashboard(
          key: const ValueKey('empty'),
          marketplaceLoader: ({category, search, sort}) async => {
            'success': true,
            'data': [],
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No crop listings available yet'), findsOneWidget);

    // Error state
    await tester.pumpWidget(
      _wrapWithApp(
        BuyerDashboard(
          key: const ValueKey('error'),
          marketplaceLoader: ({category, search, sort}) async => {
            'success': false,
            'message': 'Service unavailable',
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Service unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
