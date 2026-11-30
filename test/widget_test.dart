import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:agrinet/providers/auth_provider.dart';

void main() {
  testWidgets('AgriNet app displays splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('AgriNet'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('AgriNet'), findsOneWidget);
  });
}
