import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImagePreprocessor {
  const ImagePreprocessor._();

  static Future<Uint8List> processEncoded(
    Uint8List encoded, {
    int tileGridSize = 8,
    double clipLimit = 2,
  }) {
    return compute(_processEncodedImage, {
      'bytes': encoded,
      'tileGridSize': tileGridSize,
      'clipLimit': clipLimit,
    });
  }

  static Future<Uint8List> processCameraFrame(
    Map<String, Object> frameData,
  ) =>
      compute(_processCameraFrame, frameData);

  static img.Image process(
    img.Image source, {
    int outputSize = 224,
    int tileGridSize = 8,
    double clipLimit = 2,
  }) {
    if (outputSize < 1 ||
        tileGridSize < 2 ||
        tileGridSize > outputSize ||
        clipLimit < 1 ||
        clipLimit > 4) {
      throw ArgumentError('Invalid image enhancement parameters.');
    }

    final scale = outputSize / math.min(source.width, source.height);
    final resized = img.copyResize(
      source,
      width: (source.width * scale).round(),
      height: (source.height * scale).round(),
      interpolation: img.Interpolation.linear,
    );
    final left = (resized.width - outputSize) ~/ 2;
    final top = (resized.height - outputSize) ~/ 2;
    final cropped = img.copyCrop(
      resized,
      x: left,
      y: top,
      width: outputSize,
      height: outputSize,
    );
    return _clahe(_medianDenoise(cropped), tileGridSize, clipLimit);
  }

  static img.Image _medianDenoise(img.Image source) {
    final output = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 3,
    );
    final red = List<int>.filled(9, 0);
    final green = List<int>.filled(9, 0);
    final blue = List<int>.filled(9, 0);

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        var index = 0;
        for (var dy = -1; dy <= 1; dy++) {
          final sampleY = (y + dy).clamp(0, source.height - 1).toInt();
          for (var dx = -1; dx <= 1; dx++) {
            final sampleX = (x + dx).clamp(0, source.width - 1).toInt();
            final pixel = source.getPixel(sampleX, sampleY);
            red[index] = pixel.r.toInt();
            green[index] = pixel.g.toInt();
            blue[index] = pixel.b.toInt();
            index++;
          }
        }
        red.sort();
        green.sort();
        blue.sort();
        output.setPixelRgb(x, y, red[4], green[4], blue[4]);
      }
    }
    return output;
  }

  static img.Image _clahe(img.Image source, int gridSize, double clipLimit) {
    final width = source.width;
    final height = source.height;
    final luminance = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        luminance[y * width + x] = _luminance(source.getPixel(x, y));
      }
    }

    final maps = List<Uint8List>.generate(
      gridSize * gridSize,
      (_) => Uint8List(256),
    );
    for (var tileY = 0; tileY < gridSize; tileY++) {
      final top = tileY * height ~/ gridSize;
      final bottom = (tileY + 1) * height ~/ gridSize;
      for (var tileX = 0; tileX < gridSize; tileX++) {
        final left = tileX * width ~/ gridSize;
        final right = (tileX + 1) * width ~/ gridSize;
        final histogram = List<int>.filled(256, 0);
        for (var y = top; y < bottom; y++) {
          for (var x = left; x < right; x++) {
            histogram[luminance[y * width + x]]++;
          }
        }

        final pixelCount = (right - left) * (bottom - top);
        final limit = math.max(1, (clipLimit * pixelCount / 256).round());
        var excess = 0;
        for (var value = 0; value < histogram.length; value++) {
          if (histogram[value] > limit) {
            excess += histogram[value] - limit;
            histogram[value] = limit;
          }
        }
        final redistributed = excess ~/ histogram.length;
        final remainder = excess % histogram.length;
        for (var value = 0; value < histogram.length; value++) {
          histogram[value] += redistributed;
          if (value < remainder) histogram[value]++;
        }

        var cumulative = 0;
        final map = maps[tileY * gridSize + tileX];
        for (var value = 0; value < histogram.length; value++) {
          cumulative += histogram[value];
          map[value] =
              (cumulative * 255 / pixelCount).round().clamp(0, 255).toInt();
        }
      }
    }

    final output = img.Image(width: width, height: height, numChannels: 3);
    for (var y = 0; y < height; y++) {
      final gridY = (y + 0.5) * gridSize / height - 0.5;
      var topTile = gridY.floor();
      var weightY = gridY - topTile;
      if (topTile < 0) {
        topTile = 0;
        weightY = 0;
      } else if (topTile >= gridSize - 1) {
        topTile = gridSize - 1;
        weightY = 0;
      }
      final bottomTile = math.min(topTile + 1, gridSize - 1).toInt();

      for (var x = 0; x < width; x++) {
        final gridX = (x + 0.5) * gridSize / width - 0.5;
        var leftTile = gridX.floor();
        var weightX = gridX - leftTile;
        if (leftTile < 0) {
          leftTile = 0;
          weightX = 0;
        } else if (leftTile >= gridSize - 1) {
          leftTile = gridSize - 1;
          weightX = 0;
        }
        final rightTile = math.min(leftTile + 1, gridSize - 1).toInt();
        final index = y * width + x;
        final value = luminance[index];
        final topLeft = maps[topTile * gridSize + leftTile][value];
        final topRight = maps[topTile * gridSize + rightTile][value];
        final bottomLeft = maps[bottomTile * gridSize + leftTile][value];
        final bottomRight = maps[bottomTile * gridSize + rightTile][value];
        final topValue = topLeft + (topRight - topLeft) * weightX;
        final bottomValue = bottomLeft + (bottomRight - bottomLeft) * weightX;
        final enhanced =
            (topValue + (bottomValue - topValue) * weightY).round();
        final delta = enhanced - value;
        final pixel = source.getPixel(x, y);
        output.setPixelRgb(
          x,
          y,
          (pixel.r + delta).round().clamp(0, 255),
          (pixel.g + delta).round().clamp(0, 255),
          (pixel.b + delta).round().clamp(0, 255),
        );
      }
    }
    return output;
  }

  static int _luminance(img.Pixel pixel) =>
      (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b)
          .round()
          .clamp(0, 255)
          .toInt();
}

