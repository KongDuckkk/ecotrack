import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/repositories/activity_repository.dart';

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activitiesProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Lịch sử hoạt động'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: activitiesAsync.when(
        data: (activities) {
          if (activities.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('📭', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text('Chưa có hoạt động nào',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('Bấm + để ghi nhật ký hoạt động đầu tiên!',
                      style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            );
          }

          // Group activities by date
          final grouped = <String, List<ActivityModel>>{};
          for (final a in activities) {
            final key = DateFormat('dd/MM/yyyy').format(a.date);
            grouped.putIfAbsent(key, () => []).add(a);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: grouped.length,
            itemBuilder: (ctx, i) {
              final date = grouped.keys.elementAt(i);
              final dayActivities = grouped[date]!;
              final dayTotal =
                  dayActivities.fold(0.0, (sum, a) => sum + a.carbonKg);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            date,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${dayTotal.toStringAsFixed(2)} kg CO₂',
                          style: TextStyle(
                            color: AppTheme.getCarbonColor(dayTotal, 20),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Activities of that day
                  ...dayActivities.map((activity) =>
                      _ActivityHistoryTile(
                        activity: activity,
                        onDelete: () =>
                            _confirmDelete(context, ref, activity),
                      )),

                  const SizedBox(height: 8),
                ],
              );
            },
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, ActivityModel activity) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xóa hoạt động'),
        content: Text(
            'Xóa "${activity.type.displayName}" (${activity.carbonKg.toStringAsFixed(3)} kg CO₂)?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final authState = ref.read(authStateProvider);
      final userId = authState.asData?.value?.uid ?? '';
      await ref.read(activityRepositoryProvider).deleteActivity(
            activity.id,
            userId,
            activity.carbonKg,
          );
      ref.invalidate(activitiesProvider);
      ref.invalidate(todayCarbonProvider);
      ref.invalidate(weeklyDataProvider);
      ref.invalidate(monthlyDataProvider);
    }
  }
}

class _ActivityHistoryTile extends StatelessWidget {
  final ActivityModel activity;
  final VoidCallback onDelete;

  const _ActivityHistoryTile({
    required this.activity,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(activity.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(activity.type.icon,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.type.displayName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        fontSize: 14),
                  ),
                  Row(children: [
                    Text(
                      '${activity.quantity} ${activity.type.unit}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    if (activity.note != null) ...[
                      const Text(' · ',
                          style: TextStyle(color: AppTheme.textHint)),
                      Flexible(
                        child: Text(
                          activity.note!,
                          style: const TextStyle(
                              color: AppTheme.textHint,
                              fontSize: 12,
                              fontStyle: FontStyle.italic),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ]),
                ],
              ),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                '${activity.carbonKg.toStringAsFixed(3)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.getCarbonColor(activity.carbonKg, 5),
                  fontSize: 14,
                ),
              ),
              Text('kg CO₂',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
            ]),
          ],
        ),
      ),
    );
  }
}
