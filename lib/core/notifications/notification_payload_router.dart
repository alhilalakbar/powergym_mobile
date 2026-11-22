import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:go_router/go_router.dart';

Future<void> routePurchaseRequestNotification(
  RemoteMessage message,
  GoRouter router,
) async {
  final data = message.data;
  final type = data['type']?.toString();
  final entityType = data['entity_type']?.toString();
  final id = int.tryParse(data['entity_id']?.toString() ?? '');
  if (id == null || entityType != 'permintaan_pembelian' ||
      !{
        'purchase_request_pending',
        'purchase_request_approved',
        'purchase_request_rejected',
      }.contains(type)) {
    return;
  }
  router.go('/purchase-requests/$id');
}
