import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../utils/app_colors.dart';

class TenantPendingPage extends StatelessWidget {
  const TenantPendingPage({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final AppUser user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final rejected = user.approvalStatus == TenantApprovalStatus.rejected;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Pendaftaran Gerai'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                rejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                size: 76,
                color: rejected ? Colors.redAccent : AppColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                rejected
                    ? 'Pendaftaran belum disetujui'
                    : 'Menunggu persetujuan admin',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                rejected
                    ? 'Admin belum menyetujui ${user.storeName ?? 'gerai Anda'}. Hubungi admin untuk informasi selanjutnya.'
                    : '${user.storeName ?? 'Gerai Anda'} sudah terdaftar. Katalog makanan dapat dikelola setelah admin menyetujui pendaftaran.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGray, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
