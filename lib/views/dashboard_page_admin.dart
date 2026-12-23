import 'package:flutter/material.dart';

import '../controllers/dashboard_controller_admin.dart';
import '../models/admin_monitoring_model.dart';
import '../utils/app_colors.dart';
import 'admin/tenant_menu_detail_page.dart';
import 'widgets/admin/header_dashboard.dart';
import 'widgets/admin/item_tenant_monitoring.dart';
import 'widgets/admin/kartu_info.dart';
import 'widgets/admin/status_pesanan.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.controller});

  final DashboardController? controller;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? DashboardController();
    _controller.addListener(_onControllerUpdated);
    _controller.loadOverview();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdated);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onControllerUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openTenantMenus(TenantMonitoringSummary tenant) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TenantMenuDetailPage(
          tenantSummary: tenant,
          controller: _controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stat = _controller.statistik;

    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: SafeArea(
        child: Column(
          children: [
            HeaderDashboard(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _controller.loadOverview,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_controller.errorMessage != null) ...[
                        _buildErrorBanner(_controller.errorMessage!),
                        const SizedBox(height: 12),
                      ],

                      // Dua kartu ringkasan atas
                      Row(
                        children: [
                          Expanded(
                            child: KartuInfo(
                              judul: 'Stok Makanan',
                              angka: '${stat.stokMakanan}',
                              satuan: 'Porsi',
                              keterangan: '${stat.menuAktif} Menu Aktif',
                              icon: Icons.inventory_2,
                              warnaIcon: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: KartuInfo(
                              judul: 'Total Pesanan',
                              angka: '${stat.totalPesanan}',
                              satuan: 'Order',
                              keterangan: '${stat.keberhasilan} Keberhasilan',
                              icon: Icons.shopping_cart_outlined,
                              warnaIcon: AppColors.textGray,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Kartu status pesanan real-time
                      StatusPesanan(statistik: stat),

                      const SizedBox(height: 20),

                      // Judul daftar pantauan per tenant
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pantauan Makanan &\nUrgency Discount',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                          ),
                          Text(
                            '${stat.jumlahKantin} Kantin\nTerhubung',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textGray,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Daftar kantin / tenant terhubung
                      if (_controller.isLoading && _controller.tenants.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else if (_controller.tenants.isEmpty)
                        _buildEmptyTenantCard()
                      else
                        for (final tenant in _controller.tenants)
                          ItemTenantMonitoring(
                            tenant: tenant,
                            warnaDiskon: _controller.warnaDiskon(
                              tenant.maxDiscountPercent,
                            ),
                            onTap: () => _openTenantMenus(tenant),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.redUrgent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.redUrgent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.redUrgent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.textBlack),
            ),
          ),
          TextButton(
            onPressed: _controller.loadOverview,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.redUrgent,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Ulangi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTenantCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.store_mall_directory_outlined,
            color: AppColors.textGray,
            size: 36,
          ),
          SizedBox(height: 8),
          Text(
            'Belum ada kantin terhubung yang aktif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }
}
