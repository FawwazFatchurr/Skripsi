import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:skripsyit/app/app_state.dart';
import 'package:skripsyit/app/models.dart';
import 'package:skripsyit/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders the app dashboard', (tester) async {
    final state = await AppState.create();
    await tester.pumpWidget(SkripsyitApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Skin analysis, made simple.'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  test('saved records are restored from local preferences', () async {
    final state = await AppState.create();
    final record = AnalysisRecord(
      date: DateTime(2026, 11, 26, 10),
      finding: 'Melanoma',
      confidence: 83.4,
      asset: 'assets/images/ham10000_demo/sample.jpg',
      datasetLabel: 'Melanoma',
      imageId: 'ISIC_TEST',
      lesionId: 'HAM_TEST',
    );

    await state.addRecord(record);
    final restored = await AppState.create();

    expect(restored.records, hasLength(1));
    expect(restored.records.single.finding, 'Melanoma');
    expect(restored.records.single.confidence, 83.4);
    expect(restored.records.single.imageId, 'ISIC_TEST');

    state.dispose();
    restored.dispose();
  });

  test('HAM10000 demo manifest contains all seven labels', () async {
    final samples = await loadDatasetSamples();

    expect(samples, hasLength(10));
    expect(samples.map((sample) => sample.label).toSet(), {
      'akiec',
      'bcc',
      'bkl',
      'df',
      'mel',
      'nv',
      'vasc',
    });
  });
}
