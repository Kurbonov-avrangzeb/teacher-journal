import 'dart:typed_data';

import 'package:image/image.dart' as image;

const studentPhotoMaxSide = 960;
const studentPhotoInputLimit = 24 * 1024 * 1024;

Uint8List compressStudentPhoto(Uint8List bytes) =>
    _compress(bytes, studentPhotoMaxSide, 85);

Uint8List compressSchedulePhoto(Uint8List bytes) => _compress(bytes, 2400, 90);

Uint8List _compress(Uint8List bytes, int maxSide, int quality) {
  if (bytes.length > studentPhotoInputLimit) {
    throw const FormatException('Photo exceeds the input size limit');
  }
  final input = image.decodeImage(bytes);
  if (input == null) throw const FormatException('Unsupported image');
  final oriented = image.bakeOrientation(input);
  final landscape = oriented.width >= oriented.height;
  final largest = landscape ? oriented.width : oriented.height;
  final scaled = largest > maxSide
      ? image.copyResize(
          oriented,
          width: landscape ? maxSide : null,
          height: landscape ? null : maxSide,
          interpolation: image.Interpolation.average,
        )
      : oriented;
  final clean = image.Image(
    width: scaled.width,
    height: scaled.height,
    numChannels: 3,
  );
  image.compositeImage(clean, scaled);
  return image.encodeJpg(clean, quality: quality);
}
