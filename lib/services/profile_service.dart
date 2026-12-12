import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

// Saves the profile form data of one account in shared_preferences.
class ProfileService {
  ProfileService(this._prefs, this._email);

  final SharedPreferences _prefs;
  final String _email;

  // Every account has its own profile, so we put the email inside the key.
  String get _key => 'profile_$_email';

  Profile load() {
    final String? raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return Profile.empty;
    try {
      return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Profile.empty;
    }
  }

  Future<void> save(Profile profile) async {
    await _prefs.setString(_key, jsonEncode(profile.toJson()));
  }
}
