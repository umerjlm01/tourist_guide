import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/di/injection_container.dart';
import '../domain/usecases/auth/auth_usecases.dart';
import '../features/auth/bloc/auth_bloc.dart';
import '../features/home/screens/home_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/destination/screens/destination_detail_screen.dart';
import '../features/map/screens/map_screen.dart';
import '../features/favorites/screens/favorites_screen.dart';

/// go_router configuration for the Tourist Guide app.
///
/// Routes:
///   /          → redirects to /home or /login based on auth
///   /login     → LoginScreen
///   /signup    → SignupScreen
///   /home      → main shell with bottom nav
///   /destination/:id    → DestinationDetailScreen
///   /map/:id            → MapScreen
///   /profile            → ProfileScreen (inline)
class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter get router => GoRouter(
        navigatorKey: _rootNavigatorKey,
        initialLocation: '/home',
        redirect: (context, state) async {
          // Check if authenticated using IsAuthenticatedUseCase from DI
          final isAuthUseCase = sl<IsAuthenticatedUseCase>();
          final isAuth = await isAuthUseCase();

          final isAuthRoute =
              state.matchedLocation == '/login' ||
              state.matchedLocation == '/signup';

          if (!isAuth && !isAuthRoute) return '/login';
          if (isAuth && isAuthRoute) return '/home';
          return null;
        },
        routes: [
          GoRoute(
            path: '/login',
            builder: (_, __) => const LoginScreen(),
          ),
          GoRoute(
            path: '/signup',
            builder: (_, __) => const SignupScreen(),
          ),
          // Shell route — wraps home + favorites with BottomNavigationBar
          ShellRoute(
            navigatorKey: _shellNavigatorKey,
            builder: (context, state, child) => _AppShell(child: child),
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const HomeScreen(),
              ),
              GoRoute(
                path: '/favorites',
                builder: (_, __) => const FavoritesScreen(),
              ),
              GoRoute(
                path: '/profile',
                builder: (_, __) => const _ProfileScreen(),
              ),
            ],
          ),
          // Outside shell — full screen routes
          GoRoute(
            path: '/destination/:id',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (_, state) => DestinationDetailScreen(
              destinationId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/map/:id',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) {
              final lat =
                  double.tryParse(state.uri.queryParameters['lat'] ?? '0') ?? 0;
              final lng =
                  double.tryParse(state.uri.queryParameters['lng'] ?? '0') ?? 0;
              final name =
                  Uri.decodeComponent(state.uri.queryParameters['name'] ?? '');
              return MapScreen(
                latitude: lat,
                longitude: lng,
                destinationName: name,
              );
            },
          ),
        ],
        errorBuilder: (_, state) => Scaffold(
          body: Center(child: Text('Page not found: ${state.error}')),
        ),
      );
}

// ── App Shell (Bottom Navigation) ─────────────────────────────────
class _AppShell extends StatelessWidget {
  final Widget child;
  const _AppShell({required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/favorites')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  context.go('/home');
                  break;
                case 1:
                  context.go('/favorites');
                  break;
                case 2:
                  context.go('/profile');
                  break;
              }
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            indicatorColor: AppColors.primary.withValues(alpha: 0.15),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Inline Profile Screen ──────────────────────────────────────────
class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('👤 Profile',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const CircleAvatar(
                        radius: 50,
                        child: Icon(Icons.person_rounded,
                            size: 56, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Demo User', style: theme.textTheme.titleLarge),
                    Text('demo@tourist.app',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.textLight.withValues(alpha: 0.5)
                              : AppColors.textDark.withValues(alpha: 0.5),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Divider(),
              _ProfileTile(
                icon: Icons.favorite_rounded,
                label: 'My Favorites',
                onTap: () => context.go('/favorites'),
              ),
              _ProfileTile(
                icon: Icons.info_outline_rounded,
                label: 'App Version',
                trailing: Text('1.0.0',
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
                onTap: () {},
              ),
              const Divider(),
              _ProfileTile(
                icon: Icons.logout_rounded,
                label: 'Sign Out',
                color: AppColors.error,
                onTap: () async {
                  final authBloc = sl<AuthBloc>();
                  authBloc.logout();
                  await Future.delayed(const Duration(milliseconds: 400));
                  authBloc.dispose();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final Widget? trailing;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
