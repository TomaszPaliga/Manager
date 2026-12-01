import '../../domain/models/photo.dart';

// Takes or picks a photo. The real one is ImagePickerPhotoService, the only
// file in the app that imports the image_picker plugin.
abstract interface class PhotoService {
  Future<PhotoResult> pickPhoto(PhotoSource source);
}

// For tests: always returns the same result, no device needed
class FakePhotoService implements PhotoService {
  FakePhotoService(this.result);

  PhotoResult result;
  PhotoSource? lastSource;

  @override
  Future<PhotoResult> pickPhoto(PhotoSource source) async {
    lastSource = source;
    return result;
  }
}
