import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import '../../theme/app_colors.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      body: child,
      bottomNavigationBar: _BottomNav(currentLocation: location),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final String currentLocation;

  const _BottomNav({required this.currentLocation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final items = [
      (RouteNames.home, Icons.auto_awesome_outlined, Icons.auto_awesome, 'Today'),
      (RouteNames.wardrobe, Icons.checkroom_outlined, Icons.checkroom, 'Wardrobe'),
      (RouteNames.favorites, Icons.favorite_outline, Icons.favorite, 'Saved'),
      (RouteNames.history, Icons.history_outlined, Icons.history, 'History'),
      (RouteNames.profile, Icons.person_outline, Icons.person, 'Profile'),
    ];

    final currentIndex = _indexFromPath(currentLocation);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF2A2A3E) : const Color(0xFFF0F0F0),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (i) {
              final (path, outlinedIcon, filledIcon, label) = items[i];
              final isSelected = i == currentIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => context.go(path),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected ? filledIcon : outlinedIcon,
                        size: 24,
                        color: isSelected
                            ? AppColors.accent
                            : (isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? AppColors.accent
                              : (isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  int _indexFromPath(String path) {
    if (path == RouteNames.home) return 0;
    if (path.startsWith(RouteNames.wardrobe)) return 1;
    if (path == RouteNames.favorites) return 2;
    if (path == RouteNames.history) return 3;
    if (path == RouteNames.profile) return 4;
    return 0;
  }
}
