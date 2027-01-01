import 'package:flutter/material.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';

class TenantApprovalPage extends StatelessWidget {
  const TenantApprovalPage({
    super.key,
    required this.controller,
    required this.onLogout,
  });

  final AuthController controller;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Gerai'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final tenants = controller.pendingTenants;
          if (tenants.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada pendaftaran gerai yang menunggu.',
                style: TextStyle(color: AppColors.textGray),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: tenants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final tenant = tenants[index];
              return Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.storeName ?? 'Gerai tanpa nama',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Pemilik: ${tenant.name}'),
                      Text('Email: ${tenant.email}'),
                      Text('WhatsApp: ${tenant.phone ?? '-'}'),
                      Text('Lokasi: ${tenant.location ?? '-'}'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => controller.reviewTenant(
                                tenant.email,
                                approve: false,
                              ),
                              child: const Text('Tolak'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                              ),
                              onPressed: () => controller.reviewTenant(
                                tenant.email,
                                approve: true,
                              ),
                              child: const Text('Setujui'),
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
        },
      ),
    );
  }
}
