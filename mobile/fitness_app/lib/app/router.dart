import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/dashboard/presentation/progress_screen.dart';
import '../features/food/domain/manual_food_entry.dart';
import '../features/food/presentation/food_gallery_screen.dart';
import '../features/food/presentation/manual_food_entry_screen.dart';
import '../features/food/presentation/nutrition_screen.dart';
import '../features/food/presentation/shared_food_catalog_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/workout/domain/manual_workout_session.dart';
import '../features/workout/domain/weekly_workout_routine.dart';
import '../features/workout/presentation/manual_workout_screen.dart';
import '../features/workout/presentation/weekly_workout_routine_screen.dart';
import '../shared/app_state.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
          path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => LoginScreen(
          linkGuest: state.uri.queryParameters['link'] == '1',
        ),
      ),
      GoRoute(
        path: '/auth/verify',
        builder: (context, state) => LoginScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
          startInCodeMode: true,
          linkGuest: state.uri.queryParameters['link'] == '1',
        ),
      ),
      GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen()),
      GoRoute(
          path: '/dashboard/progress',
          builder: (context, state) => const ProgressScreen()),
      GoRoute(path: '/nutrition', builder: (_, __) => const NutritionScreen()),
      GoRoute(
        path: '/food/manual',
        builder: (context, state) => ManualFoodEntryScreen(
          initialMealType: state.uri.queryParameters['meal'],
          initialAction: state.uri.queryParameters['action'],
          entry: state.extra is ManualFoodEntry
              ? state.extra as ManualFoodEntry
              : null,
        ),
      ),
      GoRoute(
          path: '/food/shared-catalog',
          builder: (context, state) => const SharedFoodCatalogScreen()),
      GoRoute(
          path: '/food/gallery',
          builder: (context, state) => const FoodGalleryScreen()),
      GoRoute(
        path: '/workout/manual',
        builder: (context, state) => ManualWorkoutScreen(
          session: state.extra is ManualWorkoutSession
              ? state.extra as ManualWorkoutSession
              : null,
        ),
      ),
      GoRoute(
        path: '/workout/routine',
        builder: (context, state) => WeeklyWorkoutRoutineScreen(
            request: state.extra is WeeklyRoutineRequest
                ? state.extra as WeeklyRoutineRequest
                : null),
      ),
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    ],
    redirect: (_, state) {
      final appState = ref.read(appStateProvider);

      if (state.matchedLocation == '/') {
        return '/splash';
      }

      if (state.matchedLocation == '/onboarding' &&
          appState.isOnboardingComplete) {
        return '/dashboard';
      }

      return null;
    },
  );

  ref.listen<AppState>(appStateProvider, (_, __) {
    router.refresh();
  });

  ref.onDispose(router.dispose);

  return router;
});
