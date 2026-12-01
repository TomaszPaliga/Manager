import 'dart:typed_data';

enum PhotoSource { camera, gallery }

// Every way picking a photo can end is a value, not an exception, so the
// screen has to handle each one (the switch won't compile otherwise)
sealed class PhotoResult {
  const PhotoResult();
}

final class PhotoPicked extends PhotoResult {
  const PhotoPicked(this.bytes, {this.contentType = 'image/jpeg'});

  final Uint8List bytes;
  final String contentType;
}

// The user closed the camera or the gallery without picking anything
final class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

// The user said no to the camera or photos permission
final class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

// No camera, or the plugin failed for another reason
final class PhotoUnavailable extends PhotoResult {
  const PhotoUnavailable();
}
