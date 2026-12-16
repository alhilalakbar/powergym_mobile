import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_service.dart';
import 'package:powergym_mobile/widgets/auto_sizing_title.dart';

class TransactionDocumentPreviewPage extends StatefulWidget {
  const TransactionDocumentPreviewPage({
    required this.title,
    required this.filename,
    required this.bytes,
    super.key,
    this.onPrint,
    this.pdfDocumentLoader,
    this.documentService = const TransactionDocumentService(),
  });
  final String title, filename;
  final Uint8List bytes;
  final Future<void> Function()? onPrint;
  final Future<PdfDocument> Function(Uint8List bytes)? pdfDocumentLoader;
  final TransactionDocumentService documentService;
  @override
  State<TransactionDocumentPreviewPage> createState() =>
      _TransactionDocumentPreviewPageState();
}

class _TransactionDocumentPreviewPageState
    extends State<TransactionDocumentPreviewPage> {
  PdfControllerPinch? _controller;
  Object? _error;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final loader = widget.pdfDocumentLoader;
      final doc = loader == null
          ? await PdfDocument.openData(widget.bytes)
          : await loader(widget.bytes);
      if (!mounted) {
        await doc.close();
        return;
      }
      setState(
        () => _controller = PdfControllerPinch(document: Future.value(doc)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final ok = await widget.documentService.save(
        bytes: widget.bytes,
        filename: widget.filename,
      );
      if (mounted)
        _message(ok ? 'PDF berhasil disimpan.' : 'Penyimpanan dibatalkan.');
    } catch (e) {
      if (mounted) _message('PDF gagal disimpan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);

    try {
      final status = await widget.documentService.share(
        bytes: widget.bytes,
        filename: widget.filename,
      );

      if (mounted && status == ShareResultStatus.unavailable) {
        _message('Berbagi tidak tersedia pada perangkat ini.');
      }
    } catch (e) {
      if (mounted) {
        _message('PDF gagal dibagikan: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _print() async {
    if (widget.onPrint == null) return;
    setState(() => _busy = true);
    try {
      await widget.onPrint!();
      if (mounted) _message('Data berhasil dikirim ke printer');
    } catch (e) {
      if (mounted) _message('Pencetakan gagal: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: AutoSizingTitle(text: widget.title)),
      body: _error != null
          ? Center(child: Text('Nota tidak dapat dibuka: $_error'))
          : controller == null
          ? const Center(child: CircularProgressIndicator())
          : PdfViewPinch(controller: controller),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_alt),
                label: const Text('Simpan PDF'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _share,
                icon: const Icon(Icons.share),
                label: const Text('Bagikan'),
              ),
              if (widget.onPrint != null)
                FilledButton.icon(
                  onPressed: _busy ? null : _print,
                  icon: const Icon(Icons.print),
                  label: const Text('Cetak'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
