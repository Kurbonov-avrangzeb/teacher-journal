import 'dart:typed_data';

import 'package:image/image.dart' as image;

const studentPhotoMaxSide = 960;
const studentPhotoInputLimit = 24 * 1024 * 1024;

Uint8List compressStudentPhoto(Uint8List bytes) {
  if (bytes.length > studentPhotoInputLimit) {
    throw const FormatException('Photo exceeds the input size limit');
  }
  final input = image.decodeImage(bytes);
  if (input == null) throw const FormatException('Unsupported image');
  final oriented = image.bakeOrientation(input);
  final landscape = oriented.width >= oriented.height;
  final largest = landscape ? oriented.width : oriented.height;
  final scaled = largest > studentPhotoMaxSide
      ? image.copyResize(
          oriented,
          width: landscape ? studentPhotoMaxSide : null,
          height: landscape ? null : studentPhotoMaxSide,
          interpolation: image.Interpolation.average,
        )
      : oriented;
  final clean = image.Image(
    width: scaled.width,
    height: scaled.height,
    numChannels: 3,
  );
  image.compositeImage(clean, scaled);
  return image.encodeJpg(clean, quality: 85);
}
