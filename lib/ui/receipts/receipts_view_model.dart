import 'package:flutter/foundation.dart';

import '../../data/repositories/receipt_repository.dart';
import '../../data/services/photo_service.dart';
import '../../domain/models/photo.dart';

sealed class ReceiptState {
  const ReceiptState();
}

final class ReceiptLoading extends ReceiptState {
  const ReceiptLoading();
}

final class ReceiptMissing extends ReceiptState {
  const ReceiptMissing();
}

final class ReceiptLoaded extends ReceiptState {
  const ReceiptLoaded(this.bytes);

  final Uint8List bytes;
}

final class ReceiptError extends ReceiptState {
  const ReceiptError();
}

// What happened after "Take photo" / "Choose from gallery". The screen turns
// it into a message, the view model doesn't hold any text.
enum AttachOutcome { saved, cancelled, denied, unavailable, uploadFailed }

// The device feature has its own view model, TransactionsViewModel doesn't
// need to know about cameras or photos
class ReceiptsViewModel extends ChangeNotifier {
  ReceiptsViewModel(this._photos, this._receipts);

  final PhotoService _photos;
  final ReceiptRepository _receipts;

  final _states = <String, ReceiptState>{};
  final _saving = <String>{};
  bool _disposed = false;

  ReceiptState stateFor(String transactionId) =>
      _states[transactionId] ?? const ReceiptLoading();

  bool isSaving(String transactionId) => _saving.contains(transactionId);

  // Safe to call from initState: it doesn't notify before the first await
  Future<void> load(String transactionId, {bool force = false}) async {
    final current = _states[transactionId];
    if (!force && (current is ReceiptLoaded || current is ReceiptMissing)) {
      return;
    }
    _states[transactionId] = const ReceiptLoading();
    try {
      final bytes = await _receipts.fetchReceipt(transactionId);
      _states[transactionId] = bytes == null
          ? const ReceiptMissing()
          : ReceiptLoaded(bytes);
    } catch (_) {
      _states[transactionId] = const ReceiptError();
    }
    _notify();
  }

  Future<AttachOutcome> attach(String transactionId, PhotoSource source) async {
    final photo = await _photos.pickPhoto(source);
    switch (photo) {
      case PhotoCancelled():
        return AttachOutcome.cancelled;
      case PhotoDenied():
        return AttachOutcome.denied;
      case PhotoUnavailable():
        return AttachOutcome.unavailable;
      case PhotoPicked(:final bytes, :final contentType):
        _saving.add(transactionId);
        _notify();
        try {
          await _receipts.saveReceipt(transactionId, bytes, contentType);
          _states[transactionId] = ReceiptLoaded(bytes);
          return AttachOutcome.saved;
        } catch (_) {
          // The old receipt (or none) stays as it was
          return AttachOutcome.uploadFailed;
        } finally {
          _saving.remove(transactionId);
          _notify();
        }
    }
  }

  // After logout, photos belong to the previous user
  void clear() {
    _states.clear();
    _saving.clear();
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
