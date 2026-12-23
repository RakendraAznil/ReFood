import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/admin_tenant_model.dart';
import '../../../utils/app_colors.dart';

class ItemVerifikasiTenant extends StatelessWidget {
  const ItemVerifikasiTenant({
    super.key,
    required this.tenant,
    required this.isProcessing,
    required this.onTapDetail,
    required this.onApprove,
    required this.onReject,
  });

  final AdminTenantRegistration tenant;
  final bool isProcessing;
  final VoidCallback onTapDetail;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final _StatusStyle style = _statusStyle(tenant.approvalStatus);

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
          onTap: onTapDetail,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: style.bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.store_rounded,
                        color: style.color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tenant.namaGerai,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textBlack,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: style.bgColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  style.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: style.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          _infoRow(
                            Icons.location_on_outlined,
                            tenant.lokasiTenant,
                          ),
                          const SizedBox(height: 2),
                          _infoRow(
                            Icons.person_outline_rounded,
                            '${tenant.namaPemilik} • ${tenant.email}',
                          ),
                          const SizedBox(height: 2),
                          _infoRow(Icons.phone_outlined, tenant.noHp),
                        ],
                      ),
                    ),
                  ],
                ),
                if (tenant.isPending || tenant.isRejected) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.coolGray),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (!tenant.isRejected)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isProcessing ? null : onReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.redUrgent,
                              side: const BorderSide(
                                color: AppColors.redUrgent,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text('Tolak'),
                          ),
                        ),
                      if (!tenant.isRejected) const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isProcessing ? null : onApprove,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: isProcessing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 16),
                          label: const Text('Setujui'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textGray),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textGray),
          ),
        ),
      ],
    );
  }

  static _StatusStyle _statusStyle(String status) {
    switch (status) {
      case 'approved':
        return const _StatusStyle(
          label: 'Disetujui',
          color: AppColors.primary,
          bgColor: AppColors.greenSurface,
        );
      case 'rejected':
        return _StatusStyle(
          label: 'Ditolak',
          color: AppColors.redUrgent,
          bgColor: AppColors.redUrgent.withValues(alpha: 0.12),
        );
      default:
        return _StatusStyle(
          label: 'Pending',
          color: AppColors.orangeWarning,
          bgColor: AppColors.orangeWarning.withValues(alpha: 0.15),
        );
    }
  }
}

void showTenantVerificationDetailSheet({
  required BuildContext context,
  required AdminTenantRegistration tenant,
  required VoidCallback onApprove,
  required VoidCallback onReject,
}) {
  final _StatusStyle style = ItemVerifikasiTenant._statusStyle(
    tenant.approvalStatus,
  );
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.softGray,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tenant.namaGerai,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBlack,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: style.bgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      style.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: style.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _detailTile('Lokasi Tenant', tenant.lokasiTenant),
              _detailTile('Nama Pemilik', tenant.namaPemilik),
              _detailTile('Email', tenant.email),
              _detailTile('No. HP / WhatsApp', tenant.noHp),
              if (tenant.createdAt != null)
                _detailTile(
                  'Tanggal Pendaftaran',
                  dateFormat.format(tenant.createdAt!.toLocal()),
                ),
              if (tenant.approvedAt != null)
                _detailTile(
                  'Disetujui Pada',
                  dateFormat.format(tenant.approvedAt!.toLocal()),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!tenant.isRejected)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          onReject();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.redUrgent,
                          side: const BorderSide(color: AppColors.redUrgent),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Tolak'),
                      ),
                    ),
                  if (!tenant.isRejected && !tenant.isApproved)
                    const SizedBox(width: 12),
                  if (!tenant.isApproved)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          onApprove();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Setujui'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _detailTile(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 135,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGray),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textBlack,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StatusStyle {
  const _StatusStyle({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final Color color;
  final Color bgColor;
}
