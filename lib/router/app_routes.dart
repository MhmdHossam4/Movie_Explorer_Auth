// All route names and paths in one place.
class AppRoutes {
  const AppRoutes._();

  static const String setup = '/setup';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String favorites = '/favorites';
  static const String profile = '/profile';

  static const String detailsName = 'details';
  static const String detailsPath = '/details/:type/:id';

  static String detailsLocation(String type, int id) => '/details/$type/$id';
}
