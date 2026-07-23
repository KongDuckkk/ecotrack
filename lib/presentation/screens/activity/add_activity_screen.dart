import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/core/theme/app_theme.dart';
import 'package:ecotrack/core/constants/app_constants.dart';
import 'package:ecotrack/data/models/activity_model.dart';
import 'package:ecotrack/data/datasources/location_service.dart';

class AddActivityScreen extends ConsumerStatefulWidget {
  const AddActivityScreen({super.key});
  @override
  ConsumerState<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends ConsumerState<AddActivityScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  ActivityType? _selected;
  double _qty = 1.0;
  final _qtyCtrl = TextEditingController(text: '1');
  final _noteCtrl = TextEditingController();
  final _originCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  bool _loading = false, _calcLoading = false, _showDist = false;

  @override
  void initState() { super.initState(); _tab = TabController(length: ActivityCategory.values.length, vsync: this); }

  @override
  void dispose() {
    _tab.dispose(); _qtyCtrl.dispose(); _noteCtrl.dispose(); _originCtrl.dispose(); _destCtrl.dispose();
    super.dispose();
  }

  bool get _isTransport => _selected?.category == ActivityCategory.transportation;

  double get _carbon {
    if (_selected == null) return 0;
    return (AppConstants.emissionFactors[_selected!.factorKey] ?? 0) * _qty;
  }

  Future<void> _calcDistance() async {
    if (_originCtrl.text.isEmpty || _destCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nhap diem di va diem den')));
      return;
    }
    setState(() => _calcLoading = true);
    final d = await LocationService.getDistanceFromGoogle(origin: _originCtrl.text, destination: _destCtrl.text);
    if (mounted) {
      setState(() {
        _calcLoading = false;
        if (d != null) { _qty = d; _qtyCtrl.text = d.toStringAsFixed(1); }
      });
      if (d != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Khoang cach: ${d.toStringAsFixed(1)} km'),
          backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
      }
    }
  }

  Future<void> _submit() async {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui long chon loai hoat dong')));
      return;
    }
    setState(() => _loading = true);
    await ref.read(addActivityProvider.notifier).addActivity(
        type: _selected!, quantity: _qty, note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text);
    if (mounted) {
      ref.invalidate(todayCarbonProvider); ref.invalidate(activitiesProvider);
      ref.invalidate(categoryBreakdownProvider); ref.invalidate(weeklyDataProvider); ref.invalidate(monthlyDataProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Da ghi nhan ${_carbon.toStringAsFixed(3)} kg CO2'),
        backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: const Text('Ghi nhat ky hoat dong'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        actions: [if (_selected != null) TextButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary))
              : const Text('Luu', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
        )],
      ),
      body: Column(children: [
        if (_selected != null) _carbonPreview(),
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tab, isScrollable: true,
            labelColor: AppTheme.primary, unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primary, indicatorWeight: 3,
            tabs: ActivityCategory.values.map((c) => Tab(
              child: Row(mainAxisSize: MainAxisSize.min, children: [Text(c.icon), const SizedBox(width: 6), Text(c.displayName)]),
            )).toList(),
          ),
        ),
        Expanded(child: TabBarView(controller: _tab, children: ActivityCategory.values.map(_categoryGrid).toList())),
        if (_selected != null) _bottomPanel(),
      ]),
    );
  }

  Widget _carbonPreview() {
    final color = AppTheme.getCarbonColor(_carbon, 5);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25))),
      child: Row(children: [
        Text(_selected!.icon, style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_selected!.displayName, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          Text('${_qty.toStringAsFixed(1)} ${_selected!.unit}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${_carbon.toStringAsFixed(3)} kg', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          const Text('CO2', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ]),
      ]),
    );
  }

  Widget _categoryGrid(ActivityCategory cat) {
    final types = ActivityType.values.where((t) => t.category == cat).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: types.length,
        itemBuilder: (ctx, i) {
          final t = types[i]; final sel = _selected == t;
          final factor = AppConstants.emissionFactors[t.factorKey] ?? 0;
          return GestureDetector(
            onTap: () => setState(() { _selected = t; _showDist = t.category == ActivityCategory.transportation; }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: sel ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: sel ? AppTheme.primary : Colors.grey.shade200),
                boxShadow: sel ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]
                    : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))]),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(t.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Text(t.displayName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppTheme.textPrimary), textAlign: TextAlign.center, maxLines: 2),
                if (factor > 0) ...[const SizedBox(height: 2),
                  Text('${factor}kg/${t.unit}', style: TextStyle(fontSize: 9, color: sel ? Colors.white60 : Colors.grey))],
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _bottomPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_isTransport) ...[
          GestureDetector(
            onTap: () => setState(() => _showDist = !_showDist),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppTheme.secondary.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.secondary.withOpacity(0.3))),
              child: Row(children: [
                const Text('📍', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                const Expanded(child: Text('Tinh khoang cach (Google Maps)',
                    style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.w600, fontSize: 13))),
                Icon(_showDist ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppTheme.secondary, size: 18),
              ]),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _showDist ? Column(children: [
              _inputField(_originCtrl, 'Diem xuat phat (VD: Quan 1, HCM)', const Icon(Icons.my_location, size: 18, color: AppTheme.primary)),
              const SizedBox(height: 8),
              _inputField(_destCtrl, 'Diem den (VD: Quan 7, HCM)', const Icon(Icons.location_on, size: 18, color: AppTheme.error)),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _calcLoading ? null : _calcDistance,
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.secondary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: _calcLoading
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.secondary))
                      : const Icon(Icons.calculate_outlined, color: AppTheme.secondary, size: 18),
                  label: Text(_calcLoading ? 'Dang tinh...' : 'Tinh khoang cach', style: const TextStyle(color: AppTheme.secondary)),
                )),
              const SizedBox(height: 12),
            ]) : const SizedBox.shrink(),
          ),
        ],
        Row(children: [
          Text('So luong (${_selected!.unit})', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const Spacer(),
          _QtyBtn(icon: Icons.remove, onTap: () {
            if (_qty > 0.5) setState(() { _qty = double.parse((_qty - 0.5).toStringAsFixed(1)); _qtyCtrl.text = _qty.toStringAsFixed(1); });
          }),
          SizedBox(width: 72, child: TextField(
            controller: _qtyCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center,
            onChanged: (v) => setState(() => _qty = double.tryParse(v) ?? 1),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade200)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade200)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.primary)),
            ),
          )),
          _QtyBtn(icon: Icons.add, onTap: () {
            setState(() { _qty = double.parse((_qty + 0.5).toStringAsFixed(1)); _qtyCtrl.text = _qty.toStringAsFixed(1); });
          }),
        ]),
        const SizedBox(height: 12),
        _inputField(_noteCtrl, 'Ghi chu (tuy chon)...', const Icon(Icons.note_outlined, size: 18)),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, height: 50,
          child: ElevatedButton.icon(
            onPressed: _loading ? null : _submit,
            icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.check_circle_outline),
            label: const Text('Ghi nhan hoat dong'),
          )),
      ]),
    );
  }

  Widget _inputField(TextEditingController ctrl, String hint, Widget? prefix) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint, prefixIcon: prefix,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        filled: true, fillColor: Colors.grey.shade50,
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36, margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: AppTheme.primary, size: 18),
    ),
  );
}
