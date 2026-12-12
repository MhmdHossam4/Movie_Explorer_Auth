import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/media_item.dart';

// Saves the favorites of one account on the device.
class FavoritesService {
  FavoritesService(this._prefs, this._email);

  final SharedPreferences _prefs;
  final String _email;

  // Every account has its own list, so we put the email inside the key.
  String get _key => 'favorites_$_email';

  List<MediaItem> load() {
    final List<String> raw = _prefs.getStringList(_key) ?? <String>[];
    final List<MediaItem> items = <MediaItem>[];
    for (final String item in raw) {
      try {
        items.add(MediaItem.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip any broken entry instead of crashing the app.
      }
    }
    return items;
  }

  Future<void> save(List<MediaItem> items) async {
    final List<String> raw = items
        .map((MediaItem item) => jsonEncode(item.toJson()))
        .toList();
    await _prefs.setStringList(_key, raw);
  }
}
