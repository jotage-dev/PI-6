import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/features/admin/screens/main_admin_screen.dart';
import 'package:meu_erp_flutter/features/auth/screens/login_screen.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class AppRouter {
  final AuthProvider authProvider;

  AppRouter({required this.authProvider});

  late final GoRouter router = GoRouter(
    refreshListenable: authProvider,
    initialLocation: '/loading',

    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const MainAdminScreen(),
      ),
    ],

    // Controle de carregamento e autenticação
    redirect: (BuildContext context, GoRouterState state) {
      final bool isAuthenticated = authProvider.isAuthenticated;
      final bool isLoading = authProvider.isLoading;
      final String location = state.matchedLocation;

      if (isLoading && location != '/loading') return '/loading';
      if (!isLoading && location == '/loading') {
        return isAuthenticated ? '/dashboard' : '/login';
      }
      if (!isAuthenticated && location != '/login') return '/login';
      if (isAuthenticated && location == '/login') return '/dashboard';

      return null;
    },
  );
}
