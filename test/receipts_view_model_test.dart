import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/data/repositories/receipt_repository.dart';
import 'package:manager/data/services/photo_service.dart';
import 'package:manager/domain/models/photo.dart';
import 'package:manager/ui/receipts/receipts_view_model.dart';

final _photo = Uint8List.fromList([1, 2, 3]);

void main() {
  late InMemoryReceiptRepository repository;

  setUp(() => repository = InMemoryReceiptRepository());

  test('a picked photo is uploaded and shown', () async {
    final vm = ReceiptsViewModel(FakePhotoService(PhotoPicked(_photo)), repository);

    final outcome = await vm.attach('tx-1', PhotoSource.camera);

    expect(outcome, AttachOutcome.saved);
    expect(await repository.fetchReceipt('tx-1'), _photo);
    expect(vm.stateFor('tx-1'), isA<ReceiptLoaded>());
  });

  test('denied permission uploads nothing', () async {
    final vm = ReceiptsViewModel(
      FakePhotoService(const PhotoDenied()),
      repository,
    );

    final outcome = await vm.attach('tx-1', PhotoSource.gallery);

    expect(outcome, AttachOutcome.denied);
    expect(await repository.fetchReceipt('tx-1'), isNull);
  });

  test('closing the camera is not an error', () async {
    final vm = ReceiptsViewModel(
      FakePhotoService(const PhotoCancelled()),
      repository,
    );

    expect(await vm.attach('tx-1', PhotoSource.camera), AttachOutcome.cancelled);
  });

  test('a failed upload keeps the old state', () async {
    repository.failSave = true;
    final vm = ReceiptsViewModel(FakePhotoService(PhotoPicked(_photo)), repository);
    await vm.load('tx-1');

    final outcome = await vm.attach('tx-1', PhotoSource.camera);

    expect(outcome, AttachOutcome.uploadFailed);
    expect(vm.stateFor('tx-1'), isA<ReceiptMissing>());
    expect(vm.isSaving('tx-1'), isFalse);
  });

  test('load() shows the error state when the server fails', () async {
    repository.failFetch = true;
    final vm = ReceiptsViewModel(
      FakePhotoService(const PhotoCancelled()),
      repository,
    );

    await vm.load('tx-1');

    expect(vm.stateFor('tx-1'), isA<ReceiptError>());
  });
}