Uint8List _processEncodedImage(Map<String, Object> data) {
  final decoded = img.decodeImage(data['bytes']! as Uint8List);
  if (decoded == null) {
    throw const FormatException('The selected file is not a readable image.');
  }
  final enhanced = ImagePreprocessor.process(
    decoded,
    tileGridSize: data['tileGridSize']! as int,
    clipLimit: data['clipLimit']! as double,
  );
  return Uint8List.fromList(img.encodeJpg(enhanced, quality: 88));
}

Uint8List _processCameraFrame(Map<String, Object> data) {
  final format = data['format']! as String;
  final width = data['width']! as int;
  final height = data['height']! as int;
  final planes = data['planes']! as List<Uint8List>;
  final rowStrides = data['rowStrides']! as List<int>;
  final pixelStrides = data['pixelStrides']! as List<int>;
  final output = img.Image(width: width, height: height);

  if (format == 'yuv420') {
    if (planes.length < 3) {
      throw const FormatException('Camera returned incomplete YUV420 data.');
    }
    for (var y = 0; y < height; y++) {
      final yRow = y * rowStrides[0];
      final uvRowU = y ~/ 2 * rowStrides[1];
      final uvRowV = y ~/ 2 * rowStrides[2];
      for (var x = 0; x < width; x++) {
        final luminance = planes[0][yRow + x * pixelStrides[0]];
        final u = planes[1][uvRowU + x ~/ 2 * pixelStrides[1]] - 128;
        final v = planes[2][uvRowV + x ~/ 2 * pixelStrides[2]] - 128;
        final yValue = math.max(0, luminance - 16);
        final red = (298 * yValue + 409 * v + 128) >> 8;
        final green = (298 * yValue - 100 * u - 208 * v + 128) >> 8;
        final blue = (298 * yValue + 516 * u + 128) >> 8;
        output.setPixelRgb(
          x,
          y,
          red.clamp(0, 255),
          green.clamp(0, 255),
          blue.clamp(0, 255),
        );
      }
    }
  } else if (format == 'bgra8888' && planes.isNotEmpty) {
    final bytes = planes.first;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final offset = y * rowStrides.first + x * pixelStrides.first;
        output.setPixelRgb(
          x,
          y,
          bytes[offset + 2],
          bytes[offset + 1],
          bytes[offset],
        );
      }
    }
  } else {
    throw FormatException('Unsupported camera image format: $format.');
  }

  final rotationDegrees = data['rotationDegrees']! as int;
  final rotated = rotationDegrees == 0
      ? output
      : img.copyRotate(output, angle: rotationDegrees);
  final enhanced = ImagePreprocessor.process(
    rotated,
    tileGridSize: data['tileGridSize']! as int,
    clipLimit: data['clipLimit']! as double,
  );
  return Uint8List.fromList(img.encodeJpg(enhanced, quality: 88));
}
