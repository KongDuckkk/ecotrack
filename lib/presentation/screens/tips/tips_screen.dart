import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/leaderboard_model.dart';

class TipsScreen extends ConsumerWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiTipsAsync = ref.watch(aiTipsProvider);
    final tips = ref.watch(greenTipsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF00897B),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Goi y hanh dong xanh',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF00897B), Color(0xFF26A69A)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(child: Text('🌿', style: TextStyle(fontSize: 60))),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 20),
              // AI Tips Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.skyGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(children: [
                        Text('🤖', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 4),
                        Text('Goi y tu AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    const Text('Dua tren hoat dong cua ban',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.skyGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(
                          color: const Color(0xFF00BCD4).withOpacity(0.3),
                          blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: aiTipsAsync.when(
                      data: (tips) => Text(tips,
                          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.6)),
                      loading: () => const Column(children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 8),
                        Text('AI dang phan tich hoat dong cua ban...',
                            style: TextStyle(color: Colors.white70)),
                      ]),
                      error: (_, __) => const Text(
                        '🌱 Hay ghi nhat ky hoat dong de nhan goi y ca nhan hoa tu AI!',
                        style: TextStyle(color: Colors.white, height: 1.5),
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 28),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Hanh dong xanh goi y',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ),
              const SizedBox(height: 12),
              ...tips.map((tip) => _TipCard(tip: tip)),
              const SizedBox(height: 28),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Ban co biet? 🧠',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ),
              const SizedBox(height: 12),
              const _FactCarousel(),
              const SizedBox(height: 100),
            ]),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatefulWidget {
  final GreenTip tip;
  const _TipCard({required this.tip});

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _done ? AppTheme.primary.withOpacity(0.06) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _done ? AppTheme.primary.withOpacity(0.25) : Colors.grey.shade100),
        boxShadow: _done ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.tip.icon, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(widget.tip.title, style: TextStyle(
                fontWeight: FontWeight.w700, fontSize: 15,
                color: _done ? AppTheme.primary : AppTheme.textPrimary,
                decoration: _done ? TextDecoration.lineThrough : null))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(widget.tip.category,
                  style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(widget.tip.description,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4)),
          const SizedBox(height: 10),
          Row(children: [
            const Text('💚', style: TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            Text('~${widget.tip.potentialSaving} kg CO2/ngay',
                style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _done = !_done),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _done ? AppTheme.primary : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_done ? '✓ Da lam' : 'Thuc hien',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: _done ? Colors.white : AppTheme.textSecondary)),
              ),
            ),
          ]),
        ])),
      ]),
    );
  }
}

class _FactCarousel extends StatefulWidget {
  const _FactCarousel();
  @override
  State<_FactCarousel> createState() => _FactCarouselState();
}

class _FactCarouselState extends State<_FactCarousel> {
  int _idx = 0;

  final _facts = [
    {'icon': '🛵', 'fact': 'Mot chuyen di xe may 10km thai ra khoang 1.03 kg CO2 — tuong duong trong 1 cay non mat 1 thang de hap thu.'},
    {'icon': '🥩', 'fact': 'San xuat 1kg thit bo can den 15.000 lit nuoc va phat thai 60kg CO2. An chay 1 ngay = khong di xe may 60km.'},
    {'icon': '💡', 'fact': 'Viet Nam co he so phat thai dien la 0.49 kg CO2/kWh. Dung dieu hoa 8 tieng thai khoang 1.2 kg CO2.'},
    {'icon': '🌳', 'fact': 'Mot cay xanh truong thanh hap thu khoang 21 kg CO2 moi nam. Ban can trong 290 cay de bu dap luong carbon 1 nguoi VN.'},
    {'icon': '✈️', 'fact': 'Mot chuyen bay HCM–HN khu hoi thai ra ~254 kg CO2 — bang 247 ngay di xe dap moi ngay.'},
  ];

  @override
  Widget build(BuildContext context) {
    final f = _facts[_idx];
    return Column(children: [
      GestureDetector(
        onTap: () => setState(() => _idx = (_idx + 1) % _facts.length),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Container(
            key: ValueKey(_idx),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f['icon']!, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 12),
              Text(f['fact']!, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.6)),
              const SizedBox(height: 12),
              const Text('Nhan de xem su that tiep theo →',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_facts.length, (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == _idx ? 20 : 6, height: 6,
          decoration: BoxDecoration(
            color: i == _idx ? AppTheme.primary : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(3),
          ),
        )),
      ),
    ]);
  }
}
