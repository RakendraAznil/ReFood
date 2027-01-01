import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/admin_monitoring_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/format_currency.dart';

class ItemMakananAdmin extends StatelessWidget {
  const ItemMakananAdmin({
    super.key,
    required this.food,
    required this.warnaDiskon,
  });

  final AdminFoodItem food;
  final Color warnaDiskon;

  @override
  Widget build(BuildContext context) {
    final _CategoryVisual visual = _categoryVisual(food.kategori);
    final _DeadlineInfo? deadlineInfo = _formatDeadline(food.pickupDeadline);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coolGray),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Foto menu atau fallback ikon kategori seperti desain awal
          _buildLeadingVisual(visual),
          const SizedBox(width: 12),

          // Nama menu, kategori/kantin, badge diskon, stok, dan indikator pickup_deadline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${food.kategori} • ${_statusLabel(food.status)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGray,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: warnaDiskon.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Diskon ${food.diskonPersen}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: warnaDiskon,
                        ),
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
                          '${food.stok}',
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
                if (deadlineInfo != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: deadlineInfo.color,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          deadlineInfo.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: deadlineInfo.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Harga diskon hijau tebal & harga normal dicoret di kanan
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                FormatCurrency.rupiah(food.hargaDiskon),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                FormatCurrency.rupiah(food.harga),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textGray,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeadingVisual(_CategoryVisual visual) {
    final String? url = food.imageUrl;
    if (url != null && url.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildIconBox(visual),
        ),
      );
    }

    return _buildIconBox(visual);
  }

  Widget _buildIconBox(_CategoryVisual visual) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: visual.bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(visual.icon, color: Colors.brown),
    );
  }

  _CategoryVisual _categoryVisual(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'minuman':
        return const _CategoryVisual(
          icon: Icons.coffee,
          bgColor: Color(0xFFE8EEFF),
        );
      case 'roti/kue':
        return const _CategoryVisual(
          icon: Icons.fastfood,
          bgColor: AppColors.greenSurface,
        );
      default:
        return const _CategoryVisual(
          icon: Icons.rice_bowl,
          bgColor: Color(0xFFFFF8E1),
        );
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'tersedia':
        return 'Tersedia';
      case 'habis':
        return 'Habis';
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return status;
    }
  }

  _DeadlineInfo? _formatDeadline(DateTime? deadline) {
    if (deadline == null) return null;
    final DateTime localDeadline = deadline.toLocal();
    final DateTime now = DateTime.now();
    final Duration diff = localDeadline.difference(now);
    final String timeStr = DateFormat('HH:mm').format(localDeadline);
    final bool sameDay =
        localDeadline.year == now.year &&
        localDeadline.month == now.month &&
        localDeadline.day == now.day;
    final String formatted = sameDay
        ? 'Ambil s.d. $timeStr'
        : 'Ambil s.d. ${DateFormat('dd/MM HH:mm').format(localDeadline)}';

    if (diff.isNegative) {
      return _DeadlineInfo(
        label: '$formatted (Lewat)',
        color: AppColors.redUrgent,
      );
    }
    if (diff.inMinutes <= 120) {
      return _DeadlineInfo(label: formatted, color: AppColors.redUrgent);
    }
    if (diff.inMinutes <= 240) {
      return _DeadlineInfo(label: formatted, color: AppColors.orangeWarning);
    }
    return _DeadlineInfo(label: formatted, color: AppColors.textGray);
  }
}

class _CategoryVisual {
  const _CategoryVisual({required this.icon, required this.bgColor});

  final IconData icon;
  final Color bgColor;
}

class _DeadlineInfo {
  const _DeadlineInfo({required this.label, required this.color});

  final String label;
  final Color color;
}
