import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/auth/screens/phone_input_screen.dart';
import '../features/auth/screens/otp_verify_screen.dart';
import '../features/auth/screens/profile_setup_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/health/screens/add_metric_screen.dart';
import '../features/family/screens/family_list_screen.dart';
import '../features/booking/screens/package_list_screen.dart';
import '../features/booking/screens/booking_list_screen.dart';
import '../features/payment/screens/payment_screen.dart';
import '../features/notifications/screens/notification_list_screen.dart';
import '../features/lab-results/screens/lab_results_screen.dart';
import '../features/rating/screens/rating_screen.dart';
import '../features/settings/screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Use listenable to trigger redirects without rebuilding the entire router
  final authNotifier = ValueNotifier<AuthState>(ref.read(authStateProvider));
  ref.listen(authStateProvider, (_, next) => authNotifier.value = next);

  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final auth = authNotifier.value;
      final isOnAuthPage = state.matchedLocation == '/onboarding' ||
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/otp';

      if (auth.status == AuthStatus.authenticated && isOnAuthPage) {
        return '/dashboard';
      }
      if (auth.status == AuthStatus.needsProfile &&
          state.matchedLocation != '/profile-setup') {
        return '/profile-setup';
      }
      if (auth.status == AuthStatus.unauthenticated &&
          !isOnAuthPage &&
          state.matchedLocation != '/profile-setup') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const PhoneInputScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (_, state) => OtpVerifyScreen(
          verificationId: state.extra as String,
        ),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (_, __) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/add-metric',
        builder: (_, __) => const AddMetricScreen(),
      ),
      GoRoute(
        path: '/family',
        builder: (_, __) => const FamilyListScreen(),
      ),
      GoRoute(
        path: '/packages',
        builder: (_, __) => const PackageListScreen(),
      ),
      GoRoute(
        path: '/bookings',
        builder: (_, __) => const BookingListScreen(),
      ),
      GoRoute(
        path: '/payment',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return PaymentScreen(
            bookingId: extra['bookingId'] as String,
            amount: extra['amount'] as double,
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationListScreen(),
      ),
      GoRoute(
        path: '/lab-results',
        builder: (_, __) => const LabResultsScreen(),
      ),
      GoRoute(
        path: '/rating',
        builder: (_, state) => RatingScreen(bookingId: state.extra as String),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
});
