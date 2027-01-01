import 'package:flutter/material.dart';

import '../controllers/pengguna_controller_admin.dart';
import '../models/admin_tenant_model.dart';
import '../models/pengguna_model.dart';
import '../services/admin_api_service.dart';
import '../utils/app_colors.dart';
import 'widgets/admin/header_pengguna.dart';
import 'widgets/admin/item_pengguna.dart';
import 'widgets/admin/item_verifikasi_tenant.dart';

class PenggunaPage extends StatefulWidget {
  const PenggunaPage({super.key, this.controller});

  final PenggunaController? controller;

  @override
  State<PenggunaPage> createState() => _PenggunaPageState();
}

class _PenggunaPageState extends State<PenggunaPage> {
  late final PenggunaController _controller;
  late final bool _ownsController;
  int _selectedSubTab = 0; // 0: Verifikasi Tenant, 1: Semua Pengguna

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? PenggunaController();
    _controller.addListener(_onControllerUpdated);
    _controller.loadAll();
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

  Future<void> _confirmAndRunAction({
    required AdminTenantRegistration tenant,
    required bool approve,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(approve ? 'Setujui Tenant?' : 'Tolak Tenant?'),
          content: Text(
            approve
                ? 'Gerai "${tenant.namaGerai}" (${tenant.lokasiTenant}) akan diaktifkan dan dapat mengelola makanan di ReFood.'
                : 'Pendaftaran gerai "${tenant.namaGerai}" akan ditolak dan tidak dapat mengunggah makanan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: approve
                    ? AppColors.primary
                    : AppColors.redUrgent,
              ),
              child: Text(approve ? 'Setujui' : 'Tolak'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      final String message = approve
          ? await _controller.approveTenant(tenant.tenantId)
          : await _controller.rejectTenant(tenant.tenantId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: approve ? AppColors.primary : AppColors.redUrgent,
        ),
      );
    } on AdminApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.redUrgent,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memproses aksi verifikasi tenant.'),
          backgroundColor: AppColors.redUrgent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: SafeArea(
        child: Column(
          children: [
            HeaderPengguna(total: _controller.totalSemua),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _buildSubTabSwitcher(),
            ),
            Expanded(
              child: _selectedSubTab == 0
                  ? _buildVerifikasiTenantTab()
                  : _buildSemuaPenggunaTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubTabSwitcher() {
    final int pendingCount = _controller.tenantSummary.pending;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.coolGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _subTabButton(
              index: 0,
              label: 'Verifikasi Tenant',
              badgeCount: pendingCount,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: _subTabButton(index: 1, label: 'Semua Pengguna')),
        ],
      ),
    );
  }

  Widget _subTabButton({
    required int index,
    required String label,
    int badgeCount = 0,
  }) {
    final bool selected = _selectedSubTab == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedSubTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? AppColors.primaryDark : AppColors.textGray,
                ),
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.orangeWarning,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVerifikasiTenantTab() {
    final summary = _controller.tenantSummary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              TextField(
                onSubmitted: _controller.setTenantSearchQuery,
                onChanged: (value) {
                  if (value.isEmpty) {
                    _controller.setTenantSearchQuery('');
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Cari gerai, lokasi, pemilik, atau no HP...',
                  hintStyle: const TextStyle(
                    color: AppColors.textGray,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textGray,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.softGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _statusChip(
                      label: 'Pending (${summary.pending})',
                      value: 'pending',
                    ),
                    const SizedBox(width: 8),
                    _statusChip(
                      label: 'Approved (${summary.approved})',
                      value: 'approved',
                    ),
                    const SizedBox(width: 8),
                    _statusChip(
                      label: 'Rejected (${summary.rejected})',
                      value: 'rejected',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _controller.loadTenants,
            child: _buildTenantListBody(),
          ),
        ),
      ],
    );
  }

  Widget _buildTenantListBody() {
    if (_controller.isLoadingTenants && _controller.tenants.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_controller.tenantError != null && _controller.tenants.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _buildErrorBox(_controller.tenantError!, _controller.loadTenants),
        ],
      );
    }

    if (_controller.tenants.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: const [
          Center(
            child: Text(
              'Tidak ada data tenant pada status ini.',
              style: TextStyle(color: AppColors.textGray),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: _controller.tenants.length,
      itemBuilder: (context, index) {
        final tenant = _controller.tenants[index];
        return ItemVerifikasiTenant(
          tenant: tenant,
          isProcessing: _controller.processingTenantId == tenant.tenantId,
          onTapDetail: () => showTenantVerificationDetailSheet(
            context: context,
            tenant: tenant,
            onApprove: () =>
                _confirmAndRunAction(tenant: tenant, approve: true),
            onReject: () =>
                _confirmAndRunAction(tenant: tenant, approve: false),
          ),
          onApprove: () => _confirmAndRunAction(tenant: tenant, approve: true),
          onReject: () => _confirmAndRunAction(tenant: tenant, approve: false),
        );
      },
    );
  }

  Widget _buildSemuaPenggunaTab() {
    final List<Pengguna> dataTampil = _controller.getPenggunaTampil();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              TextField(
                onChanged: _controller.cariPengguna,
                decoration: InputDecoration(
                  hintText: 'Cari nama, email, atau tenant...',
                  hintStyle: const TextStyle(
                    color: AppColors.textGray,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textGray,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.softGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buatChip('Semua (${_controller.totalSemua})', 'Semua'),
                    const SizedBox(width: 8),
                    _buatChip('Tenant (${_controller.totalTenant})', 'Tenant'),
                    const SizedBox(width: 8),
                    _buatChip(
                      'Konsumen (${_controller.totalKonsumen})',
                      'Konsumen',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _controller.loadUsers,
            child: _controller.isLoadingUsers && dataTampil.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _controller.userError != null && dataTampil.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      _buildErrorBox(
                        _controller.userError!,
                        _controller.loadUsers,
                      ),
                    ],
                  )
                : dataTampil.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: const [
                      Center(
                        child: Text(
                          'Data tidak ditemukan',
                          style: TextStyle(color: AppColors.textGray),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: dataTampil.length,
                    itemBuilder: (_, index) =>
                        ItemPengguna(pengguna: dataTampil[index]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _statusChip({required String label, required String value}) {
    final bool selected = _controller.tenantStatusFilter == value;

    return GestureDetector(
      onTap: () => _controller.setTenantStatusFilter(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.softGray,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? Colors.white : AppColors.textBlack,
          ),
        ),
      ),
    );
  }

  Widget _buatChip(String label, String nilaiFilter) {
    final bool dipilih = _controller.filterDipilih == nilaiFilter;

    return GestureDetector(
      onTap: () => _controller.gantiFilter(nilaiFilter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: dipilih ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: dipilih ? AppColors.primary : AppColors.softGray,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: dipilih ? FontWeight.bold : FontWeight.normal,
            color: dipilih ? Colors.white : AppColors.textBlack,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBox(String message, VoidCallback onRetry) {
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
            onPressed: onRetry,
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
