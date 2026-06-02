import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // kIsWeb uchun

// Demo Wrapper (Web uchun)
import '../widgets/demo_device_wrapper.dart';

// --- ILOVA SAHIFALARI (FEATURES) ---
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/auth/presentation/pages/user_info_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';

// Ota-ona nazorati
import '../../features/parental_control/presentation/pages/child_pairing_screen.dart';
import '../../features/parental_control/presentation/pages/parent_add_child_screen.dart';
import '../../features/parental_control/presentation/pages/parent_dashboard_screen.dart';
import '../../features/parental_control/presentation/pages/child_monitor_screen.dart';

// Sog'lik va Sport
import '../../features/health/presentation/pages/exercises_list_screen.dart';
import '../../features/health/presentation/pages/exercise_timer_screen.dart';
import '../../features/health/presentation/pages/leaderboard_screen.dart';
import '../../features/health/presentation/pages/stress_management_screen.dart';

// Ko'z mashqlari
import '../../features/health/presentation/pages/eye_exercise_menu_screen.dart';
import '../../features/health/presentation/pages/eye_exercises_active_screen.dart';
import '../../features/health/presentation/pages/eye_colors_screen.dart';
import '../../features/health/presentation/pages/eye_nutrition_screen.dart';
import '../../features/health/presentation/pages/eye_tips_screen.dart';

// Boshqa bo'limlar
import '../../features/activity/presentation/pages/evening_walk_screen.dart';
import '../../features/nutrition/presentation/pages/ecofood_screen.dart';
import '../../features/analytics/presentation/pages/analytics_screen.dart';
import '../../features/habits/presentation/pages/habits_screen.dart';
import '../../features/famous_habits/presentation/pages/famous_habits_screen.dart';
import '../../features/modern_leaders/presentation/pages/modern_leaders_screen.dart';
import '../../features/bmi/presentation/pages/bmi_screen.dart';

// --- WEB LANDING & LEGAL SAHIFALAR ---
import '../../landing/landing_screen.dart';
import '../../landing/privacy_screen.dart';
import '../../landing/terms_screen.dart';
import '../../landing/delete_account_screen.dart';
import '../../landing/pairing_info_screen.dart'; // Yangi qo'shilgan

class AppRouter {
  static final router = GoRouter(
    // Boshlang'ich nuqta: Web bo'lsa Landing, Ilova bo'lsa Onboarding
    initialLocation: kIsWeb ? '/landing' : '/onboarding',

    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final bool isLoggedIn = user != null;
      final String location = state.uri.path;

      // 1. HAMMA UCHUN OCHIQ SAHIFALAR (Public Routes)
      // Bu sahifalarga kirganda hech qachon redirect bo'lmasligi va login so'ramasligi kerak
      final bool isPublicRoute =
          location == '/privacy' ||
              location == '/terms' ||
              location == '/delete-account' ||
              location == '/pairing-info'; // Yangi qo'shildi

      if (isPublicRoute) return null; // O'zgarishsiz qoldir (Kiraversin)

      // 2. WEB UCHUN MANTIQ
      if (kIsWeb) {
        if (location == '/') return '/landing';

        // Webda faqat Landing va Login ochiq bo'ladi (Demo uchun)
        final bool isWebAuthRoute = location == '/landing' || location == '/login';

        // Agar user kirmagan bo'lsa va himoyalangan joyga kirmoqchi bo'lsa -> Landing
        if (!isLoggedIn && !isWebAuthRoute) {
          return '/landing';
        }
        return null;
      }

      // 3. MOBIL ILOVA UCHUN MANTIQ
      else {
        // Ilovada Landing page ochilmasligi kerak
        if (location == '/landing') {
          return isLoggedIn ? '/home' : '/onboarding';
        }

        final bool isAppAuthRoute = location == '/onboarding' ||
            location == '/login' ||
            location == '/register';

        // Agar user kirmagan bo'lsa va himoyalangan joyga kirmoqchi bo'lsa -> Onboarding
        if (!isLoggedIn && !isAppAuthRoute) {
          return '/onboarding';
        }

        // Agar user kirgan bo'lsa va Auth sahifalarida yursa -> Home
        if (isLoggedIn && isAppAuthRoute) {
          return '/home';
        }

        return null;
      }
    },

