import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_service.dart';
import 'package:powergym_mobile/widgets/async_states.dart';
import 'package:powergym_mobile/widgets/auto_sizing_title.dart';

class PurchaseDocumentPreviewPage extends StatefulWidget {
  const PurchaseDocumentPreviewPage({
    required this.title,
    required this.filename,
    required this.bytes,
    super.key,
    this.contentType,
  });
  final String title, filename;
  final Uint8List bytes;
  final String? contentType;
  @override
  State<PurchaseDocumentPreviewPage> createState() =>
      _PurchaseDocumentPreviewPageState();
}

class _PurchaseDocumentPreviewPageState
    extends State<PurchaseDocumentPreviewPage> {
  PdfControllerPinch? _pdf;
  Object? _error;
  bool _busy = false;
  bool get _isPdf =>
      widget.contentType?.toLowerCase().split(';').first.trim() ==
          'application/pdf' ||
      (widget.bytes.length >= 5 &&
          String.fromCharCodes(widget.bytes.take(5)) == '%PDF-');
  bool get _isImage =>
      widget.contentType?.toLowerCase().startsWith('image/') == true ||
      (widget.bytes.length >= 3 &&
          widget.bytes[0] == 0xff &&
          widget.bytes[1] == 0xd8 &&
          widget.bytes[2] == 0xff) ||
      (widget.bytes.length >= 8 &&
          widget.bytes[0] == 0x89 &&
          widget.bytes[1] == 0x50 &&
          widget.bytes[2] == 0x4e &&
          widget.bytes[3] == 0x47);
  @override
  void initState() {
    super.initState();
    if (_isPdf) _open();
  }

  Future<void> _open() async {
    try {
      final doc = await PdfDocument.openData(widget.bytes);
      if (!mounted) {
        await doc.close();
        return;
      }
      setState(() => _pdf = PdfControllerPinch(document: Future.value(doc)));
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final ok = await const TransactionDocumentService().save(
        bytes: widget.bytes,
        filename: widget.filename,
      );
      if (mounted)
        _message(ok ? 'Dokumen berhasil disimpan.' : 'Penyimpanan dibatalkan.');
    } catch (e) {
      if (mounted) _message('Dokumen gagal disimpan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final result = await const TransactionDocumentService().share(
        bytes: widget.bytes,
        filename: widget.filename,
        mimeType:
            widget.contentType ?? (_isPdf ? 'application/pdf' : 'image/*'),
      );
      if (mounted && result == ShareResultStatus.unavailable)
        _message('Berbagi tidak tersedia.');
    } catch (e) {
      if (mounted) _message('Dokumen gagal dibagikan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
  @override
  Widget build(BuildContext context) {
    final body = _error != null
        ? ErrorState(
            message: 'Dokumen tidak dapat ditampilkan.',
            onRetry: () {
              setState(() {
                _error = null;
                _pdf = null;
              });
              if (_isPdf) _open();
            },
          )
        : _isPdf
        ? (_pdf == null
              ? const LoadingState(message: 'Membuka dokumen...')
              : PdfViewPinch(controller: _pdf!))
        : _isImage
        ? InteractiveViewer(
            child: Center(
              child: Image.memory(widget.bytes, fit: BoxFit.contain),
            ),
          )
        : const ErrorState(message: 'Format dokumen tidak didukung.');
    return Scaffold(
      appBar: AppBar(title: AutoSizingTitle(text: widget.title)),
      body: body,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_alt),
                label: const Text('Simpan'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _share,
                icon: const Icon(Icons.share),
                label: const Text('Bagikan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
