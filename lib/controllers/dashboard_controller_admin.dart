import 'package:flutter/material.dart';

import '../models/admin_monitoring_model.dart';
import '../models/makanan_model.dart';
import '../models/statistik_model.dart';
import '../services/admin_api_service.dart';
import '../utils/app_colors.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({AdminApiService? apiService})
    : _apiService = apiService ?? AdminApiService();

  final AdminApiService _apiService;

  Statistik statistik = Statistik.empty();
  List<TenantMonitoringSummary> tenants = <TenantMonitoringSummary>[];

  // Retained briefly for backward compatibility before tenant card wiring.
  List<Makanan> listMakanan = <Makanan>[];

  bool isLoading = false;
  String? errorMessage;

  Future<void> loadOverview() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final raw = await _apiService.fetchMonitoringOverview();
      final overview = AdminMonitoringOverview.fromJson(raw);
      statistik = overview.statistik;
      tenants = overview.tenants;
    } on AdminApiException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = 'Gagal memuat data pemantauan sistem.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<AdminTenantFoodsResult> fetchTenantFoods(int tenantId) async {
    final raw = await _apiService.fetchTenantFoods(tenantId);
    return AdminTenantFoodsResult.fromJson(raw);
  }

  Color warnaDiskon(int diskon) {
    if (diskon >= 50) {
      return AppColors.redUrgent;
    } else if (diskon >= 30) {
      return AppColors.orangeWarning;
    } else {
      return AppColors.primary;
    }
  }
}
