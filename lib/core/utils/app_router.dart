import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/presentation/screens/auth/splash_screen.dart';
import 'package:ecotrack/presentation/screens/auth/login_screen.dart';
import 'package:ecotrack/presentation/screens/auth/register_screen.dart';
import 'package:ecotrack/presentation/screens/home/home_screen.dart';
import 'package:ecotrack/presentation/screens/activity/add_activity_screen.dart';
import 'package:ecotrack/presentation/screens/activity/activity_history_screen.dart';
import 'package:ecotrack/presentation/screens/chart/chart_screen.dart';
import 'package:ecotrack/presentation/screens/leaderboard/leaderboard_screen.dart';
import 'package:ecotrack/presentation/screens/tips/tips_screen.dart';
import 'package:ecotrack/presentation/screens/profile/profile_screen.dart';
import 'package:ecotrack/core/theme/app_theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/splash',
    redirect: (ctx, state) {
      final loggedIn = auth.asData?.value != null;
      final loc = state.matchedLocation;
      final isAuth = loc == '/login' || loc == '/register' || loc == '/splash';
      if (!loggedIn && !isAuth) return '/login';
      if (loggedIn && isAuth && loc != '/splash') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/add-activity', builder: (_, __) => const AddActivityScreen()),
      GoRoute(path: '/history', builder: (_, __) => const ActivityHistoryScreen()),
      ShellRoute(
        builder: (ctx, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/chart', builder: (_, __) => const ChartScreen()),
          GoRoute(path: '/leaderboard', builder: (_, __) => const LeaderboardScreen()),
          GoRoute(path: '/tips', builder: (_, __) => const TipsScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
});

class MainShell extends ConsumerStatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _idx = 0;
  final _routes = ['/home', '/chart', '/leaderboard', '/tips', '/profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: widget.child, bottomNavigationBar: _buildNav());
  }

  Widget _buildNav() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))
      ]),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _NavItem(icon: Icons.home_rounded, label: 'Trang chu', selected: _idx == 0, onTap: () => _go(0)),
            _NavItem(icon: Icons.bar_chart_rounded, label: 'Thong ke', selected: _idx == 1, onTap: () => _go(1)),
            _AddBtn(onTap: () => context.push('/add-activity')),
            _NavItem(icon: Icons.leaderboard_rounded, label: 'Xep hang', selected: _idx == 2, onTap: () => _go(2)),
            _NavItem(icon: Icons.person_rounded, label: 'Ca nhan', selected: _idx == 4, onTap: () => _go(4)),
          ]),
        ),
      ),
    );
  }

  void _go(int i) { setState(() => _idx = i); context.go(_routes[i]); }
}

class _NavItem extends StatelessWidget {
  final IconData icon; final String label; final bool selected; final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: selected ? AppTheme.primary : Colors.grey, size: 24),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: selected ? AppTheme.primary : Colors.grey,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }
}

class _AddBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _AddBtn({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56, height: 56,
        decoration: const BoxDecoration(gradient: AppTheme.greenGradient, shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x442E7D32), blurRadius: 12, offset: Offset(0, 4))]),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
