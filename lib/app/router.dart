import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rango_app/app/app_shell.dart';
import 'package:rango_app/data/onboarding_repository.dart';
import 'package:rango_app/models/restaurant_contact_args.dart';
import 'package:rango_app/screens/accept_terms/accept_terms_screen.dart';
import 'package:rango_app/screens/history/history_screen.dart';
import 'package:rango_app/screens/history_detail/history_detail_screen.dart';
import 'package:rango_app/screens/login/login_screen.dart';
import 'package:rango_app/screens/onboarding/onboarding_screen.dart';
import 'package:rango_app/screens/password_reset/password_reset_screen.dart';
import 'package:rango_app/screens/restaurant_contact/restaurant_contact_screen.dart';
import 'package:rango_app/screens/restaurants/restaurants_screen.dart';
import 'package:rango_app/screens/result/result_screen.dart';
import 'package:rango_app/screens/sign_up/sign_up_screen.dart';
import 'package:rango_app/screens/swipe/swipe_screen.dart';

/// Provider (not a global) so the auth story can add a `redirect`
/// that watches the auth state later.
///
/// Home and Histórico are the two tab branches (with the Tab Bar). Everything
/// else is pushed on the root navigator, above the shell, so it is full screen.
final routerProvider = Provider<GoRouter>((ref) {
  // One key per router: a key shared at file level would clash if the
  // provider is rebuilt (another ProviderScope, hot restart).
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    // First open: the onboarding comes before anything else. `read`, not
    // `watch`: the answer is only needed when navigating, and `markSeen` must
    // not rebuild the router.
    redirect: (context, state) =>
        !ref.read(onboardingRepositoryProvider).hasSeen &&
            state.matchedLocation != '/onboarding'
        ? '/onboarding'
        : null,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const SwipeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/accept-terms',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AcceptTermsScreen(),
      ),
      GoRoute(
        path: '/signup',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/password-reset',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final email = state.extra;
          return PasswordResetScreen(
            initialEmail: email is String ? email : null,
          );
        },
      ),
      GoRoute(
        path: '/choose',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SwipeScreen(mode: SwipeMode.flow),
      ),
      GoRoute(
        path: '/result',
        parentNavigatorKey: rootKey,
        builder: (context, state) => ResultScreen(
          decisionId: state.uri.queryParameters['decision'],
          pathIds: (state.uri.queryParameters['path'] ?? '')
              .split(',')
              .where((id) => id.isNotEmpty)
              .toList(),
        ),
      ),
      GoRoute(
        path: '/history/:id',
        parentNavigatorKey: rootKey,
        // Only the cream background fades in, quickly: the motion is the card
        // pulled out of the pile (a Hero), and the rest of the detail fades in
        // after it lands (`LateFade` in the screen).
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 650),
          reverseTransitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0, 0.3),
            ),
            child: child,
          ),
          child: HistoryDetailScreen(
            entryId: state.pathParameters['id'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/restaurants',
        parentNavigatorKey: rootKey,
        builder: (context, state) => RestaurantsScreen(
          categoryId: state.uri.queryParameters['category'],
          decisionId: state.uri.queryParameters['decision'],
        ),
      ),
      // Pushed from the map with the chosen restaurant in `extra`, so popping
      // returns to the same map. `extra` does not survive a cold deep link:
      // without it there is nothing to show, so go home.
      GoRoute(
        path: '/restaurants/contact',
        parentNavigatorKey: rootKey,
        redirect: (context, state) =>
            state.extra is RestaurantContactArgs ? null : '/home',
        builder: (context, state) => switch (state.extra) {
          final RestaurantContactArgs args => RestaurantContactScreen(
            args: args,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    ],
  );
});
