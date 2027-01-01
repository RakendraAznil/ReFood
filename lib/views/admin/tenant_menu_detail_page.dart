import 'package:flutter/material.dart';

import '../../controllers/dashboard_controller_admin.dart';
import '../../models/admin_monitoring_model.dart';
import '../../services/admin_api_service.dart';
import '../../utils/app_colors.dart';
import '../widgets/admin/item_makanan_admin.dart';

class TenantMenuDetailPage extends StatefulWidget {
  const TenantMenuDetailPage({
    super.key,
    required this.tenantSummary,
    required this.controller,
  });

  final TenantMonitoringSummary tenantSummary;
  final DashboardController controller;

  @override
  State<TenantMenuDetailPage> createState() => _TenantMenuDetailPageState();
}

class _TenantMenuDetailPageState extends State<TenantMenuDetailPage> {
  late TenantMonitoringSummary _tenant;
  List<AdminFoodItem> _foods = <AdminFoodItem>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tenant = widget.tenantSummary;
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.controller.fetchTenantFoods(_tenant.tenantId);
      if (!mounted) return;
      setState(() {
        _tenant = result.tenant;
        _foods = result.foods;
        _isLoading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat daftar menu tenant.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tenant.namaGerai,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
            ),
            Text(
              _tenant.lokasiTenant,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.textGray),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadFoods,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadFoods,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _buildTenantHeaderCard(),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Menu & Urgency Discount',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
                Text(
                  '${_foods.length} Menu',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (_errorMessage != null)
              _buildErrorCard(_errorMessage!)
            else if (_foods.isEmpty)
              _buildEmptyState()
            else
              ..._foods.map(
                (food) => ItemMakananAdmin(
                  food: food,
                  warnaDiskon: widget.controller.warnaDiskon(food.diskonPersen),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTenantHeaderCard() {
    final Color discountColor = widget.controller.warnaDiskon(
      _tenant.maxDiscountPercent,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.greenSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.primaryDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tenant.namaGerai,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBlack,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _tenant.lokasiTenant,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGray,
                      ),
                    ),
                    if (_tenant.noHp.isNotEmpty && _tenant.noHp != '-') ...[
                      const SizedBox(height: 2),
                      Text(
                        'WA/HP: ${_tenant.noHp}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _summaryPill(
                '${_tenant.menuAktifCount} Menu Aktif',
                AppColors.primary,
                AppColors.greenSurface,
              ),
              _summaryPill(
                'Total Stok: ${_tenant.totalStok}',
                AppColors.textBlack,
                AppColors.backgroundApp,
              ),
              if (_tenant.maxDiscountPercent > 0)
                _summaryPill(
                  'Diskon s.d. ${_tenant.maxDiscountPercent}%',
                  discountColor,
                  discountColor.withValues(alpha: 0.14),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryPill(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.redUrgent,
            size: 36,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textBlack),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _loadFoods,
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.restaurant_menu_rounded,
            color: AppColors.textGray,
            size: 36,
          ),
          SizedBox(height: 8),
          Text(
            'Belum ada menu makanan pada tenant ini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }
}
