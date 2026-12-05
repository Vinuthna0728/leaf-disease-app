import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

/// Isolate-safe container for raw camera frame bytes.
class RawFrameData {
  const RawFrameData({
    required this.width,
    required this.height,
    required this.formatGroup,
    required this.planes,
  });

  final int width;
  final int height;
  final ImageFormatGroup formatGroup;
  final List<RawPlaneData> planes;

  factory RawFrameData.fromCameraImage(CameraImage image) {
    return RawFrameData(
      width: image.width,
      height: image.height,
      formatGroup: image.format.group,
      planes: image.planes
          .map(
            (Plane p) => RawPlaneData(
              bytes: Uint8List.fromList(p.bytes),
              bytesPerRow: p.bytesPerRow,
              bytesPerPixel: p.bytesPerPixel ?? 1,
            ),
          )
          .toList(),
    );
  }
}

class RawPlaneData {
  const RawPlaneData({
    required this.bytes,
    required this.bytesPerRow,
    required this.bytesPerPixel,
  });

  final Uint8List bytes;
  final int bytesPerRow;
  final int bytesPerPixel;
}

class ImageUtils {
  static const int inputSize = 224;

  /// Converts a raw camera frame into a flat [Float32List] of shape
  /// [1, 224, 224, 3] (NHWC), RGB, normalized to [0.0, 1.0].
  static Float32List preprocessFrame(RawFrameData frame) {
    final img.Image rgbImage = _convertToRgb(frame);

    // Center-square crop matching Vinu's UI framing reticle
    final int cropSize = math.min(rgbImage.width, rgbImage.height);
    final int cropX = (rgbImage.width - cropSize) ~/ 2;
    final int cropY = (rgbImage.height - cropSize) ~/ 2;
    final img.Image cropped = img.copyCrop(
      rgbImage,
      x: cropX,
      y: cropY,
      width: cropSize,
      height: cropSize,
    );

    // Bilinear resize to 224x224 per input_spec.json
    final img.Image resized = img.copyResize(
      cropped,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Flatten to NHWC Float32List normalized to [0.0, 1.0]
    final Float32List buffer = Float32List(1 * inputSize * inputSize * 3);
    int index = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final img.Pixel pixel = resized.getPixel(x, y);
        buffer[index++] = pixel.r / 255.0;
        buffer[index++] = pixel.g / 255.0;
        buffer[index++] = pixel.b / 255.0;
      }
    }
    return buffer;
  }

  static img.Image _convertToRgb(RawFrameData frame) {
    if (frame.formatGroup == ImageFormatGroup.bgra8888) {
      return _convertBgra8888(frame);
    }
    return _convertYuv420(frame);
  }

  static img.Image _convertBgra8888(RawFrameData frame) {
    final img.Image image = img.Image(width: frame.width, height: frame.height);
    final Uint8List bytes = frame.planes[0].bytes;
    final int rowStride = frame.planes[0].bytesPerRow;

    for (int y = 0; y < frame.height; y++) {
      for (int x = 0; x < frame.width; x++) {
        final int offset = y * rowStride + x * 4;
        final int b = bytes[offset];
        final int g = bytes[offset + 1];
        final int r = bytes[offset + 2];
        image.setPixelRgb(x, y, r, g, b);
      }
    }
    return image;
  }

  static img.Image _convertYuv420(RawFrameData frame) {
    final int width = frame.width;
    final int height = frame.height;
    final img.Image image = img.Image(width: width, height: height);

    final RawPlaneData yPlane = frame.planes[0];
    final RawPlaneData uPlane = frame.planes[1];
    final RawPlaneData vPlane = frame.planes[2];

    for (int y = 0; y < height; y++) {
      final int uvRow = y ~/ 2;
      for (int x = 0; x < width; x++) {
        final int uvCol = x ~/ 2;

        final int yIndex = y * yPlane.bytesPerRow + x;
        final int uvIndex =
            uvRow * uPlane.bytesPerRow + uvCol * uPlane.bytesPerPixel;

        final int yp = yPlane.bytes[yIndex];
        final int up = uPlane.bytes[uvIndex];
        final int vp = vPlane.bytes[uvIndex];

        final int r = (yp + 1.402 * (vp - 128)).round().clamp(0, 255);
        final int g = (yp - 0.344136 * (up - 128) - 0.714136 * (vp - 128))
            .round()
            .clamp(0, 255);
        final int b = (yp + 1.772 * (up - 128)).round().clamp(0, 255);

        image.setPixelRgb(x, y, r, g, b);
      }
    }
    return image;
  }
}