import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/core/theme/app_theme.dart';
import 'package:ecotrack/core/constants/app_constants.dart';
import 'package:ecotrack/data/models/user_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final todayAsync = ref.watch(todayCarbonProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: userAsync.when(
        data: (UserModel? user) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 240, pinned: true, automaticallyImplyLeading: false,
              backgroundColor: AppTheme.primaryDark,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(gradient: AppTheme.greenGradient),
                  child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const SizedBox(height: 20),
                    Stack(children: [
                      CircleAvatar(
                        radius: 46, backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                        child: user?.photoUrl == null
                            ? Text(user != null && user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800))
                            : null,
                      ),
                      Positioned(bottom: 0, right: 0, child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.edit, size: 14, color: AppTheme.primary))),
                    ]),
                    const SizedBox(height: 10),
                    Text(user?.displayName ?? 'Nguoi dung',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                    Text(user?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                      child: const Text('🌱 Thanh vien EcoTrack', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ])),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    _StatBox(label: 'Streak', value: '${user?.streakDays ?? 0}', unit: 'ngay 🔥', color: AppTheme.accent),
                    const SizedBox(width: 12),
                    _StatBox(label: 'Diem xanh', value: '${user?.greenPoints ?? 0}', unit: 'pts 🏆', color: AppTheme.secondary),
                    const SizedBox(width: 12),
                    _StatBox(label: 'Xep hang', value: (user?.rank ?? 0) == 0 ? '--' : '#${user?.rank}', unit: 'tuan nay', color: AppTheme.primary),
                  ]),
                ),
                const SizedBox(height: 16),
                todayAsync.when(
                  data: (double c) => _todayCard(c),
                  loading: () => const SizedBox(), error: (_, __) => const SizedBox(),
                ),
                const SizedBox(height: 16),
                _monthlyCard(user?.monthlyCarbon ?? 0.0, user?.totalCarbon ?? 0.0),
                const SizedBox(height: 16),
                _achievements(user?.totalCarbon ?? 0.0, user?.streakDays ?? 0),
                const SizedBox(height: 16),
                _menu(context, ref),
                const SizedBox(height: 100),
              ]),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(child: Text('Loi: $e')),
      ),
    );
  }

  Widget _todayCard(double carbon) {
    final avg = AppConstants.averageDailyCarbon;
    final diff = avg - carbon;
    final better = diff > 0;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Hom nay cua ban', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Column(children: [
            Text(carbon.toStringAsFixed(2), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.getCarbonColor(carbon, avg))),
            const Text('kg CO2 hom nay', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ])),
          Container(width: 1, height: 50, color: Colors.grey.shade200),
          Expanded(child: Column(children: [
            Text(better ? '-${diff.toStringAsFixed(2)}' : '+${(-diff).toStringAsFixed(2)}',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: better ? AppTheme.success : AppTheme.error)),
            Text(better ? 'kg it hon TB' : 'kg nhieu hon TB',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12), textAlign: TextAlign.center),
          ])),
        ]),
      ]),
    );
  }

  Widget _monthlyCard(double monthly, double total) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.06), borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primary.withOpacity(0.15))),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Thang nay', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text('${monthly.toStringAsFixed(2)} kg CO2', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primary)),
        ])),
        Container(width: 1, height: 40, color: AppTheme.primary.withOpacity(0.2)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tong cong', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text('${total.toStringAsFixed(0)} kg CO2', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primaryDark)),
        ])),
      ]),
    );
  }

  Widget _achievements(double total, int streak) {
    final items = <Map<String, Object>>[
      {'icon': '🌱', 'title': 'Mam xanh', 'desc': 'Ghi nhat ky lan dau', 'ok': total > 0},
      {'icon': '🌿', 'title': 'Nguoi quan tam', 'desc': 'Streak 3 ngay', 'ok': streak >= 3},
      {'icon': '🌳', 'title': 'Chien binh xanh', 'desc': 'Streak 7 ngay', 'ok': streak >= 7},
      {'icon': '🌍', 'title': 'Anh hung hanh tinh', 'desc': 'Streak 30 ngay', 'ok': streak >= 30},
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Thanh tuu 🏅', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.6, crossAxisSpacing: 10, mainAxisSpacing: 10),
          itemCount: items.length,
          itemBuilder: (ctx, i) {
            final a = items[i];
            final ok = a['ok'] as bool;
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ok ? AppTheme.primary.withOpacity(0.08) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ok ? AppTheme.primary.withOpacity(0.2) : Colors.grey.shade200),
              ),
              child: Row(children: [
                Text(a['icon'] as String, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(a['title'] as String, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ok ? AppTheme.primary : Colors.grey)),
                  Text(a['desc'] as String, style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary), overflow: TextOverflow.ellipsis),
                ])),
                Icon(ok ? Icons.check_circle : Icons.lock_outline, color: ok ? AppTheme.primary : Colors.grey.shade300, size: 16),
              ]),
            );
          },
        ),
      ]),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(children: [
        _Item(icon: Icons.history_rounded, label: 'Lich su hoat dong', color: AppTheme.primary, onTap: () => context.push('/history')),
        const Divider(height: 1, indent: 56, endIndent: 16, color: Color(0xFFF0F0F0)),
        _Item(icon: Icons.bar_chart_rounded, label: 'Thong ke chi tiet', color: AppTheme.secondary, onTap: () => context.go('/chart')),
        const Divider(height: 1, indent: 56, endIndent: 16, color: Color(0xFFF0F0F0)),
        _Item(icon: Icons.info_outline, label: 'Ve EcoTrack', color: AppTheme.primary, onTap: () => _about(context)),
        const Divider(height: 1, indent: 56, endIndent: 16, color: Color(0xFFF0F0F0)),
        _Item(icon: Icons.logout_rounded, label: 'Dang xuat', color: AppTheme.error, onTap: () => _logout(context, ref)),
      ]),
    );
  }

  void _about(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [Text('🌍', style: TextStyle(fontSize: 28)), SizedBox(width: 8), Text('EcoTrack')]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EcoTrack - Ung dung theo doi carbon footprint ca nhan.\n\n'
              'Phien ban: 1.0.0\nCong nghe: Flutter + Firebase + Gemini AI\n\n'
              '© 2024 EcoTrack. Vi mot tuong lai xanh hon',
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text('Trang thai API Key:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            _apiKeyRow('Gemini AI', AppConstants.hasGeminiKey),
            _apiKeyRow('Google Maps', AppConstants.hasGoogleMapsKey),
            _apiKeyRow('OpenWeather', AppConstants.hasOpenWeatherKey),
            const SizedBox(height: 4),
            const Text('Key chua dien van chay duoc nho mock data.',
                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Dong'))],
      ),
    );
  }

  Widget _apiKeyRow(String label, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(active ? Icons.check_circle : Icons.radio_button_unchecked, size: 16, color: active ? AppTheme.success : Colors.grey.shade400),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
        const Spacer(),
        Text(active ? 'Da ket noi' : 'Dang dung mock',
            style: TextStyle(fontSize: 11, color: active ? AppTheme.success : Colors.grey, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Dang xuat'),
        content: const Text('Ban co chac muon dang xuat?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huy')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error), child: const Text('Dang xuat')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authRepositoryProvider).signOut();
      if (context.mounted) context.go('/login');
    }
  }
}

class _StatBox extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.unit, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(unit, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary), textAlign: TextAlign.center),
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ]),
    ));
  }
}

class _Item extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _Item({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(width: 36, height: 36,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20)),
      title: Text(label, style: TextStyle(fontWeight: FontWeight.w600,
          color: label == 'Dang xuat' ? AppTheme.error : AppTheme.textPrimary, fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
