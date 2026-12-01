import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/features/authentication/presentation/viewmodels/auth_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/pages/purchase_request_decision_page.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/viewmodels/purchase_request_providers.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/widgets/purchase_request_status.dart';
import 'package:powergym_mobile/features/purchasing/shared/presentation/pages/purchase_document_preview_page.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';

class PurchaseRequestDetailPage extends ConsumerWidget {
  const PurchaseRequestDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(purchaseRequestDetailProvider(id));

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: error is AppException
                ? error.userMessage
                : 'Detail tidak dapat dimuat.',
            onRetry: () {
              ref.invalidate(purchaseRequestDetailProvider(id));
            },
          ),
          data: (request) => _content(context, ref, request),
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            value,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    PurchaseRequestModel request,
  ) {
    final currentUser = ref.watch(authControllerProvider).user;

    final canDecide = currentUser?.isOwner ?? false;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      children: [
        _section(
          context,
          'Identitas permintaan',
          _identityContent(context, request),
        ),

        _section(
          context,
          'Rincian produk',
          Column(
            children: request.details
                .map((detail) => _productCard(context, detail))
                .toList(growable: false),
          ),
        ),

        if (request.status == 'pending')
          _section(
            context,
            'Aksi & Dokumen',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Permintaan ini menunggu keputusan Owner.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),

                if (canDecide) ...[
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        _openDecision(context, ref, request);
                      },
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Buat Keputusan'),
                    ),
                  ),
                ],
              ],
            ),
          ),

        _section(
          context,
          'Dokumen purchasing',
          _documentActions(context, ref, request),
        ),
      ],
    );
  }

  Future<void> _openDecision(
    BuildContext context,
    WidgetRef ref,
    PurchaseRequestModel request,
  ) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PurchaseRequestDecisionPage(request: request),
      ),
    );

    if (result == true) {
      ref.invalidate(purchaseRequestDetailProvider(request.id));
    }
  }

  Widget _identityContent(BuildContext context, PurchaseRequestModel request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          request.code,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),

        const SizedBox(height: AppSpacing.sm),

        StatusBadge(
          label: purchaseRequestStatusLabel(request.status),
          color: purchaseRequestStatusColor(request.status),
        ),

        const Divider(height: AppSpacing.lg),

        _field('Tanggal pengajuan', formatMobileDate(request.date)),
        _field('Pengaju', request.applicant ?? '—'),
        _field('Penyetuju', request.approver ?? '—'),

        if (request.approvedAt != null)
          _field('Tanggal keputusan', formatMobileDate(request.approvedAt)),

        if (request.reason.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          _infoBlock('Alasan permintaan', request.reason),
        ],

        if (request.note.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _infoBlock('Catatan', request.note),
        ],
      ],
    );
  }

  Widget _documentActions(
    BuildContext context,
    WidgetRef ref,
    PurchaseRequestModel request,
  ) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        OutlinedButton.icon(
          onPressed: () {
            _openDocument(context, ref, request, 'request');
          },
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Dokumen Permintaan'),
        ),

        if (request.status != 'pending')
          OutlinedButton.icon(
            onPressed: () {
              _openDocument(context, ref, request, 'approval');
            },
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Dokumen Persetujuan'),
          ),
      ],
    );
  }

  Future<void> _openDocument(
    BuildContext context,
    WidgetRef ref,
    PurchaseRequestModel request,
    String type,
  ) async {
    try {
      final bytes = await ref
          .read(purchaseRequestRepositoryProvider)
          .document(request.id, type);

      if (!context.mounted) return;

      final isRequest = type == 'request';

      await Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PurchaseDocumentPreviewPage(
            title: isRequest
                ? 'Dokumen Permintaan Pembelian'
                : 'Dokumen Persetujuan Pembelian',
            filename:
                '${isRequest ? 'permintaan-pembelian' : 'persetujuan-permintaan-pembelian'}-${request.code}.pdf',
            bytes: bytes,
            contentType: 'application/pdf',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.userMessage
                : 'Dokumen tidak dapat dibuka.',
          ),
        ),
      );
    }
  }

  Widget _productCard(BuildContext context, PurchaseRequestDetailModel detail) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.product?.name ?? 'Produk #${detail.productId}',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),

            if (detail.product?.code != null)
              Text(
                detail.product!.code,
                style: const TextStyle(color: AppColors.textSecondary),
              ),

            const Divider(height: AppSpacing.lg),

            _quantityRow('Diminta', detail.requested),

            _quantityRow(
              'Disetujui',
              detail.approved,
              pending: detail.approved == null,
            ),

            if (detail.note.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Catatan: ${detail.note}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _quantityRow(String label, int? value, {bool pending = false}) {
    final isRejected = label == 'Disetujui' && value == 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Text(
            pending ? 'Belum diputuskan' : '${value ?? 0} unit',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isRejected ? AppColors.error : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: MobileDetailSection(title: title, child: child),
    );
  }

  Widget _field(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(value, textAlign: TextAlign.right),
        ],
      ),
    );
  }
}
