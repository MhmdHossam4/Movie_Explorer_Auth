import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/dio_client.dart';
import '../services/favorites_service.dart';
import '../services/profile_service.dart';
import '../services/tmdb_service.dart';

// We replace this value in main() with the real SharedPreferences instance.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider needs an override in main()');
});

final Provider<Dio> dioProvider = Provider<Dio>((Ref ref) => createDio());

final Provider<TmdbService> tmdbServiceProvider = Provider<TmdbService>(
  (Ref ref) => TmdbService(ref.watch(dioProvider)),
);

final Provider<AuthService> authServiceProvider = Provider<AuthService>(
  (Ref ref) => AuthService(ref.watch(sharedPreferencesProvider)),
);

// Favorites and the profile belong to the logged in account, so the email
// is the key we use to find the right data in shared_preferences.
final favoritesServiceProvider =
    Provider.family<FavoritesService, String>((Ref ref, String email) {
  return FavoritesService(ref.watch(sharedPreferencesProvider), email);
});

final profileServiceProvider =
    Provider.family<ProfileService, String>((Ref ref, String email) {
  return ProfileService(ref.watch(sharedPreferencesProvider), email);
});
