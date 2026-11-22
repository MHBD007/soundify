import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/otp_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/reset_password_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/library/presentation/playlist_detail_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/player/presentation/player_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/shell/presentation/shell_page.dart';
import '../../features/splash/presentation/splash_page.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Screens a logged-out user may see.
const _publicRoutes = {'/onboarding', '/login', '/register', '/otp', '/reset'};

/// One GoRouter for the app. The login guard (redirect) listens to
/// [authControllerProvider]; the splash page decides where to go first.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      if (loc == '/splash') return null; // splash drives its own navigation
      if (status == AuthStatus.unknown) return '/splash';
      final isPublic = _publicRoutes.contains(loc);
      if (status == AuthStatus.unauthenticated) return isPublic ? null : '/login';
      return isPublic ? '/home' : null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: '/otp',
        builder: (_, state) => OtpPage(args: state.extra as OtpArgs?),
      ),
      GoRoute(path: '/reset', builder: (_, _) => const ResetPasswordPage()),
      GoRoute(
        path: '/player',
        parentNavigatorKey: _rootKey,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const PlayerPage(),
          transitionsBuilder: (_, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))
                .animate(animation),
            child: child,
          ),
        ),
      ),
      // Tabs. The mini player lives in ShellPage, so it shows on every tab
      // (and on the playlist detail page, which is a child of the library tab).
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ShellPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/search', builder: (_, _) => const SearchPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/library',
              builder: (_, _) => const LibraryPage(),
              routes: [
                GoRoute(
                  path: 'playlist/:id',
                  builder: (_, state) =>
                      PlaylistDetailPage(id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
