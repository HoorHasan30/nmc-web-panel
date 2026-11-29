import 'package:go_router/go_router.dart';
import 'package:nmc_panel/features/admin/screens/admin_home.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/features/authentication/models/app_user.dart';
import 'package:nmc_panel/features/authentication/screens/check_email_screen.dart';
import 'package:nmc_panel/features/authentication/screens/forgot_password_screen.dart';
import 'package:nmc_panel/features/authentication/screens/login_screen.dart';
import 'package:nmc_panel/features/authentication/screens/set_password_screen.dart';
import 'package:nmc_panel/features/staff/screens/account_page.dart';
import 'package:nmc_panel/features/staff/screens/bookings_page.dart';
import 'package:nmc_panel/features/staff/screens/staff_shell.dart';

const _publicPaths = {'/login', '/forgot-password', '/check-email', '/set-password'};

GoRouter buildRouter(AuthController auth) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      final isPublic = _publicPaths.contains(path);
      final user = auth.user;

      // Not signed in: only the public pages are reachable.
      if (user == null) return isPublic ? null : '/login';

      // Signed in: skip the public pages and land on the role's home.
      if (isPublic || path == '/') return user.role.homePath;

      // Role guards (UI only: Firestore rules are the real protection).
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
            path: '/staff/account',
            pageBuilder: (_, _) => const NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminHome()),
    ],
  );
}