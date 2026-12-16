import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class TransactionDocumentService {
  const TransactionDocumentService();

  Future<bool> save({
    required Uint8List bytes,
    required String filename,
  }) async {
    final path = await FilePicker.saveFile(
      fileName: filename,
      bytes: bytes,
    );

    return path != null && path.toString().isNotEmpty;
  }

  Future<ShareResultStatus> share({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'application/pdf',
  }) async {
    final directory = await getTemporaryDirectory();

    final file = File('${directory.path}/$filename');

    await file.writeAsBytes(bytes, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: mimeType,
          ),
        ],
        title: filename,
      ),
    );

    return result.status;
  }
}
