import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_providers.dart';

const String onboardingKey = 'onboarding_done';

// true = the user already passed the welcome screen.
final NotifierProvider<OnboardingDoneNotifier, bool> onboardingDoneProvider =
    NotifierProvider<OnboardingDoneNotifier, bool>(
  OnboardingDoneNotifier.new,
);

class OnboardingDoneNotifier extends Notifier<bool> {
  @override
  bool build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(onboardingKey) ?? false;
  }

  Future<void> complete() async {
    await ref.read(sharedPreferencesProvider).setBool(onboardingKey, true);
    state = true;
  }
}
