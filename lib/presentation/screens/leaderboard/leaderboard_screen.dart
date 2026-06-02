import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/leaderboard_model.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF1565C0),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Bang xep hang',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF1976D2)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 60),
                    child: Row(children: [
                      const Text('🏆', style: TextStyle(fontSize: 32)),
                      const SizedBox(width: 12),
                      const Text('Top Carbon thap nhat\ntuan nay',
                          style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: leaderboardAsync.when(
              data: (entries) => Column(children: [
                if (entries.length >= 3) _buildPodium(entries.take(3).toList()),
                const SizedBox(height: 8),
                userAsync.when(
                  data: (user) => _buildMyRankCard(
                    user?.displayName ?? 'Ban',
                    user?.weeklyCarbon ?? 0.0,
                    user?.greenPoints ?? 0,
                  ),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(children: [
                    Text('Xep hang', style: TextStyle(fontWeight: FontWeight.w700,
                        fontSize: 16, color: AppTheme.textPrimary)),
                    SizedBox(width: 8),
                    Text('(theo CO2 thap nhat tuan nay)',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ]),
                ),
                ...List.generate(entries.length, (i) => _buildTile(entries[i], i + 1)),
                const SizedBox(height: 100),
              ]),
              loading: () => const Padding(
                padding: EdgeInsets.all(60),
                child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              ),
              error: (e, _) => Center(child: Text('Loi: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(List<LeaderboardEntry> top3) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _PodiumItem(entry: top3[1], rank: 2, height: 90),
          _PodiumItem(entry: top3[0], rank: 1, height: 120),
          _PodiumItem(entry: top3[2], rank: 3, height: 70),
        ],
      ),
    );
  }

  Widget _buildMyRankCard(String name, double carbon, int points) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Text('👤', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Ban · $name',
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primary)),
          Text('${carbon.toStringAsFixed(1)} kg CO2 tuan nay',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(20)),
          child: Text('$points pts',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _buildTile(LeaderboardEntry entry, int rank) {
    final medals = ['🥇', '🥈', '🥉'];
    final isTop3 = rank <= 3;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        SizedBox(width: 36, child: Text(
          isTop3 ? medals[rank - 1] : '$rank',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800,
              color: isTop3 ? Colors.amber : AppTheme.textSecondary,
              fontSize: isTop3 ? 22 : 14),
        )),
        const SizedBox(width: 12),
        CircleAvatar(
          backgroundColor: AppTheme.primary.withOpacity(0.1),
          child: Text(
            entry.displayName.isNotEmpty ? entry.displayName[0].toUpperCase() : '?',
            style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Row(children: [
            const Text('🔥', style: TextStyle(fontSize: 12)),
            Text(' ${entry.streakDays} ngay streak',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${entry.weeklyCarbon.toStringAsFixed(1)} kg',
              style: TextStyle(fontWeight: FontWeight.w700,
                  color: AppTheme.getCarbonColor(entry.weeklyCarbon, 80), fontSize: 13)),
          Text('${entry.greenPoints} pts',
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ]),
      ]),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final double height;
  const _PodiumItem({required this.entry, required this.rank, required this.height});

  @override
  Widget build(BuildContext context) {
    final medals = ['🥇', '🥈', '🥉'];
    return Column(mainAxisSize: MainAxisSize.min, children: [
      CircleAvatar(
        radius: rank == 1 ? 30 : 24,
        backgroundColor: Colors.white.withOpacity(0.2),
        child: Text(
          entry.displayName.isNotEmpty ? entry.displayName[0].toUpperCase() : '?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: rank == 1 ? 22 : 18),
        ),
      ),
      const SizedBox(height: 6),
      Text(entry.displayName.split(' ').last,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      Text('${entry.weeklyCarbon.toStringAsFixed(1)}kg',
          style: const TextStyle(color: Colors.white70, fontSize: 11)),
      const SizedBox(height: 8),
      Text(medals[rank - 1], style: const TextStyle(fontSize: 24)),
      const SizedBox(height: 4),
      Container(
        width: 70, height: height,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        ),
        child: Center(child: Text('#$rank',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20))),
      ),
    ]);
  }
}
