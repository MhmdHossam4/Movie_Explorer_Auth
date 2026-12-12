import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/models/account.dart';
import 'package:movie_explorer/providers/app_providers.dart';
import 'package:movie_explorer/screens/login_screen.dart';
import 'package:movie_explorer/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpLogin(WidgetTester tester, {bool withAccount = false}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  if (withAccount) {
    final AuthService service = AuthService(prefs);
    final String salt = service.createSalt();
    await service.saveAccounts(<Account>[
      Account(
        name: 'محمد',
        email: 'mohamed@example.com',
        salt: salt,
        passwordHash: service.hashPassword('secret123', salt),
      ),
    ]);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('the empty login form shows the Arabic messages',
      (WidgetTester tester) async {
    await _pumpLogin(tester);

    await tester.ensureVisible(find.text('دخول'));
    await tester.tap(find.text('دخول'));
    await tester.pump();

    expect(find.text('اكتب البريد الإلكتروني'), findsOneWidget);
    expect(find.text('اكتب كلمة السر'), findsOneWidget);
  });

  testWidgets('the saved account fills the email field when tapped',
      (WidgetTester tester) async {
    await _pumpLogin(tester, withAccount: true);

    expect(find.text('الحسابات المحفوظة'), findsOneWidget);
    await tester.tap(find.text('محمد'));
    await tester.pump();

    final TextField emailField =
        tester.widget<TextField>(find.byType(TextField).first);
    expect(emailField.controller?.text, 'mohamed@example.com');
  });

  testWidgets('a wrong password shows the error message',
      (WidgetTester tester) async {
    await _pumpLogin(tester, withAccount: true);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'mohamed@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');

    await tester.ensureVisible(find.text('دخول'));
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.text('الإيميل أو كلمة السر غلط'), findsOneWidget);
  });
}
