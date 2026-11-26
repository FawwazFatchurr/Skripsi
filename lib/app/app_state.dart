import 'package:flutter/material.dart';

import 'colors.dart';
import 'models.dart';
import 'strings.dart';

class AppState extends ChangeNotifier {
  bool _dark = true;
  bool _indonesian = false;
  int _tab = 0;
  final List<AnalysisRecord> _records = demoRecords();

  double contrast = 2.0; // 1.0 - 4.0
  int gridIndex = 1; // 0 Broad, 1 Standard, 2 Fine
  double sensitivity = 0.5; // 0 - 1
  bool autoEnhance = true;

  bool get dark => _dark;
  bool get indonesian => _indonesian;
  int get tab => _tab;
  List<AnalysisRecord> get records => List.unmodifiable(_records);

  void setDark(bool v) { _dark = v; notifyListeners(); }
  void setIndonesian(bool v) { _indonesian = v; notifyListeners(); }
  void goToTab(int i) { _tab = i; notifyListeners(); }
  void update(VoidCallback fn) { fn(); notifyListeners(); }

  void addRecord(AnalysisRecord r) { _records.insert(0, r); notifyListeners(); }
  void clearRecords() { _records.clear(); notifyListeners(); }

  /// TODO: convert records to metadata and upload to the supplementary cloud.
  /// Metadata includes the skin photo and analysis results (per the supervisor's idea).
  Future<void> uploadAsSupplementary() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppState get app => AppScope.of(this);
  AppColors get c => Theme.of(this).extension<AppColors>()!;
  String tr(String key) => translate(app.indonesian, key);
}
