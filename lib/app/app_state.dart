import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'colors.dart';
import 'models.dart';
import 'strings.dart';

class AppState extends ChangeNotifier {
  AppState._(this._preferences);

  static const _recordsKey = 'analysis_records_v1';
  final SharedPreferences _preferences;
  bool _dark = true;
  bool _indonesian = false;
  int _tab = 0;
  final List<AnalysisRecord> _records = [];

  double contrast = 2.0; // 1.0 - 4.0
  int gridIndex = 1; // 0 Broad, 1 Standard, 2 Fine
  double sensitivity = 0.5; // 0 - 1

  static Future<AppState> create() async {
    final preferences = await SharedPreferences.getInstance();
    final state = AppState._(preferences);
    final encoded = preferences.getString(_recordsKey);
    if (encoded != null) {
      final values = jsonDecode(encoded) as List<Object?>;
      state._records.addAll(values.map(
        (value) => AnalysisRecord.fromJson(value! as Map<String, Object?>),
      ));
    }
    return state;
  }

  bool get dark => _dark;
  bool get indonesian => _indonesian;
  int get tab => _tab;
  List<AnalysisRecord> get records => List.unmodifiable(_records);

  void setDark(bool value) {
    _dark = value;
    notifyListeners();
  }

  void setIndonesian(bool value) {
    _indonesian = value;
    notifyListeners();
  }

  void goToTab(int index) {
    _tab = index;
    notifyListeners();
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  Future<void> addRecord(AnalysisRecord record) async {
    var savedRecord = record;
    if (!record.asset.startsWith('assets/')) {
      final documents = await getApplicationDocumentsDirectory();
      final photoDirectory = Directory(
          '${documents.path}${Platform.pathSeparator}analysis_photos');
      await photoDirectory.create(recursive: true);
      final source = File(record.asset);
      final destination = File(
        '${photoDirectory.path}${Platform.pathSeparator}${record.date.microsecondsSinceEpoch}.jpg',
      );
      await source.copy(destination.path);
      savedRecord = record.withAsset(destination.path);
    }
    final updated = [savedRecord, ..._records];
    await _persist(updated);
    _records
      ..clear()
      ..addAll(updated);
    notifyListeners();
  }

  Future<void> clearRecords() async {
    final photos = _records
        .where((record) => !record.asset.startsWith('assets/'))
        .map((record) => File(record.asset));
    for (final photo in photos) {
      if (await photo.exists()) {
        await photo.delete();
      }
    }
    await _persist(const []);
    _records.clear();
    notifyListeners();
  }

  Future<void> _persist(List<AnalysisRecord> records) async {
    final success = await _preferences.setString(
      _recordsKey,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
    if (!success) {
      throw StateError('Failed to save analysis history on this device.');
    }
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppState get app => AppScope.of(this);
  AppColors get c => Theme.of(this).extension<AppColors>()!;
  String tr(String key) => translate(app.indonesian, key);
}
