import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/models/account.dart';
import 'package:movie_explorer/models/media_item.dart';
import 'package:movie_explorer/providers/app_providers.dart';
import 'package:movie_explorer/providers/auth_provider.dart';
import 'package:movie_explorer/providers/favorites_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

const MediaItem _inception = MediaItem(
  id: 27205,
  type: MediaType.movie,
  title: 'Inception',
  overview: 'Dreams',
  posterPath: null,
  voteAverage: 8.4,
  releaseYear: '2010',
);

void main() {
  test('sign up saves the account, hashes the password and logs in', () async {
    final ProviderContainer container = await _container();

    final String? error = await container.read(authProvider.notifier).signUp(
          name: 'محمد',
          email: 'Mohamed@Example.com',
          password: 'secret123',
        );

    expect(error, isNull);

    final AuthState state = container.read(authProvider);
    expect(state.isLoggedIn, isTrue);
    expect(state.currentEmail, 'mohamed@example.com');

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getStringList('accounts')!.first;
    // The password itself must never reach shared_preferences.
    expect(raw.contains('secret123'), isFalse);

    final Account account = Account.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(account.name, 'محمد');
    expect(account.salt, isNotEmpty);
    expect(account.passwordHash, hasLength(64));
    expect(prefs.getString('session_email'), 'mohamed@example.com');
  });

  test('the same password gets a different hash on every account', () async {
    final ProviderContainer container = await _container();
    final AuthNotifier auth = container.read(authProvider.notifier);

    await auth.signUp(
      name: 'محمد',
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    await auth.signUp(
      name: 'سارة',
      email: 'sara@example.com',
      password: 'secret123',
    );

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList('accounts')!;
    final Account first =
        Account.fromJson(jsonDecode(raw[0]) as Map<String, dynamic>);
    final Account second =
        Account.fromJson(jsonDecode(raw[1]) as Map<String, dynamic>);

    expect(first.salt, isNot(second.salt));
    expect(first.passwordHash, isNot(second.passwordHash));
  });

  test('the same email cannot be registered twice', () async {
    final ProviderContainer container = await _container();
    final AuthNotifier auth = container.read(authProvider.notifier);

    await auth.signUp(
      name: 'محمد',
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    final String? message = await auth.signUp(
      name: 'محمد تاني',
      email: 'mohamed@example.com',
      password: 'another1',
    );

    expect(message, contains('متسجل قبل كده'));
    expect(container.read(authProvider).accounts, hasLength(1));
  });

  test('a wrong password does not log in', () async {
    final ProviderContainer container = await _container();
    final AuthNotifier auth = container.read(authProvider.notifier);

    await auth.signUp(
      name: 'محمد',
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    await auth.signOut();

    final bool ok = await auth.signIn(
      email: 'mohamed@example.com',
      password: 'wrongpass',
    );

    expect(ok, isFalse);
    expect(container.read(authProvider).isLoggedIn, isFalse);
  });

  test('the right password logs in, sign out keeps the account', () async {
    final ProviderContainer container = await _container();
    final AuthNotifier auth = container.read(authProvider.notifier);

    await auth.signUp(
      name: 'محمد',
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    await auth.signOut();
    expect(container.read(authProvider).isLoggedIn, isFalse);

    final bool ok = await auth.signIn(
      email: 'mohamed@example.com',
      password: 'secret123',
    );

    expect(ok, isTrue);
    expect(container.read(authProvider).currentEmail, 'mohamed@example.com');

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('accounts'), hasLength(1));
  });

  test('favorites belong to the account that is logged in', () async {
    final ProviderContainer container = await _container();
    final AuthNotifier auth = container.read(authProvider.notifier);

    await auth.signUp(
      name: 'محمد',
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    await container.read(favoritesProvider.notifier).toggle(_inception);
    expect(container.read(favoritesProvider), hasLength(1));

    // A second account must not see the first one's favorites.
    await auth.signUp(
      name: 'سارة',
      email: 'sara@example.com',
      password: 'secret123',
    );
    expect(container.read(favoritesProvider), isEmpty);

    // And the first account still has its favorite after logging in again.
    await auth.signOut();
    await auth.signIn(
      email: 'mohamed@example.com',
      password: 'secret123',
    );
    expect(container.read(favoritesProvider), hasLength(1));
    expect(container.read(favoritesProvider).first.title, 'Inception');
  });
}
