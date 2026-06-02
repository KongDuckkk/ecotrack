import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/datasources/location_service.dart';

class AddActivityScreen extends ConsumerStatefulWidget {
  const AddActivityScreen({super.key});

  @override
  ConsumerState<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends ConsumerState<AddActivityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ActivityType? _selectedType;
  double _quantity = 1;
  final _quantityCtrl = TextEditingController(text: '1');
  final _noteCtrl = TextEditingController();
  final _originCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isCalculatingDistance = false;
  bool _showDistanceCalc = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: ActivityCategory.values.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quantityCtrl.dispose();
    _noteCtrl.dispose();
    _originCtrl.dispose();
    _destinationCtrl.dispose();
    super.dispose();
  }

  bool get _isTransport =>
      _selectedType != null &&
      _selectedType!.category == ActivityCategory.transportation;

  List<ActivityType> _getTypesForCategory(ActivityCategory cat) =>
      ActivityType.values.where((t) => t.category == cat).toList();

  double get _estimatedCarbon {
    if (_selectedType == null) return 0;
    final factor = AppConstants.emissionFactors[_selectedType!.factorKey] ?? 0;
    return factor * _quantity;
  }

  Future<void> _calculateDistance() async {
    if (_originCtrl.text.isEmpty || _destinationCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập điểm đi và điểm đến')),
      );
      return;
    }
    setState(() => _isCalculatingDistance = true);
    final distance = await LocationService.getDistanceFromGoogle(
      origin: _originCtrl.text,
      destination: _destinationCtrl.text,
    );
    if (mounted) {
      setState(() {
        if (distance != null) {
          _quantity = distance;
          _quantityCtrl.text = distance.toStringAsFixed(1);
        }
        _isCalculatingDistance = false;
      });
      if (distance != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Khoảng cách: ${distance.toStringAsFixed(1)} km'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }

  Future<void> _submit() async {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn loại hoạt động')),
      );
      return;
    }
    setState(() => _isLoading = true);
    await ref.read(addActivityProvider.notifier).addActivity(
          type: _selectedType!,
          quantity: _quantity,
          note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✅ Đã ghi nhận ${_estimatedCarbon.toStringAsFixed(3)} kg CO₂'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      ref.invalidate(todayCarbonProvider);
      ref.invalidate(activitiesProvider);
      ref.invalidate(categoryBreakdownProvider);
      ref.invalidate(weeklyDataProvider);
      ref.invalidate(monthlyDataProvider);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Ghi nhật ký hoạt động'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        actions: [
          if (_selectedType != null)
            TextButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary))
                  : const Text('Lưu',
                      style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedType != null) _buildCarbonPreview(),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.primary,
              indicatorWeight: 3,
              tabs: ActivityCategory.values.map((c) => Tab(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.icon), const SizedBox(width: 6), Text(c.displayName),
                ]),
              )).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: ActivityCategory.values.map(_buildCategoryView).toList(),
            ),
          ),
          if (_selectedType != null) _buildBottomPanel(),
        ],
      ),
    );
  }

  Widget _buildCarbonPreview() {
    final color = AppTheme.getCarbonColor(_estimatedCarbon, 5);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(children: [
        Text(_selectedType!.icon, style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_selectedType!.displayName,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          Text('${_quantity.toStringAsFixed(1)} ${_selectedType!.unit}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${_estimatedCarbon.toStringAsFixed(3)} kg',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          const Text('CO₂', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ]),
      ]),
    );
  }

  Widget _buildCategoryView(ActivityCategory cat) {
    final types = _getTypesForCategory(cat);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, childAspectRatio: 0.85,
          crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
        itemCount: types.length,
        itemBuilder: (ctx, i) {
          final type = types[i];
          final isSelected = _selectedType == type;
          final factor = AppConstants.emissionFactors[type.factorKey] ?? 0;
          return GestureDetector(
            onTap: () => setState(() {
              _selectedType = type;
              _showDistanceCalc = type.category == ActivityCategory.transportation;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? AppTheme.primary : Colors.grey.shade200),
                boxShadow: isSelected
                    ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]
                    : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(type.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Text(type.displayName,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppTheme.textPrimary),
                    textAlign: TextAlign.center, maxLines: 2),
                if (factor > 0) ...[
                  const SizedBox(height: 2),
                  Text('${factor}kg/${type.unit}',
                      style: TextStyle(fontSize: 9, color: isSelected ? Colors.white60 : Colors.grey)),
                ],
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Distance calculator for transport
        if (_isTransport) ...[
          GestureDetector(
            onTap: () => setState(() => _showDistanceCalc = !_showDistanceCalc),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.secondary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.secondary.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Text('📍', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                const Expanded(child: Text('Tính khoảng cách (Google Maps)',
                    style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.w600, fontSize: 13))),
                Icon(_showDistanceCalc ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppTheme.secondary, size: 18),
              ]),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _showDistanceCalc ? Column(children: [
              TextFormField(
                controller: _originCtrl,
                decoration: _inputDeco('Điểm xuất phát (VD: Quận 1, HCM)',
                    const Icon(Icons.my_location, size: 18, color: AppTheme.primary)),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _destinationCtrl,
                decoration: _inputDeco('Điểm đến (VD: Quận 7, HCM)',
                    const Icon(Icons.location_on, size: 18, color: AppTheme.error)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isCalculatingDistance ? null : _calculateDistance,
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.secondary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: _isCalculatingDistance
                      ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.secondary))
                      : const Icon(Icons.calculate_outlined, color: AppTheme.secondary, size: 18),
                  label: Text(_isCalculatingDistance ? 'Đang tính...' : 'Tính khoảng cách',
                      style: const TextStyle(color: AppTheme.secondary)),
                ),
              ),
              const SizedBox(height: 12),
            ]) : const SizedBox.shrink(),
          ),
        ],

        // Quantity row
        Row(children: [
          Text('Số lượng (${_selectedType!.unit})',
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const Spacer(),
          _QtyBtn(icon: Icons.remove, onTap: () {
            if (_quantity > 0.5) setState(() {
              _quantity = double.parse((_quantity - 0.5).toStringAsFixed(1));
              _quantityCtrl.text = _quantity.toStringAsFixed(1);
            });
          }),
          SizedBox(
            width: 72,
            child: TextFormField(
              controller: _quantityCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              onChanged: (v) => setState(() => _quantity = double.tryParse(v) ?? 1),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade200)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.primary)),
              ),
            ),
          ),
          _QtyBtn(icon: Icons.add, onTap: () {
            setState(() {
              _quantity = double.parse((_quantity + 0.5).toStringAsFixed(1));
              _quantityCtrl.text = _quantity.toStringAsFixed(1);
            });
          }),
        ]),

        const SizedBox(height: 12),
        TextFormField(
          controller: _noteCtrl,
          decoration: _inputDeco('Ghi chú (tùy chọn)...', const Icon(Icons.note_outlined, size: 18)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity, height: 50,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _submit,
            icon: _isLoading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.check_circle_outline),
            label: const Text('Ghi nhận hoạt động'),
          ),
        ),
      ]),
    );
  }

  InputDecoration _inputDeco(String hint, Widget? prefixIcon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200)),
      filled: true, fillColor: Colors.grey.shade50,
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: AppTheme.primary, size: 18),
    ),
  );
}
