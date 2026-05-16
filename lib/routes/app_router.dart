import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/profile_setup_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/wardrobe/presentation/screens/clothing_detail_screen.dart';
import '../features/wardrobe/presentation/screens/upload_clothing_screen.dart';
import '../features/wardrobe/presentation/screens/wardrobe_screen.dart';
import '../features/outfit/presentation/screens/outfit_recommendation_screen.dart';
import '../features/outfit/presentation/screens/favorites_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../providers/user_provider.dart';
import '../shared/widgets/main_shell.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final setupAsync = ref.watch(hasCompletedSetupProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    redirect: (context, state) {
      // Wait until we know setup status
      if (setupAsync.isLoading) return null;

      final setupDone = setupAsync.valueOrNull ?? false;
      final path = state.matchedLocation;

      final setupPaths = [RouteNames.splash, RouteNames.onboarding, RouteNames.profileSetup];

      if (setupPaths.contains(path)) return null;
      if (!setupDone) return RouteNames.onboarding;
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            builder: (context, state) => const OutfitRecommendationScreen(),
          ),
          GoRoute(
            path: RouteNames.wardrobe,
            builder: (context, state) => const WardrobeScreen(),
            routes: [
              GoRoute(
                path: 'upload',
                builder: (context, state) => const UploadClothingScreen(),
              ),
              GoRoute(
                path: 'detail/:id',
                builder: (context, state) => ClothingDetailScreen(
                  itemId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: RouteNames.favorites,
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: RouteNames.history,
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: RouteNames.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
