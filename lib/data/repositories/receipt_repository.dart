import 'dart:typed_data';

import '../services/manager_api.dart';

abstract interface class ReceiptRepository {
  // null when the transaction has no receipt yet
  Future<Uint8List?> fetchReceipt(String transactionId);

  Future<void> saveReceipt(
    String transactionId,
    Uint8List bytes,
    String contentType,
  );
}

// Receipts live on the server next to the transaction, so they also work in
// the browser, where the app can't keep files on disk
class ApiReceiptRepository implements ReceiptRepository {
  ApiReceiptRepository({required this._api});

  final ManagerApi _api;

  @override
  Future<Uint8List?> fetchReceipt(String transactionId) =>
      _api.fetchReceipt(transactionId);

  @override
  Future<void> saveReceipt(
    String transactionId,
    Uint8List bytes,
    String contentType,
  ) => _api.uploadReceipt(transactionId, bytes, contentType);
}

// For tests and FAKE_DATA mode, forgets everything on restart
class InMemoryReceiptRepository implements ReceiptRepository {
  final _receipts = <String, Uint8List>{};
  bool failSave = false;
  bool failFetch = false;

  @override
  Future<Uint8List?> fetchReceipt(String transactionId) async {
    if (failFetch) {
      throw Exception('fetch failed');
    }
    return _receipts[transactionId];
  }

  @override
  Future<void> saveReceipt(
    String transactionId,
    Uint8List bytes,
    String contentType,
  ) async {
    if (failSave) {
      throw Exception('save failed');
    }
    _receipts[transactionId] = bytes;
  }
}
