import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/widgets/app_fields.dart';
import 'package:powergym_mobile/widgets/confirmation_dialog.dart';
import 'package:powergym_mobile/features/purchasing/requests/data/models/purchase_request_models.dart';
import 'package:powergym_mobile/features/purchasing/requests/presentation/viewmodels/purchase_request_providers.dart';

class PurchaseRequestDecisionPage extends ConsumerStatefulWidget {
  const PurchaseRequestDecisionPage({required this.request, super.key});
  final PurchaseRequestModel request;
  @override
  ConsumerState<PurchaseRequestDecisionPage> createState() =>
      _PurchaseRequestDecisionPageState();
}

class _PurchaseRequestDecisionPageState
    extends ConsumerState<PurchaseRequestDecisionPage> {
  late final List<TextEditingController> _approved;
  late final TextEditingController _note;
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _approved = [
      for (final detail in widget.request.details)
        TextEditingController(text: '${detail.requested}'),
    ];
    _note = TextEditingController();
  }

  @override
  void dispose() {
    for (final controller in _approved) {
      controller.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(String status) async {
    final values = <int>[];
    for (var i = 0; i < _approved.length; i++) {
      final value = int.tryParse(_approved[i].text);
      if (value == null ||
          value < 0 ||
          value > widget.request.details[i].requested) {
        setState(
          () => _error = 'Jumlah disetujui harus 0 sampai jumlah diminta.',
        );
        return;
      }
      values.add(value);
    }
    final allZero = values.every((value) => value == 0);
    if ((status == 'ditolak') != allZero) {
      setState(
        () => _error = 'Status harus sesuai dengan jumlah persetujuan detail.',
      );
      return;
    }
    if (status == 'ditolak' &&
        !await showConfirmationDialog(
          context,
          title: 'Tolak permintaan?',
          message: 'Permintaan akan ditolak dan tidak dapat diedit kembali.',
          confirmLabel: 'Tolak',
          destructive: true,
        )) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(purchaseRequestRepositoryProvider)
          .decide(
            widget.request.id,
            status: status,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            details: [
              for (var i = 0; i < values.length; i++)
                {
                  'id_detail_permintaan': widget.request.details[i].id,
                  'jumlah_disetujui': values[i],
                },
            ],
          );
      if (mounted) context.pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is AppException
              ? error.userMessage
              : 'Keputusan gagal disimpan.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          for (var i = 0; i < widget.request.details.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.request.details[i].product?.name ??
                          'Produk #${widget.request.details[i].productId}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Diminta: ${widget.request.details[i].requested} unit',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: _approved[i],
                      label: 'Jumlah disetujui',
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ),
          AppTextField(
            controller: _note,
            label: 'Catatan keputusan (opsional)',
            enabled: !_saving,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: _saving ? null : () => context.pop(),
                  child: const Text('Batal', maxLines: 1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    backgroundColor: AppColors.error,
                  ),
                  onPressed: _saving ? null : () => _save('ditolak'),
                  child: const Text('Tolak', maxLines: 1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: _saving ? null : () => _save('disetujui'),
                  child: _saving
                      ? const CircularProgressIndicator()
                      : const Text('Setujui', maxLines: 1),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
