import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/media_item.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final NotifierProvider<FavoritesNotifier, List<MediaItem>> favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<MediaItem>>(
  FavoritesNotifier.new,
);

// The favorites list of the logged in account, kept in shared_preferences.
class FavoritesNotifier extends Notifier<List<MediaItem>> {
  @override
  List<MediaItem> build() {
    // When another account logs in, this runs again and loads its own list.
    final String? email = ref.watch(
      authProvider.select((AuthState state) => state.currentEmail),
    );
    if (email == null) return <MediaItem>[];
    return ref.watch(favoritesServiceProvider(email)).load();
  }

  bool isFavorite(MediaItem item) {
    return state.any(
      (MediaItem saved) => saved.id == item.id && saved.type == item.type,
    );
  }

  Future<void> toggle(MediaItem item) async {
    final String? email = ref.read(authProvider).currentEmail;
    if (email == null) return;

    final List<MediaItem> items = <MediaItem>[...state];
    final int index = items.indexWhere(
      (MediaItem saved) => saved.id == item.id && saved.type == item.type,
    );

    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.insert(0, item);
    }

    state = items;
    await ref.read(favoritesServiceProvider(email)).save(items);
  }
}
