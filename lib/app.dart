import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/providers.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_wrapper.dart';
import 'features/habits/edit_habit_screen.dart';
import 'features/stats/stats_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/notification_settings_screen.dart';
import 'features/paywall/paywall_screen.dart';
import 'features/onboarding/onboarding_wrapper.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          final userProfile = ref.watch(userProfileProvider);
          if (userProfile == null || !userProfile.onboardingComplete) {
            return const OnboardingWrapper();
          }
          return const HomeScreen();
        },
      ),
      GoRoute(
        path: '/edit-habit',
        builder: (context, state) => const EditHabitScreen(),
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/notifications-settings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/paywall',
        builder: (context, state) => const PaywallScreen(),
      ),
    ],
  );
});

class DaystackApp extends ConsumerWidget {
  const DaystackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Daystack',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
