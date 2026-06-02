import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/app_providers.dart';
import '../../presentation/screens/auth/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/activity/add_activity_screen.dart';
import '../../presentation/screens/activity/activity_history_screen.dart';
import '../../presentation/screens/chart/chart_screen.dart';
import '../../presentation/screens/leaderboard/leaderboard_screen.dart';
import '../../presentation/screens/tips/tips_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../theme/app_theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.asData?.value != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register' || loc == '/splash';
      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute && loc != '/splash') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/add-activity', builder: (_, __) => const AddActivityScreen()),
      GoRoute(path: '/history', builder: (_, __) => const ActivityHistoryScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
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
  int _currentIndex = 0;

  final _routes = ['/home', '/chart', '/leaderboard', '/tips', '/profile'];
  final _labels = ['Trang chu', 'Thong ke', '', 'Goi y', 'Ca nhan'];
  final _icons = [
    Icons.home_rounded,
    Icons.bar_chart_rounded,
    Icons.add,
    Icons.eco_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Trang chu',
                  isSelected: _currentIndex == 0, onTap: () => _go(0)),
              _NavItem(icon: Icons.bar_chart_rounded, label: 'Thong ke',
                  isSelected: _currentIndex == 1, onTap: () => _go(1)),
              _AddBtn(onTap: () => context.push('/add-activity')),
              _NavItem(icon: Icons.eco_rounded, label: 'Goi y',
                  isSelected: _currentIndex == 3, onTap: () => _go(3)),
              _NavItem(icon: Icons.person_rounded, label: 'Ca nhan',
                  isSelected: _currentIndex == 4, onTap: () => _go(4)),
            ],
          ),
        ),
      ),
    );
  }

  void _go(int index) {
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: isSelected ? AppTheme.primary : Colors.grey, size: 24),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 10,
                  color: isSelected ? AppTheme.primary : Colors.grey,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400)),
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
        decoration: const BoxDecoration(
          gradient: AppTheme.greenGradient,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x442E7D32), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
