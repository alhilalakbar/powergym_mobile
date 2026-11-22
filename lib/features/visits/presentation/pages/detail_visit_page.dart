import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/core/formatters/number_formatter.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/attachment_preview.dart';
import 'package:powergym_mobile/widgets/mobile_card_primitives.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_preview_page.dart';
import 'package:powergym_mobile/shared/transactions/transaction_receipt_actions.dart';
import 'package:powergym_mobile/features/printer/presentation/viewmodels/printer_providers.dart';
import 'package:powergym_mobile/features/visits/data/models/visit_models.dart';
import 'package:powergym_mobile/features/visits/presentation/viewmodels/visit_providers.dart';

class VisitDetailPage extends ConsumerStatefulWidget {
  const VisitDetailPage({required this.id, super.key});
  final int id;
  @override
  ConsumerState<VisitDetailPage> createState() => _VisitDetailPageState();
}

class _VisitDetailPageState extends ConsumerState<VisitDetailPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: ref
        .watch(visitDetailProvider(widget.id))
        .when(
          loading: () => const LoadingState(),
          error: (error, _) => ErrorState(
            message: _message(error),
            onRetry: () => ref.invalidate(visitDetailProvider(widget.id)),
          ),
          data: (visit) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _detail(visit),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () async {
                  final selectedPrinter = ref.read(printerProvider).selected;
                  final receipt = await TransactionReceiptActions.visit(visit);
                  if (!mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TransactionDocumentPreviewPage(
                        title: receipt.title,
                        filename: receipt.filename,
                        bytes: receipt.bytes,
                        onPrint: receipt.canPrint && selectedPrinter != null
                            ? () => TransactionReceiptActions.printVisit(
                                visit,
                                selectedPrinter,
                              )
                            : receipt.canPrint
                            ? () async {
                                throw StateError(
                                  'Pilih printer thermal pada Pengaturan terlebih dahulu.',
                                );
                              }
                            : null,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Lihat Nota'),
              ),
              if (visit.status == 'pending') ...[
                if (visit.method == 'qris')
                  OutlinedButton.icon(
                    onPressed: () => _upload(visit),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      visit.proofAvailable ? 'Ganti bukti' : 'Upload bukti',
                    ),
                  ),
                if (visit.method == 'tunai' || visit.proofAvailable)
                  FilledButton(
                    onPressed: () => _run(
                      () => ref.read(visitRepositoryProvider).confirm(visit.id),
                    ),
                    child: const Text('Konfirmasi'),
                  ),
                TextButton(
                  onPressed: () => _run(
                    () => ref.read(visitRepositoryProvider).cancel(visit.id),
                  ),
                  child: const Text('Batalkan'),
                ),
              ],
            ],
          ),
        ),
  );

  Widget _detail(VisitModel visit) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MobileCardHeader(title: visit.code, status: visit.status),
            const SizedBox(height: AppSpacing.sm),
            MobileMetricPair(
              label: 'Biaya kunjungan',
              value: formatMobileCurrency(visit.fee),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail kunjungan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            MobileMetaRow(
              label: 'Tanggal kunjungan',
              value: formatMobileDate(visit.visitedAt),
            ),
            MobileMetaRow(
              label: 'Metode pembayaran',
              value: visit.method.toUpperCase(),
            ),
            MobileMetaRow(
              label: 'Bukti pembayaran',
              value: visit.proofAvailable ? 'Tersedia' : 'Tidak tersedia',
            ),
            if (visit.operatorName != null)
              MobileMetaRow(label: 'Operator', value: visit.operatorName!),
            if (visit.proofAvailable)
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AttachmentPreview(
                      title: 'Bukti ${visit.code}',
                      load: () =>
                          ref.read(visitRepositoryProvider).proof(visit.id),
                    ),
                  ),
                ),
                icon: const Icon(Icons.image_outlined),
                label: const Text('Lihat Bukti'),
              ),
          ],
        ),
      ),
    ],
  );

  Future<void> _upload(VisitModel visit) async {
    final List<PlatformFile> result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );

    if (result.isEmpty) {
      return;
    }

    final path = result.first.path;
    if (path == null || !mounted) return;
    if (await File(path).length() > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran bukti maksimal 5 MB.')),
      );
      return;
    }
    await _run(
      () => ref.read(visitRepositoryProvider).uploadProof(visit.id, path),
    );
  }

  Future<void> _run(Future<VisitModel> Function() action) async {
    final result = await ref.read(visitMutationProvider.notifier).run(action);
    if (result != null && mounted)
      ref.invalidate(visitDetailProvider(widget.id));
  }
}

String _message(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi kunjungan tidak dapat diselesaikan.';
