import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/models/account.dart';
import 'package:movie_explorer/providers/app_providers.dart';
import 'package:movie_explorer/screens/profile_screen.dart';
import 'package:movie_explorer/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The profile belongs to an account now, so the test logs one in first.
Future<void> _pumpProfile(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  final AuthService service = AuthService(prefs);
  final String salt = service.createSalt();
  await service.saveAccounts(<Account>[
    Account(
      name: 'Mohamed',
      email: 'mohamed@example.com',
      salt: salt,
      passwordHash: service.hashPassword('secret123', salt),
    ),
  ]);
  await service.saveSession('mohamed@example.com');

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: ProfileScreen()),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('empty form shows the Arabic validation messages',
      (WidgetTester tester) async {
    await _pumpProfile(tester);

    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pump();

    // The name and the email come from the account, so only the age is empty.
    expect(find.text('اكتب سنك'), findsOneWidget);
  });

  testWidgets('valid data is saved for the logged in account',
      (WidgetTester tester) async {
    await _pumpProfile(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Mohamed');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'mohamed@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '20');

    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('profile_mohamed@example.com'), contains('Mohamed'));
    expect(find.text('تم حفظ بياناتك على الجهاز'), findsOneWidget);
  });

  testWidgets('the account name and the logout button are on the screen',
      (WidgetTester tester) async {
    await _pumpProfile(tester);

    expect(find.text('mohamed@example.com'), findsWidgets);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });
}
