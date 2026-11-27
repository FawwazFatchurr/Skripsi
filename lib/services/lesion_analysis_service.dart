import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../app/models.dart';
import 'image_preprocessor.dart';

class LesionAnalysisService {
  static const _modelAsset =
      'assets/models/ham10000_yolo11n_cls_float32.tflite';
  static const _labels = {
    'akiec': 'Actinic keratoses',
    'bcc': 'Basal cell carcinoma',
    'bkl': 'Benign keratosis-like lesions',
    'df': 'Dermatofibroma',
    'mel': 'Melanoma',
    'nv': 'Melanocytic nevi',
    'vasc': 'Vascular lesions',
  };
  Interpreter? _interpreter;

  Future<AnalysisRecord> analyzeFile(
    String path, {
    int tileGridSize = 8,
    double clipLimit = 2,
  }) async {
    final prediction = await _predict(
      await File(path).readAsBytes(),
      tileGridSize: tileGridSize,
      clipLimit: clipLimit,
    );
    return AnalysisRecord(
      date: DateTime.now(),
      finding: prediction.labelName,
      confidence: prediction.confidence * 100,
      asset: path,
    );
  }

  Future<AnalysisRecord> analyzeSample(
    DatasetSample sample, {
    int tileGridSize = 8,
    double clipLimit = 2,
  }) async {
    final data = await rootBundle.load(sample.asset);
    final prediction = await _predict(
      data.buffer.asUint8List(),
      tileGridSize: tileGridSize,
      clipLimit: clipLimit,
    );
    return AnalysisRecord(
      date: DateTime.now(),
      finding: prediction.labelName,
      confidence: prediction.confidence * 100,
      asset: sample.asset,
      datasetLabel: sample.labelName,
      imageId: sample.imageId,
      lesionId: sample.lesionId,
      age: sample.age,
      sex: sample.sex,
      localization: sample.localization,
    );
  }

  Future<LivePrediction> analyzeCameraFrame(
    CameraImage frame, {
    required int rotationDegrees,
    int tileGridSize = 8,
    double clipLimit = 2,
  }) async {
    final processedJpeg = await ImagePreprocessor.processCameraFrame({
      'format': frame.format.group.name,
      'width': frame.width,
      'height': frame.height,
      'planes': frame.planes
          .map((plane) => Uint8List.fromList(plane.bytes))
          .toList(growable: false),
      'rowStrides': frame.planes
          .map((plane) => plane.bytesPerRow)
          .toList(growable: false),
      'pixelStrides': frame.planes
          .map((plane) => plane.bytesPerPixel ?? 1)
          .toList(growable: false),
      'rotationDegrees': rotationDegrees,
      'tileGridSize': tileGridSize,
      'clipLimit': clipLimit,
    });
    final enhanced = img.decodeImage(processedJpeg);
    if (enhanced == null) {
      throw StateError('Could not decode the enhanced camera frame.');
    }
    final prediction = await _classify(enhanced);
    return LivePrediction(
      labelName: prediction.labelName,
      confidence: prediction.confidence,
      processedJpeg: processedJpeg,
      capturedAt: DateTime.now(),
    );
  }

  Future<_Prediction> _predict(
    Uint8List bytes, {
    required int tileGridSize,
    required double clipLimit,
  }) async {
    final processedJpeg = await ImagePreprocessor.processEncoded(
      bytes,
      tileGridSize: tileGridSize,
      clipLimit: clipLimit,
    );
    final enhanced = img.decodeImage(processedJpeg);
    if (enhanced == null) {
      throw StateError('Could not decode the enhanced image.');
    }
    return _classify(enhanced);
  }

  Future<_Prediction> _classify(img.Image image) async {
    final interpreter =
        _interpreter ??= await Interpreter.fromAsset(_modelAsset);
    final inputShape = interpreter.getInputTensor(0).shape;
    if (inputShape.length != 4 ||
        inputShape[0] != 1 ||
        inputShape[1] != 224 ||
        inputShape[2] != 224 ||
        inputShape[3] != 3) {
      throw StateError(
          'Expected YOLO11 TFLite input shape [1, 224, 224, 3], got $inputShape.');
    }
    if (interpreter.getInputTensor(0).type != TensorType.float32) {
      throw StateError('Expected a float32 YOLO11 TFLite model input.');
    }

    const inputSize = 224;
    final input = [
      List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = image.getPixel(x, y);
            return [
              pixel.r / 255,
              pixel.g / 255,
              pixel.b / 255,
            ];
          },
        ),
      ),
    ];
    final outputTensor = interpreter.getOutputTensor(0);
    final outputShape = outputTensor.shape;
    if (outputShape.length != 2 ||
        outputShape[0] != 1 ||
        outputShape[1] != _labels.length) {
      throw StateError(
          'Expected YOLO11 output shape [1, 7], got $outputShape.');
    }
    if (outputTensor.type != TensorType.float32) {
      throw StateError('Expected a float32 YOLO11 TFLite model output.');
    }
    final output = [List<double>.filled(_labels.length, 0)];
    interpreter.run(input, output);
    final values = output.single;
    if (values.any((value) => !value.isFinite)) {
      throw StateError('The YOLO11 model returned non-finite class scores.');
    }
    final total = values.fold<double>(0, (sum, value) => sum + value);
    final probabilities = values.every((value) => value >= 0 && value <= 1) &&
            (total - 1).abs() < 0.02
        ? values
        : _softmax(values);
    final bestScore = probabilities.reduce((a, b) => a > b ? a : b);
    final bestIndex = probabilities.indexOf(bestScore);
    final code = _labels.keys.elementAt(bestIndex);
    return _Prediction(_labels[code]!, probabilities[bestIndex]);
  }

  List<double> _softmax(List<double> values) {
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final exponentials =
        values.map((value) => math.exp(value - maxValue)).toList();
    final sum = exponentials.fold<double>(0, (total, value) => total + value);
    return exponentials.map((value) => value / sum).toList();
  }
}

class LivePrediction {
  const LivePrediction({
    required this.labelName,
    required this.confidence,
    required this.processedJpeg,
    required this.capturedAt,
  });

  final String labelName;
  final double confidence;
  final Uint8List processedJpeg;
  final DateTime capturedAt;
}

class _Prediction {
  const _Prediction(this.labelName, this.confidence);

  final String labelName;
  final double confidence;
}
