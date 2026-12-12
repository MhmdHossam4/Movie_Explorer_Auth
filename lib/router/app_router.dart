import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/api_config.dart';
import '../models/media_item.dart';
import '../providers/auth_provider.dart';
import '../providers/onboarding_provider.dart';
import '../screens/details_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/setup_screen.dart';
import '../screens/signup_screen.dart';
import '../widgets/app_shell.dart';
import 'app_routes.dart';

// Tells go_router to re-run redirect when the onboarding flag or the
// logged in account changes.
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(onboardingDoneProvider, (bool? previous, bool next) {
      if (previous != next) notifyListeners();
    });
    ref.listen<String?>(
      authProvider.select((AuthState state) => state.currentEmail),
      (String? previous, String? next) {
        if (previous != next) notifyListeners();
      },
    );
  }
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final RouterRefreshNotifier refresh = RouterRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    // The route guard, in order: API key, welcome screen, login.
    redirect: (BuildContext context, GoRouterState state) {
      final String location = state.matchedLocation;

      // Guard 1: without a TMDB key the app can only show the setup screen.
      if (!hasApiKey) {
        return location == AppRoutes.setup ? null : AppRoutes.setup;
      }
      if (location == AppRoutes.setup) {
        return AppRoutes.home;
      }

      // Guard 2: no home screen before the welcome screen is finished.
      final bool onboardingDone = ref.read(onboardingDoneProvider);
      final bool goingToOnboarding = location == AppRoutes.onboarding;
      if (!onboardingDone) {
        return goingToOnboarding ? null : AppRoutes.onboarding;
      }
      if (goingToOnboarding) {
        return AppRoutes.home;
      }

      // Guard 3: no home screen before someone logs in.
      final bool loggedIn = ref.read(authProvider).isLoggedIn;
      final bool goingToAuth =
          location == AppRoutes.login || location == AppRoutes.signup;
      if (!loggedIn) {
        return goingToAuth ? null : AppRoutes.login;
      }
      if (goingToAuth) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.setup,
        builder: (BuildContext context, GoRouterState state) =>
            const SetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (BuildContext context, GoRouterState state) =>
            const SignUpScreen(),
      ),
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return AppShell(location: state.matchedLocation, child: child);
        },
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home,
            builder: (BuildContext context, GoRouterState state) =>
                const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.favorites,
            builder: (BuildContext context, GoRouterState state) =>
                const FavoritesScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (BuildContext context, GoRouterState state) =>
                const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.detailsPath,
        name: AppRoutes.detailsName,
        builder: (BuildContext context, GoRouterState state) {
          final String typeParam = state.pathParameters['type'] ?? 'movie';
          final int id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final Object? extra = state.extra;

          return DetailsScreen(
            type: typeParam == 'tv' ? MediaType.tv : MediaType.movie,
            id: id,
            preview: extra is MediaItem ? extra : null,
          );
        },
      ),
    ],
  );
});
