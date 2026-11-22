import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    super.key,
    this.color,
  });

  final String label;
  final Color? color;

  static Color colorFor(String? status) {
    switch (status?.trim().toLowerCase()) {
      case 'berhasil':
      case 'aktif':
      case 'disetujui':
      case 'success':
        return AppColors.success;
      case 'pending':
      case 'menunggu':
      case 'menunggu persetujuan':
      case 'menunggu pembayaran':
      case 'belum lunas':
      case 'belum diterima':
      case 'diterima sebagian':
        return AppColors.warning;
      case 'ditolak':
      case 'dibatalkan':
      case 'gagal':
      case 'nonaktif':
      case 'expired':
      case 'tidak memenuhi syarat':
        return AppColors.error;
      case 'draft':
      case 'informasi':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  factory StatusBadge.semantic({required String label, Key? key}) =>
      StatusBadge(label: label, color: colorFor(label), key: key);

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? colorFor(label);
    final normalizedLabel = label.trim();
    final displayLabel = normalizedLabel.isEmpty
        ? normalizedLabel
        : '${normalizedLabel[0].toUpperCase()}${normalizedLabel.substring(1)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: badgeColor.withValues(alpha: .4)),
      ),
      child: Text(
        displayLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: badgeColor,
        ),
      ),
    );
  }
}
