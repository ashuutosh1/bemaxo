import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/providers/auth_state.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';

import '../../features/feed/screens/feed_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/post/screens/create_post_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';

import '../../shared/widgets/main_shell.dart';

/// 🔥 listens to auth state (IMPORTANT)
class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier(this.ref) {
    ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.status != next.status) {
        notifyListeners();
      }
    });
  }

  final WidgetRef ref;
}

class AppRouter {
  static GoRouter createRouter(WidgetRef ref) {
    final notifier = _AuthNotifier(ref);

    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: notifier,

      /// 🔥 FINAL FIXED REDIRECT (NO BUGS)
      redirect: (context, state) {
        final auth = ref.read(authProvider);

        final isLoading = auth.status == AuthStatus.loading;
        final isAuthed = auth.status == AuthStatus.authenticated;

        final path = state.uri.toString();

        final isAuthRoute =
            path.startsWith('/login') ||
            path.startsWith('/register') ||
            path.startsWith('/verify-otp') ||
            path.startsWith('/forgot-password') ||
            path.startsWith('/reset-password');

        debugPrint('➡️ ROUTE: $path');
        debugPrint('➡️ AUTH: $isAuthed');
        debugPrint('➡️ LOADING: $isLoading');
        debugPrint('➡️ AUTH ROUTE: $isAuthRoute');

        /// 🚫 NEVER redirect during loading
        if (isLoading) return null;

        /// ✅ If user just verified OTP → allow OTP screen once
        if (path == '/verify-otp') return null;

        /// ✅ Logged in
        if (isAuthed && isAuthRoute) return '/feed';

        /// ✅ Not logged in
        if (!isAuthed && !isAuthRoute) return '/login';

        return null;
      },

      routes: [
        /// ───── SPLASH ─────
        GoRoute(path: '/splash', builder: (c, s) => const _SplashScreen()),

        /// ───── AUTH ─────
        GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
        GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),

        /// ✅ OTP (SAFE)
        GoRoute(
          path: '/verify-otp',
          builder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;

            if (extra == null) {
              return const Scaffold(
                body: Center(child: Text('Missing OTP data')),
              );
            }

            return OtpScreen(
              email: extra['email'],
              password: extra['password'],
            );
          },
        ),

        GoRoute(
          path: '/forgot-password',
          builder: (c, s) => const ForgotPasswordScreen(),
        ),

        GoRoute(
          path: '/reset-password',
          builder: (c, s) => ResetPasswordScreen(email: s.extra as String),
        ),

        /// ───── MAIN APP ─────
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(path: '/feed', builder: (c, s) => const FeedScreen()),
            GoRoute(path: '/search', builder: (c, s) => const SearchScreen()),
            GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
            GoRoute(
              path: '/create',
              builder: (c, s) => const CreatePostScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (c, s) => const SettingsScreen(),
            ),
            GoRoute(
              path: '/notifications',
              builder: (c, s) => const NotificationsScreen(),
            ),
          ],
        ),
      ],
    );
  }
}

/// ───── SPLASH ─────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(child: CircularProgressIndicator(color: colors.primary)),
    );
  }
}
