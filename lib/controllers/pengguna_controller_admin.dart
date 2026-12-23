import 'package:flutter/foundation.dart';

import '../models/admin_tenant_model.dart';
import '../models/pengguna_model.dart';
import '../services/admin_api_service.dart';

class PenggunaController extends ChangeNotifier {
  PenggunaController({AdminApiService? apiService})
    : _apiService = apiService ?? AdminApiService();

  final AdminApiService _apiService;

  // --- State: Semua Pengguna ---
  String filterDipilih = 'Semua';
  String kataCari = '';
  int totalSemua = 0;
  int totalTenant = 0;
  int totalKonsumen = 0;
  List<Pengguna> semuaPengguna = <Pengguna>[];
  bool isLoadingUsers = false;
  String? userError;

  // --- State: Verifikasi Tenant ---
  String tenantStatusFilter = 'pending';
  String tenantSearchQuery = '';
  AdminTenantSummary tenantSummary = AdminTenantSummary.empty();
  List<AdminTenantRegistration> tenants = <AdminTenantRegistration>[];
  bool isLoadingTenants = false;
  String? tenantError;
  int? processingTenantId;

  Future<void> loadAll() async {
    await Future.wait([loadTenants(), loadUsers()]);
  }

  Future<void> loadTenants() async {
    isLoadingTenants = true;
    tenantError = null;
    notifyListeners();

    try {
      final raw = await _apiService.fetchTenants(
        status: tenantStatusFilter,
        search: tenantSearchQuery,
      );
      final result = AdminTenantListResult.fromJson(raw);
      tenantSummary = result.summary;
      tenants = result.tenants;
    } on AdminApiException catch (e) {
      tenantError = e.message;
    } catch (_) {
      tenantError = 'Gagal memuat daftar pendaftaran tenant.';
    } finally {
      isLoadingTenants = false;
      notifyListeners();
    }
  }

  Future<void> loadUsers() async {
    isLoadingUsers = true;
    userError = null;
    notifyListeners();

    try {
      final raw = await _apiService.fetchUsers();
      final summary =
          (raw['summary'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final data = (raw['data'] as List<dynamic>?) ?? <dynamic>[];

      totalSemua = (summary['total_semua'] as num?)?.toInt() ?? data.length;
      totalTenant = (summary['total_tenant'] as num?)?.toInt() ?? 0;
      totalKonsumen = (summary['total_konsumen'] as num?)?.toInt() ?? 0;
      semuaPengguna = data
          .whereType<Map<String, dynamic>>()
          .map(Pengguna.fromJson)
          .toList();
    } on AdminApiException catch (e) {
      userError = e.message;
    } catch (_) {
      userError = 'Gagal memuat daftar pengguna.';
    } finally {
      isLoadingUsers = false;
      notifyListeners();
    }
  }

  Future<void> setTenantStatusFilter(String status) async {
    if (tenantStatusFilter == status) return;
    tenantStatusFilter = status;
    await loadTenants();
  }

  Future<void> setTenantSearchQuery(String query) async {
    tenantSearchQuery = query;
    await loadTenants();
  }

  Future<String> approveTenant(int tenantId) async {
    processingTenantId = tenantId;
    notifyListeners();

    try {
      final raw = await _apiService.approveTenant(tenantId);
      final message =
          (raw['message'] as String?) ?? 'Tenant berhasil disetujui.';
      await Future.wait([loadTenants(), loadUsers()]);
      return message;
    } finally {
      processingTenantId = null;
      notifyListeners();
    }
  }

  Future<String> rejectTenant(int tenantId) async {
    processingTenantId = tenantId;
    notifyListeners();

    try {
      final raw = await _apiService.rejectTenant(tenantId);
      final message =
          (raw['message'] as String?) ?? 'Pendaftaran tenant ditolak.';
      await Future.wait([loadTenants(), loadUsers()]);
      return message;
    } finally {
      processingTenantId = null;
      notifyListeners();
    }
  }

  void gantiFilter(String filter) {
    filterDipilih = filter;
    notifyListeners();
  }

  void cariPengguna(String kata) {
    kataCari = kata;
    notifyListeners();
  }

  List<Pengguna> getPenggunaTampil() {
    final String kata = kataCari.trim().toLowerCase();
    return semuaPengguna.where((p) {
      final bool cocokFilter =
          filterDipilih == 'Semua' || p.role == filterDipilih;
      final bool cocokCari =
          kata.isEmpty ||
          p.nama.toLowerCase().contains(kata) ||
          p.email.toLowerCase().contains(kata) ||
          p.role.toLowerCase().contains(kata) ||
          (p.noHp?.toLowerCase().contains(kata) ?? false) ||
          (p.lokasiTenant?.toLowerCase().contains(kata) ?? false);
      return cocokFilter && cocokCari;
    }).toList();
  }
}
