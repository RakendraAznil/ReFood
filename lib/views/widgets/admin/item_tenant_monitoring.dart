import 'package:flutter/material.dart';

import '../../../models/admin_monitoring_model.dart';
import '../../../utils/app_colors.dart';

class ItemTenantMonitoring extends StatelessWidget {
  const ItemTenantMonitoring({
    super.key,
    required this.tenant,
    required this.warnaDiskon,
    required this.onTap,
  });

  final TenantMonitoringSummary tenant;
  final Color warnaDiskon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasDiscount = tenant.maxDiscountPercent > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Ikon kantin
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

                // Info gerai, lokasi, badge diskon tertinggi, menu aktif & stok
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.namaGerai,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: AppColors.textGray,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              tenant.lokasiTenant,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGray,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: hasDiscount
                                  ? warnaDiskon.withValues(alpha: 0.14)
                                  : AppColors.coolGray,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hasDiscount
                                  ? 'Diskon s.d. ${tenant.maxDiscountPercent}%'
                                  : 'Belum ada diskon',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: hasDiscount
                                    ? warnaDiskon
                                    : AppColors.textGray,
                              ),
                            ),
                          ),
                          Text(
                            '${tenant.menuAktifCount} Menu Aktif',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textBlack,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Stok: ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textGray,
                                ),
                              ),
                              Text(
                                '${tenant.totalStok}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textBlack,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textGray,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
