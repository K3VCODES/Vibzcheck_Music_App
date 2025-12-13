import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:vibzcheck/screens/login_screen.dart';
import 'package:vibzcheck/services/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  testWidgets('Login validation shows errors on empty submit', (tester) async {
    final mockAuth = MockAuthService();

    await tester.pumpWidget(
      Provider<AuthService>.value(
        value: mockAuth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('loginButton')));
    await tester.pump();

    expect(find.text('Enter an email'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);
  });
}
