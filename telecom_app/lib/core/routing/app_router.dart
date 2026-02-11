import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:telecom_app/features/auth/presentation/screens/login_screen.dart';
import 'package:telecom_app/features/auth/presentation/screens/register_screen.dart';
import 'package:telecom_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:telecom_app/core/routing/route_names.dart';
import 'package:telecom_app/features/auth/domain/auth_state.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isOnSplash = state.matchedLocation == RouteNames.splash;
      final isOnAuth = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register;

      // Still loading, stay on splash
      if (authState.isLoading && isOnSplash) return null;

      // Not authenticated, redirect to login
      if (!authState.isAuthenticated && !isOnAuth && !isOnSplash) {
        return RouteNames.login;
      }

      // Authenticated, redirect away from auth screens
      if (authState.isAuthenticated && (isOnAuth || isOnSplash)) {
        return RouteNames.feed;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: RouteNames.feed,
            name: 'feed',
            builder: (context, state) => const Placeholder(child: Text('Feed')),
          ),
          GoRoute(
            path: RouteNames.ranking,
            name: 'ranking',
            builder: (context, state) =>
                const Placeholder(child: Text('Ranking')),
          ),
          GoRoute(
            path: RouteNames.chat,
            name: 'chat',
            builder: (context, state) => const Placeholder(child: Text('Chat')),
          ),
          GoRoute(
            path: RouteNames.help,
            name: 'help',
            builder: (context, state) =>
                const Placeholder(child: Text('Ajuda')),
          ),
          GoRoute(
            path: RouteNames.profile,
            name: 'profile',
            builder: (context, state) =>
                const Placeholder(child: Text('Perfil')),
          ),
        ],
      ),
    ],
  );
});

class Placeholder extends StatelessWidget {
  final Widget child;
  const Placeholder({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: child));
  }
}

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.feed)) return 0;
    if (location.startsWith(RouteNames.ranking)) return 1;
    if (location.startsWith(RouteNames.chat)) return 2;
    if (location.startsWith(RouteNames.help)) return 3;
    if (location.startsWith(RouteNames.profile)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(RouteNames.feed);
            case 1:
              context.go(RouteNames.ranking);
            case 2:
              context.go(RouteNames.chat);
            case 3:
              context.go(RouteNames.help);
            case 4:
              context.go(RouteNames.profile);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.help_outline),
            selectedIcon: Icon(Icons.help),
            label: 'Ajuda',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
