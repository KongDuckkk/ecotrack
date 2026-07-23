import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/core/theme/app_theme.dart';
import 'package:ecotrack/data/models/activity_model.dart';

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activitiesProvider);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, title: const Text('Lich su hoat dong')),
      body: activitiesAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('📭', style: TextStyle(fontSize: 64)),
              SizedBox(height: 16),
              Text('Chua co hoat dong nao', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text('Bam + de ghi nhat ky hoat dong!', style: TextStyle(color: AppTheme.textSecondary)),
            ]));
          }
          final grouped = <String, List<ActivityModel>>{};
          for (final a in list) {
            final key = DateFormat('dd/MM/yyyy').format(a.date);
            grouped.putIfAbsent(key, () => []).add(a);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: grouped.length,
            itemBuilder: (ctx, i) {
              final date = grouped.keys.elementAt(i);
              final items = grouped[date]!;
              final total = items.fold(0.0, (s, a) => s + a.carbonKg);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text(date, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primary, fontSize: 13))),
                    const SizedBox(width: 8),
                    Text('${total.toStringAsFixed(2)} kg CO2',
                        style: TextStyle(color: AppTheme.getCarbonColor(total, 20), fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
                ...items.map((a) => _HistoryTile(activity: a, onDelete: () => _delete(context, ref, a))),
                const SizedBox(height: 8),
              ]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(child: Text('Loi: $e')),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, ActivityModel a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xoa hoat dong'),
        content: Text('Xoa "${a.type.displayName}" (${a.carbonKg.toStringAsFixed(3)} kg CO2)?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huy')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error), child: const Text('Xoa')),
        ],
      ),
    );
    if (ok == true) {
      final uid = ref.read(authStateProvider).asData?.value?.uid ?? '';
      await ref.read(activityRepositoryProvider).deleteActivity(a.id, uid, a.carbonKg);
      ref.invalidate(activitiesProvider); ref.invalidate(todayCarbonProvider);
      ref.invalidate(weeklyDataProvider); ref.invalidate(monthlyDataProvider); ref.invalidate(categoryBreakdownProvider);
    }
  }
}

class _HistoryTile extends StatelessWidget {
  final ActivityModel activity; final VoidCallback onDelete;
  const _HistoryTile({required this.activity, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(activity.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline, color: Colors.white)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))]),
        child: Row(children: [
          Container(width: 44, height: 44,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(activity.type.icon, style: const TextStyle(fontSize: 22)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(activity.type.displayName, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary, fontSize: 14)),
            Row(children: [
              Text('${activity.quantity} ${activity.type.unit}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              if (activity.note != null) ...[
                const Text(' . ', style: TextStyle(color: AppTheme.textHint)),
                Flexible(child: Text(activity.note!, style: const TextStyle(color: AppTheme.textHint, fontSize: 12, fontStyle: FontStyle.italic), overflow: TextOverflow.ellipsis)),
              ],
            ]),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${activity.carbonKg.toStringAsFixed(3)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.getCarbonColor(activity.carbonKg, 5), fontSize: 14)),
            Text('kg CO2', style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
          ]),
        ]),
      ),
    );
  }
}
