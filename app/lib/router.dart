import 'package:go_router/go_router.dart';

import 'screens/filter_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/map_screen.dart';
import 'screens/route_screen.dart';
import 'viewmodels/auth_viewmodel.dart';

GoRouter createRouter(AuthViewModel authViewModel) {
  return GoRouter(
    initialLocation: authViewModel.isLoggedIn ? '/home' : '/login',
    refreshListenable: authViewModel,
    redirect: (context, state) {
      final loggedIn = authViewModel.isLoggedIn;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!loggedIn && !isLoginRoute) {
        return '/login';
      }
      if (loggedIn && isLoginRoute) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/filter',
        builder: (context, state) => const FilterScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => MapScreen(
          initialVenueId: state.uri.queryParameters['venueId'],
        ),
      ),
      GoRoute(
        path: '/route',
        builder: (context, state) => RouteScreen(
          venueId: state.uri.queryParameters['venueId'],
        ),
      ),
    ],
  );
}
