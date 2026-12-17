import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/commuters/commuters_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/disputes/disputed_bookings_screen.dart';
import '../../features/disputes/review_reports_screen.dart';
import '../../features/drivers/driver_detail_screen.dart';
import '../../features/drivers/drivers_screen.dart';
import '../../features/reviews/reviews_screen.dart';
import '../../features/settings/booking_settings_screen.dart';
import '../../features/shell/admin_shell.dart';
import '../../features/shifts/shifts_screen.dart';
import '../../features/terminals/terminals_screen.dart';
import '../providers/session_provider.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/overview',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final location = state.matchedLocation;
      final onLogin = location == '/login';
      final onSplash = location == '/splash';
      final isVerifiedAdmin = session.asData?.value != null;

      if (session.isLoading && !isVerifiedAdmin) {
        if (onLogin || onSplash) return null;
        return Uri(
          path: '/splash',
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }

      if (!isVerifiedAdmin) return onLogin ? null : '/login';

      if (onSplash) {
        final from = state.uri.queryParameters['from'];
        return from != null && from.startsWith('/') ? from : '/overview';
      }
      if (onLogin) return '/overview';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: '/overview', builder: (_, _) => const DashboardScreen()),
          GoRoute(path: '/drivers', builder: (_, _) => const DriversScreen()),
          GoRoute(
            path: '/drivers/:id',
            builder: (_, state) => DriverDetailScreen(
              driverId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(path: '/terminals', builder: (_, _) => const TerminalsScreen()),
          GoRoute(path: '/shifts', builder: (_, _) => const ShiftsScreen()),
          GoRoute(
            path: '/booking-settings',
            builder: (_, _) => const BookingSettingsScreen(),
          ),
          GoRoute(path: '/commuters', builder: (_, _) => const CommutersScreen()),
          GoRoute(path: '/reviews', builder: (_, _) => const ReviewsScreen()),
          GoRoute(
            path: '/disputed-bookings',
            builder: (_, _) => const DisputedBookingsScreen(),
          ),
          GoRoute(
            path: '/review-reports',
            builder: (_, _) => const ReviewReportsScreen(),
          ),
        ],
      ),
    ],
  );
});
