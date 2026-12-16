import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_preview_page.dart';
import 'package:powergym_mobile/shared/transactions/transaction_document_service.dart';

class _FailingTransactionDocumentService extends TransactionDocumentService {
  _FailingTransactionDocumentService(this.onShare);

  final void Function() onShare;

  @override
  Future<ShareResultStatus> share({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'application/pdf',
  }) async {
    onShare();
    throw PlatformException(
      code: 'share_test_error',
      message: 'Simulasi gagal share',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Bagikan menampilkan error saat share platform gagal', (
    tester,
  ) async {
    var shareCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: TransactionDocumentPreviewPage(
          title: 'Nota tes',
          filename: 'nota-tes.pdf',
          bytes: Uint8List.fromList(const [1, 2, 3]),
          pdfDocumentLoader: (_) async {
            throw StateError('PDF preview disabled in test');
          },
          documentService: _FailingTransactionDocumentService(
            () => shareCalled = true,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Bagikan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(shareCalled, isTrue);
    expect(find.textContaining('PDF gagal dibagikan:'), findsOneWidget);
    expect(find.textContaining('Simulasi gagal share'), findsOneWidget);
  });
}
