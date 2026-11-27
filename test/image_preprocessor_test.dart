import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:skripsyit/services/image_preprocessor.dart';

void main() {
  test('median denoising removes an isolated bright pixel', () {
    final source = img.Image(width: 224, height: 224, numChannels: 3);
    img.fill(source, color: img.ColorRgb8(128, 128, 128));
    source.setPixelRgb(112, 112, 255, 255, 255);

    final processed = ImagePreprocessor.process(source);

    expect(
      processed.getPixel(112, 112).r,
      processed.getPixel(111, 112).r,
    );
  });

  test('CLAHE increases contrast between nearby gray values', () {
    final source = img.Image(width: 224, height: 224, numChannels: 3);
    img.fill(source, color: img.ColorRgb8(128, 128, 128));
    for (var y = 56; y < 84; y++) {
      for (var x = 58; x < 70; x++) {
        source.setPixelRgb(x, y, 120, 120, 120);
      }
      for (var x = 70; x < 82; x++) {
        source.setPixelRgb(x, y, 136, 136, 136);
      }
    }

    final processed = ImagePreprocessor.process(source);
    final lowerGray = processed.getPixel(63, 70).r;
    final higherGray = processed.getPixel(77, 70).r;

    expect(higherGray - lowerGray, greaterThan(16));
  });
}
