import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AnalysisRecord {
  const AnalysisRecord({
    required this.date,
    required this.finding,
    required this.confidence,
    required this.asset,
    this.datasetLabel,
    this.imageId,
    this.lesionId,
    this.age,
    this.sex,
    this.localization,
  });

  final DateTime date;
  final String finding;
  final double confidence;
  final String asset;
  final String? datasetLabel;
  final String? imageId;
  final String? lesionId;
  final String? age;
  final String? sex;
  final String? localization;

  bool get isDatasetSample => imageId != null;

  Map<String, Object?> toJson() => {
        'date': date.toIso8601String(),
        'finding': finding,
        'confidence': confidence,
        'asset': asset,
        'datasetLabel': datasetLabel,
        'imageId': imageId,
        'lesionId': lesionId,
        'age': age,
        'sex': sex,
        'localization': localization,
      };

  factory AnalysisRecord.fromJson(Map<String, Object?> json) => AnalysisRecord(
        date: DateTime.parse(json['date']! as String),
        finding: json['finding']! as String,
        confidence: (json['confidence']! as num).toDouble(),
        asset: json['asset']! as String,
        datasetLabel: json['datasetLabel'] as String?,
        imageId: json['imageId'] as String?,
        lesionId: json['lesionId'] as String?,
        age: json['age'] as String?,
        sex: json['sex'] as String?,
        localization: json['localization'] as String?,
      );

  factory AnalysisRecord.fromJsonString(String value) =>
      AnalysisRecord.fromJson(jsonDecode(value) as Map<String, Object?>);

  AnalysisRecord withAsset(String path) => AnalysisRecord(
        date: date,
        finding: finding,
        confidence: confidence,
        asset: path,
        datasetLabel: datasetLabel,
        imageId: imageId,
        lesionId: lesionId,
        age: age,
        sex: sex,
        localization: localization,
      );
}

class DatasetSample {
  const DatasetSample({
    required this.imageId,
    required this.lesionId,
    required this.label,
    required this.labelName,
    required this.asset,
    this.age,
    this.sex,
    this.localization,
  });

  final String imageId;
  final String lesionId;
  final String label;
  final String labelName;
  final String asset;
  final String? age;
  final String? sex;
  final String? localization;

  factory DatasetSample.fromJson(Map<String, Object?> json) => DatasetSample(
        imageId: json['imageId']! as String,
        lesionId: json['lesionId']! as String,
        label: json['label']! as String,
        labelName: json['labelName']! as String,
        asset: json['asset']! as String,
        age: json['age'] as String?,
        sex: json['sex'] as String?,
        localization: json['localization'] as String?,
      );
}

Future<List<DatasetSample>> loadDatasetSamples() async {
  final encoded = await rootBundle.loadString('assets/data/ham10000_demo.json');
  final values = jsonDecode(encoded) as List<Object?>;
  return values
      .map((value) => DatasetSample.fromJson(value! as Map<String, Object?>))
      .toList(growable: false);
}

ImageProvider<Object> imageProviderFor(String path) {
  if (path.startsWith('assets/')) {
    return AssetImage(path);
  }
  return FileImage(File(path));
}

String formatRecordDate(DateTime date, bool indonesian) {
  final months = indonesian
      ? const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des'
        ]
      : const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
  String two(int value) => value.toString().padLeft(2, '0');
  final month = months[date.month - 1];
  return '${two(date.day)} $month ${date.year} · ${two(date.hour)}:${two(date.minute)}';
}