    routes: [
      // SHELL ROUTE (Web Demo uchun wrapper)
      ShellRoute(
        builder: (context, state, child) {
          // Faqat WEB da va LANDING PAGE dan boshqa joyda "Demo Device" ko'rsatamiz
          if (kIsWeb && state.uri.path != '/landing') {
            return DemoDeviceWrapper(child: child);
          }
          return child;
        },
        routes: [
          // --- PUBLIC ROUTES ---
          GoRoute(path: '/landing', builder: (context, state) => const LandingScreen()),
          GoRoute(path: '/privacy', builder: (context, state) => const PrivacyScreen()),
          GoRoute(path: '/terms', builder: (context, state) => const TermsScreen()),
          GoRoute(path: '/delete-account', builder: (context, state) => const DeleteAccountScreen()),
          GoRoute(path: '/pairing-info', builder: (context, state) => const PairingInfoScreen()),

          // --- AUTH ROUTES ---
          GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
          GoRoute(
              path: '/login',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>?;
                final bool isDemo = extra?['isDemo'] ?? false;
                return LoginScreen(isDemo: isDemo);
              }
          ),
          GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
          GoRoute(path: '/user-info', builder: (context, state) => const UserInfoScreen()),

          // --- MAIN APP ROUTES ---
          GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
          GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),

          // --- PARENTAL CONTROL ---
          GoRoute(path: '/child-pairing', builder: (context, state) => const ChildPairingScreen()),
          GoRoute(path: '/add-child', builder: (context, state) => const ParentAddChildScreen()),
          GoRoute(path: '/parent-dashboard', builder: (context, state) => const ParentDashboardScreen()),
          GoRoute(
            path: '/child-monitor',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>;
              return ChildMonitorScreen(childId: extra['id'], childName: extra['name']);
            },
          ),

          // --- HEALTH & EXERCISES ---
          GoRoute(path: '/exercises', builder: (context, state) => const ExercisesListScreen()),
          GoRoute(
            path: '/exercise-timer',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>;
              return ExerciseTimerScreen(exerciseId: extra['id'], title: extra['title']);
            },
          ),
          GoRoute(path: '/leaderboard', builder: (context, state) => const LeaderboardScreen()),
          GoRoute(path: '/stress-management', builder: (context, state) => const StressManagementScreen()),

          // --- EYE CARE ---
          GoRoute(path: '/eye-menu', builder: (context, state) => const EyeExerciseMenuScreen()),
          GoRoute(path: '/eye-exercises-active', builder: (context, state) => const EyeExercisesActiveScreen()),
          GoRoute(path: '/eye-colors', builder: (context, state) => const EyeColorsScreen()),
          GoRoute(path: '/eye-nutrition', builder: (context, state) => const EyeNutritionScreen()),
          GoRoute(path: '/eye-tips', builder: (context, state) => const EyeTipsScreen()),

          // --- OTHER FEATURES ---
          GoRoute(path: '/evening-walk', builder: (context, state) => const EveningWalkScreen()),
          GoRoute(path: '/ecofood', builder: (context, state) => const EcoFoodScreen()),
          GoRoute(path: '/analytics', builder: (context, state) => const AnalyticsScreen()),
          GoRoute(path: '/bmi', builder: (context, state) => const BmiScreen()),
          GoRoute(path: '/habits', builder: (context, state) => const HabitsScreen()),
          GoRoute(path: '/famous-habits', builder: (context, state) => const FamousHabitsScreen()),
          GoRoute(path: '/modern-leaders', builder: (context, state) => const ModernLeadersScreen()),
        ],
      ),
    ],
  );
}