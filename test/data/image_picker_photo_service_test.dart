import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:manager/data/services/image_picker_photo_service.dart';
import 'package:manager/domain/models/photo.dart';

// The plugin itself is replaced, so these check our mapping of every
// outcome without a camera
void main() {
  test('a picked file becomes PhotoPicked with its bytes', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    ImageSource? asked;
    final service = ImagePickerPhotoService(
      pickImage: (source) async {
        asked = source;
        return XFile.fromData(
          bytes,
          name: 'receipt.png',
          path: 'photos/receipt.png',
        );
      },
    );

    final result = await service.pickPhoto(PhotoSource.camera);

    expect(asked, ImageSource.camera);
    expect(result, isA<PhotoPicked>());
    expect((result as PhotoPicked).bytes, bytes);
    expect(result.contentType, 'image/png');
  });

  test('closing the picker is PhotoCancelled', () async {
    final service = ImagePickerPhotoService(pickImage: (_) async => null);

    expect(
      await service.pickPhoto(PhotoSource.gallery),
      isA<PhotoCancelled>(),
    );
  });

  test('a refused permission is PhotoDenied, not a crash', () async {
    final service = ImagePickerPhotoService(
      pickImage: (_) async =>
          throw PlatformException(code: 'camera_access_denied'),
    );

    expect(await service.pickPhoto(PhotoSource.camera), isA<PhotoDenied>());
  });

  test('any other plugin error is PhotoUnavailable', () async {
    final service = ImagePickerPhotoService(
      pickImage: (_) async =>
          throw PlatformException(code: 'no_available_camera'),
    );

    expect(
      await service.pickPhoto(PhotoSource.camera),
      isA<PhotoUnavailable>(),
    );
  });
}
