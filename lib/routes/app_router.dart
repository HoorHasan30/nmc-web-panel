import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:nmc_panel/features/admin/views/admin_home.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/features/authentication/models/app_user.dart';
import 'package:nmc_panel/features/authentication/views/check_email_screen.dart';
import 'package:nmc_panel/features/authentication/views/forgot_password_screen.dart';
import 'package:nmc_panel/features/authentication/views/login_screen.dart';
import 'package:nmc_panel/features/authentication/views/set_password_screen.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/features/bookings/views/booking_details_page.dart';
import 'package:nmc_panel/features/bookings/views/bookings_page.dart';
import 'package:nmc_panel/features/staff/views/account_page.dart';
import 'package:nmc_panel/common/widgets/staff_shell.dart';

const _publicPaths = {'/login', '/forgot-password', '/check-email', '/set-password'};

GoRouter buildRouter(AuthController auth) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublic = _publicPaths.contains(path);
      final user = auth.user;

      if (user == null) return isPublic ? null : '/login';
      if (isPublic || path == '/') return user.role.homePath;

      // UI-only guards: Firestore rules are the real protection.
      if (path.startsWith('/admin') && user.role != PortalRole.admin) {
        return user.role.homePath;
      }
      if (path.startsWith('/staff') && user.role != PortalRole.staff) {
        return user.role.homePath;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/login'),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/check-email',
        builder: (_, state) =>
            CheckEmailScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(
        path: '/set-password',
        builder: (_, state) =>
            SetPasswordScreen(oobCode: state.uri.queryParameters['oobCode']),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            StaffShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/staff/bookings',
            pageBuilder: (_, _) => const NoTransitionPage(child: BookingsPage()),
          ),
          GoRoute(
            path: '/staff/bookings/:type/:id',
            pageBuilder: (_, state) {
              final type = BookingType.fromKey(state.pathParameters['type']);
              final id = state.pathParameters['id'];
              return NoTransitionPage(
                child: (type == null || id == null)
                    ? const BookingsPage()
                    : BookingDetailPage(key: ValueKey('${type.key}/$id'), type: type, id: id),
              );
            },
          ),
          GoRoute(
            path: '/staff/account',
            pageBuilder: (_, _) => const NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminHome()),
    ],
  );
}