import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

// Saves the accounts on the device, checks the password and remembers who is logged in.
class AuthService {
  AuthService(this._prefs);

  static const String _accountsKey = 'accounts';
  static const String _sessionKey = 'session_email';

  final SharedPreferences _prefs;

  List<Account> loadAccounts() {
    final List<String> raw = _prefs.getStringList(_accountsKey) ?? <String>[];
    final List<Account> accounts = <Account>[];
    for (final String item in raw) {
      try {
        accounts.add(Account.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip any broken entry instead of crashing the app.
      }
    }
    return accounts;
  }

  Future<void> saveAccounts(List<Account> accounts) async {
    final List<String> raw = accounts
        .map((Account account) => jsonEncode(account.toJson()))
        .toList();
    await _prefs.setStringList(_accountsKey, raw);
  }

  // The email of the account that is logged in now, or null.
  String? currentEmail() {
    return _prefs.getString(_sessionKey);
  }

  Future<void> saveSession(String? email) async {
    if (email == null) {
      await _prefs.remove(_sessionKey);
    } else {
      await _prefs.setString(_sessionKey, email);
    }
  }

  // A random salt for every account, so two people with the same password
  // do not end up with the same hash.
  String createSalt() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (int index) {
      return random.nextInt(256);
    });
    return base64Encode(bytes);
  }

  // SHA-256 of salt + password. The password itself is never saved.
  String hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode(salt + password)).toString();
  }

  bool checkPassword(Account account, String password) {
    return hashPassword(password, account.salt) == account.passwordHash;
  }
}
