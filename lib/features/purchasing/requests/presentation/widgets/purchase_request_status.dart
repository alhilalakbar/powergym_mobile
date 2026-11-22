import 'package:powergym_mobile/core/theme/app_colors.dart';

import 'package:flutter/material.dart';

String purchaseRequestStatusLabel(String status) => switch (status) {
  'pending' => 'Menunggu Persetujuan',
  'disetujui' => 'Disetujui',
  'ditolak' => 'Ditolak',
  _ => status,
};

Color purchaseRequestStatusColor(String status) => switch (status) {
  'pending' => AppColors.warning,
  'disetujui' => AppColors.success,
  'ditolak' => AppColors.error,
  _ => AppColors.textSecondary,
};
