import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/activity_model.dart';

class ChartScreen extends ConsumerStatefulWidget {
  const ChartScreen({super.key});

  @override
  ConsumerState<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends ConsumerState<ChartScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weeklyAsync = ref.watch(weeklyDataProvider);
    final monthlyAsync = ref.watch(monthlyDataProvider);
    final categoryAsync = ref.watch(categoryBreakdownProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Thong ke Carbon',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.greenGradient),
                child: const Center(child: Text('📊', style: TextStyle(fontSize: 48))),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(children: [
              const SizedBox(height: 20),
              // Summary cards
              userAsync.when(
                data: (user) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    _SummaryCard(label: 'Tuan nay', value: (user?.weeklyCarbon ?? 0.0).toStringAsFixed(1),
                        unit: 'kg CO2', color: AppTheme.primary, icon: '📅'),
                    const SizedBox(width: 12),
                    _SummaryCard(label: 'Thang nay', value: (user?.monthlyCarbon ?? 0.0).toStringAsFixed(1),
                        unit: 'kg CO2', color: AppTheme.secondary, icon: '📆'),
                    const SizedBox(width: 12),
                    _SummaryCard(label: 'Tong cong', value: (user?.totalCarbon ?? 0.0).toStringAsFixed(0),
                        unit: 'kg CO2', color: AppTheme.accent, icon: '📊'),
                  ]),
                ),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 20),
              // Tab bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: TabBar(
                  controller: _tabCtrl,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.textSecondary,
                  indicator: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.all(4),
                  tabs: const [Tab(text: 'Tuan nay'), Tab(text: 'Thang nay')],
                ),
              ),
              const SizedBox(height: 16),
              // Bar Chart
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: _tabCtrl.index == 0
                    ? weeklyAsync.when(
                        data: (data) => _buildBarChart(data, 'Carbon 7 ngay qua (kg)'),
                        loading: () => const _ChartLoading(),
                        error: (e, _) => Text('Loi: $e'))
                    : monthlyAsync.when(
                        data: (data) => _buildBarChart(data, 'Carbon theo tuan trong thang (kg)'),
                        loading: () => const _ChartLoading(),
                        error: (e, _) => Text('Loi: $e')),
              ),
              const SizedBox(height: 16),
              // Pie Chart
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Phan tich theo danh muc',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 16),
                  categoryAsync.when(
                    data: (data) {
                      final total = data.values.fold(0.0, (s, v) => s + v);
                      if (total == 0) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: Text('Chua co du lieu thang nay',
                              style: TextStyle(color: AppTheme.textSecondary))),
                        );
                      }
                      return Column(children: [
                        SizedBox(height: 200, child: PieChart(PieChartData(
                          sections: _buildPieSections(data, total),
                          centerSpaceRadius: 50,
                          sectionsSpace: 3,
                        ))),
                        const SizedBox(height: 16),
                        _buildLegend(data, total),
                      ]);
                    },
                    loading: () => const _ChartLoading(),
                    error: (e, _) => Text('Loi: $e'),
                  ),
                ]),
              ),
              const SizedBox(height: 100),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(Map<String, double> data, String title) {
    if (data.isEmpty || data.values.every((v) => v == 0)) {
      return const SizedBox(height: 200, child: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('📭', style: TextStyle(fontSize: 40)),
          SizedBox(height: 8),
          Text('Chua co du lieu', style: TextStyle(color: AppTheme.textSecondary)),
        ]),
      ));
    }
    final maxY = data.values.reduce((a, b) => a > b ? a : b);
    final keys = data.keys.toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      const SizedBox(height: 16),
      SizedBox(
        height: 220,
        child: BarChart(BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (maxY * 1.3).clamp(1.0, double.infinity),
          barGroups: List.generate(keys.length, (i) {
            final val = data[keys[i]] ?? 0.0;
            return BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: val,
                gradient: LinearGradient(
                  colors: val == 0
                      ? [Colors.grey.shade200, Colors.grey.shade300]
                      : [AppTheme.primaryLight, AppTheme.primary],
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                ),
                width: 22,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ]);
          }),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= keys.length) return const SizedBox();
                return Padding(padding: const EdgeInsets.only(top: 6),
                    child: Text(keys[i], style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)));
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 36,
              getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            )),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade100, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
        )),
      ),
    ]);
  }

  final _pieColors = [AppTheme.primary, AppTheme.secondary, AppTheme.accent,
    const Color(0xFF9C27B0), const Color(0xFFE53935)];

  List<PieChartSectionData> _buildPieSections(Map<ActivityCategory, double> data, double total) {
    final entries = data.entries.where((e) => e.value > 0).toList();
    return List.generate(entries.length, (i) {
      final pct = entries[i].value / total * 100;
      return PieChartSectionData(
        color: _pieColors[i % _pieColors.length],
        value: entries[i].value,
        title: '${pct.toStringAsFixed(0)}%',
        radius: 70,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
      );
    });
  }

  Widget _buildLegend(Map<ActivityCategory, double> data, double total) {
    final entries = data.entries.where((e) => e.value > 0).toList();
    return Wrap(spacing: 12, runSpacing: 8, children: List.generate(entries.length, (i) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12,
            decoration: BoxDecoration(color: _pieColors[i % _pieColors.length], shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text('${entries[i].key.icon} ${entries[i].key.displayName}: ${entries[i].value.toStringAsFixed(1)}kg',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ]);
    }));
  }
}

class _ChartLoading extends StatelessWidget {
  const _ChartLoading();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 200,
      child: Center(child: CircularProgressIndicator(color: AppTheme.primary)));
}

class _SummaryCard extends StatelessWidget {
  final String label, value, unit, icon;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.unit,
      required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        Text(unit, style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ]),
    ));
  }
}
