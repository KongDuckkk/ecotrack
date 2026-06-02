import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/activity_model.dart';
import '../../widgets/carbon_gauge.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final todayCarbonAsync = ref.watch(todayCarbonProvider);
    final activitiesAsync = ref.watch(activitiesProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          ref.invalidate(todayCarbonProvider);
          ref.invalidate(activitiesProvider);
          ref.invalidate(weatherProvider);
          ref.invalidate(currentUserProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context, ref, userAsync, weatherAsync)),
            SliverToBoxAdapter(child: _buildCarbonGaugeSection(todayCarbonAsync)),
            SliverToBoxAdapter(child: _buildQuickStats(ref)),
            SliverToBoxAdapter(child: _buildWeatherBanner(weatherAsync)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Hoạt động hôm nay',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    TextButton(
                      onPressed: () => context.push('/history'),
                      child: const Text('Xem tất cả', style: TextStyle(color: AppTheme.primary)),
                    ),
                  ],
                ),
              ),
            ),
            activitiesAsync.when(
              data: (activities) {
                final now = DateTime.now();
                final today = activities.where((a) =>
                    a.date.year == now.year && a.date.month == now.month && a.date.day == now.day).toList();
                if (today.isEmpty) return SliverToBoxAdapter(child: _buildEmptyState(context));
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _ActivityTile(activity: today[i]),
                    childCount: today.length > 5 ? 5 : today.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                  child: Center(child: Padding(padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppTheme.primary)))),
              error: (e, _) => SliverToBoxAdapter(child: Center(child: Text('Loi: $e'))),
            ),
            SliverToBoxAdapter(child: _buildAiTipsTeaser(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, userAsync, weatherAsync) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              userAsync.when(
                data: (user) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Xin chao, ${user?.displayName?.split(' ').last ?? 'ban'} \u{1F44B}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const Text('EcoTrack \u{1F30D}',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                ]),
                loading: () => const Text('EcoTrack',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                error: (_, __) => const SizedBox(),
              ),
              Row(children: [
                weatherAsync.when(
                  data: (weather) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('${weather.temperature.toInt()}\u00B0C',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => context.push('/history'),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.history, color: Colors.white, size: 20),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarbonGaugeSection(todayCarbonAsync) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        const Text('Carbon hom nay', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
        const SizedBox(height: 16),
        todayCarbonAsync.when(
          data: (carbon) => CarbonGauge(currentCarbon: carbon),
          loading: () => const SizedBox(height: 180,
              child: Center(child: CircularProgressIndicator(color: AppTheme.primary))),
          error: (_, __) => const CarbonGauge(currentCarbon: 0),
        ),
        const SizedBox(height: 8),
        Text('Trung binh nguoi Viet: ${AppConstants.averageDailyCarbon} kg/ngay',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ]),
    );
  }

  Widget _buildQuickStats(WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: ref.watch(currentUserProvider).when(
        data: (user) => Row(children: [
          Expanded(child: _StatCard(icon: '\u{1F525}', label: 'Streak',
              value: '${user?.streakDays ?? 0} ngay', color: AppTheme.accent)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(icon: '\u{1F3C6}', label: 'Diem xanh',
              value: '${user?.greenPoints ?? 0}', color: AppTheme.secondary)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(icon: '\u{1F4C5}', label: 'Thang nay',
              value: '${user?.monthlyCarbon.toStringAsFixed(1) ?? 0}kg', color: AppTheme.primaryLight)),
        ]),
        loading: () => const SizedBox(),
        error: (_, __) => const SizedBox(),
      ),
    );
  }

  Widget _buildWeatherBanner(weatherAsync) {
    return weatherAsync.when(
      data: (weather) {
        if (weather.carbonImpact == 0) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: weather.carbonImpact > 0
                ? AppTheme.warning.withOpacity(0.1) : AppTheme.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: weather.carbonImpact > 0
                    ? AppTheme.warning.withOpacity(0.3) : AppTheme.success.withOpacity(0.3)),
          ),
          child: Row(children: [
            Text(weather.carbonImpact > 0 ? '\u{1F321}\uFE0F' : '\u{1F324}\uFE0F',
                style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(child: Text(weather.carbonImpactText,
                style: TextStyle(fontSize: 12,
                    color: weather.carbonImpact > 0 ? AppTheme.warning : AppTheme.success,
                    fontWeight: FontWeight.w500))),
          ]),
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Column(children: [
        Text('\u{1F331}', style: TextStyle(fontSize: 48)),
        SizedBox(height: 12),
        Text('Chua co hoat dong hom nay',
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary, fontSize: 16)),
        SizedBox(height: 4),
        Text('Nhan + de ghi nhat ky hoat dong dau tien!',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildAiTipsTeaser(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/tips'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.skyGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withOpacity(0.3),
              blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: const Row(children: [
          CircleAvatar(
            backgroundColor: Colors.white24,
            radius: 28,
            child: Text('\u{1F916}', style: TextStyle(fontSize: 28)),
          ),
          SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Goi y AI cho ban', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            SizedBox(height: 4),
            Text('Gemini AI phan tich va de xuat hanh dong xanh ca nhan hoa',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon; final String label; final String value; final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ]),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final ActivityModel activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(activity.type.icon, style: const TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(activity.type.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary, fontSize: 14)),
          Text('${activity.quantity} ${activity.type.unit}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${activity.carbonKg.toStringAsFixed(3)} kg',
              style: TextStyle(fontWeight: FontWeight.w700,
                  color: AppTheme.getCarbonColor(activity.carbonKg, 5), fontSize: 14)),
          Text('CO\u2082', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
        ]),
      ]),
    );
  }
}
