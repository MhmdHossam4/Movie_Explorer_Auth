import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final NotifierProvider<ProfileNotifier, Profile> profileProvider =
    NotifierProvider<ProfileNotifier, Profile>(ProfileNotifier.new);

// The profile form data of the logged in account, kept in shared_preferences.
class ProfileNotifier extends Notifier<Profile> {
  @override
  Profile build() {
    // When another account logs in, this runs again and loads its own profile.
    final String? email = ref.watch(
      authProvider.select((AuthState state) => state.currentEmail),
    );
    if (email == null) return Profile.empty;
    return ref.watch(profileServiceProvider(email)).load();
  }

  Future<void> save(Profile profile) async {
    final String? email = ref.read(authProvider).currentEmail;
    if (email == null) return;

    state = profile;
    await ref.read(profileServiceProvider(email)).save(profile);
  }
}
