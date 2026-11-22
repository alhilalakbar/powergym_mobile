import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/async_states.dart';

class AttachmentPreview extends StatefulWidget {
  const AttachmentPreview({
    required this.title,
    required this.load,
    super.key,
    this.contentType,
  });
  final String title;
  final Future<Uint8List> Function() load;
  final String? contentType;
  @override
  State<AttachmentPreview> createState() => _AttachmentPreviewState();
}

class _AttachmentPreviewState extends State<AttachmentPreview> {
  late Future<Uint8List> request;
  @override
  void initState() {
    super.initState();
    request = widget.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: FutureBuilder<Uint8List>(
      future: request,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingState();
        }
        if (snapshot.hasError) {
          return ErrorState(
            message: 'Bukti tidak dapat dimuat.',
            onRetry: () {
              final nextRequest = widget.load();
              setState(() {
                request = nextRequest;
              });
            },
          );
        }
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return const Center(child: Text('Bukti pembayaran tidak tersedia.'));
        }
        if (_isPdf(bytes)) {
          return _PdfDocumentView(bytes: bytes);
        }
        if (!_isImage(bytes)) {
          return const ErrorState(message: 'Format dokumen tidak didukung.');
        }
        return InteractiveViewer(
          minScale: .8,
          maxScale: 5,
          child: Center(
            child: Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (_, error, stackTrace) => const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('Format dokumen tidak dapat ditampilkan.'),
              ),
            ),
          ),
        );
      },
    ),
  );
  bool _isPdf(Uint8List bytes) =>
      widget.contentType == 'application/pdf' ||
      (bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-');
  bool _isImage(Uint8List bytes) =>
      (bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4e &&
          bytes[3] == 0x47) ||
      (bytes.length >= 3 &&
          bytes[0] == 0xff &&
          bytes[1] == 0xd8 &&
          bytes[2] == 0xff) ||
      (bytes.length >= 6 &&
          (String.fromCharCodes(bytes.take(6)) == 'GIF89a' ||
              String.fromCharCodes(bytes.take(6)) == 'GIF87a'));
}

class _PdfDocumentView extends StatefulWidget {
  const _PdfDocumentView({required this.bytes});
  final Uint8List bytes;
  @override
  State<_PdfDocumentView> createState() => _PdfDocumentViewState();
}

class _PdfDocumentViewState extends State<_PdfDocumentView> {
  PdfControllerPinch? _controller;
  Object? _error;
  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final document = await PdfDocument.openData(widget.bytes);
      if (!mounted) {
        await document.close();
        return;
      }
      setState(
        () =>
            _controller = PdfControllerPinch(document: Future.value(document)),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return ErrorState(
        message: 'PDF tidak dapat dibuka.',
        onRetry: () {
          setState(() {
            _error = null;
            _controller = null;
          });
          _open();
        },
      );
    }
    final controller = _controller;
    if (controller == null) {
      return const LoadingState(message: 'Membuka PDF...');
    }
    return PdfViewPinch(controller: controller);
  }
}
