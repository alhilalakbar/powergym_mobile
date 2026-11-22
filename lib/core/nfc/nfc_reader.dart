import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';

import 'package:powergym_mobile/core/formatters/rfid_uid_converter.dart';

class NfcReader {
  Future<bool> isAvailable() async {
    final tag = await FlutterNfcKit.nfcAvailability;
    return tag == NFCAvailability.available;
  }

  Future<String> scanUid() async {
    final result = await scan();
    return result.normalizedUid;
  }

  Future<NfcScanResult> scan() async {
    final tag = await FlutterNfcKit.poll(
      timeout: const Duration(seconds: 20),
      iosAlertMessage: 'Tempelkan kartu RFID ke belakang HP',
      androidCheckNDEF: false,
    );
    try {
      return NfcScanResult(
        rawUid: tag.id,
        normalizedUid: normalizeRfidUid(tag.id),
      );
    } finally {
      await FlutterNfcKit.finish(iosAlertMessage: 'Pembacaan selesai');
    }
  }

  Future<void> cancel() => FlutterNfcKit.finish(iosAlertMessage: 'Dibatalkan');
}

class NfcScanResult {
  const NfcScanResult({required this.rawUid, required this.normalizedUid});
  final String rawUid;
  final String normalizedUid;
}
