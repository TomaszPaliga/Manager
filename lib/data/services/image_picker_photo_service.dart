import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/models/photo.dart';
import 'photo_service.dart';

typedef PickImage = Future<XFile?> Function(ImageSource source);

// The plugin asks for the permission itself, and only at this moment, when
// the user taps "Take photo" or "Choose from gallery". Nothing is asked at
// start-up. Every outcome, errors included, is turned into a PhotoResult.
class ImagePickerPhotoService implements PhotoService {
  // pickImage can be replaced in tests, so the mapping below is testable
  // without a camera
  ImagePickerPhotoService({PickImage? pickImage})
    : _pickImage = pickImage ?? _pickWithPlugin;

  final PickImage _pickImage;

  static Future<XFile?> _pickWithPlugin(ImageSource source) {
    // A receipt is still readable at this size and uploads much faster
    return ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
  }

  @override
  Future<PhotoResult> pickPhoto(PhotoSource source) async {
    try {
      final file = await _pickImage(switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      });
      if (file == null) {
        return const PhotoCancelled();
      }
      final bytes = await file.readAsBytes();
      return PhotoPicked(
        bytes,
        contentType: file.mimeType ?? _typeOf(file),
      );
    } on PlatformException catch (e) {
      // camera_access_denied / photo_access_denied, mostly on iOS
      if (e.code.endsWith('access_denied')) {
        return const PhotoDenied();
      }
      return const PhotoUnavailable();
    } catch (_) {
      return const PhotoUnavailable();
    }
  }

  // mimeType is often null on Android and iOS, the file name or path still
  // tells (on some platforms only one of them is filled in)
  String _typeOf(XFile file) {
    final names = [file.name, file.path].map((n) => n.toLowerCase());
    if (names.any((n) => n.endsWith('.png'))) {
      return 'image/png';
    }
    if (names.any((n) => n.endsWith('.webp'))) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }
}
