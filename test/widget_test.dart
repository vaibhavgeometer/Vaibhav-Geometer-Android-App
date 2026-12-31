import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibhav_geometer_app/src/app.dart';
import 'package:vaibhav_geometer_app/src/model/calculator/sci_calculator.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';

void main() {
  group('CbtEvaluator', () {
    test('evaluates NAT exact, range, hyphen, and OR answers with 0.001 tolerance', () {
      expect(CbtEvaluator.evaluateNat('4.0', '4.0 to 4.0'), isTrue);
      expect(CbtEvaluator.evaluateNat('4.0005', '4.0'), isTrue);
      expect(CbtEvaluator.evaluateNat('4.01', '4.0'), isFalse);
      expect(CbtEvaluator.evaluateNat('31', '31 to 31 or 46 to 46'), isTrue);
      expect(CbtEvaluator.evaluateNat('46', '31 to 31 or 46 to 46'), isTrue);
      expect(CbtEvaluator.evaluateNat('38', '31 to 31 or 46 to 46'), isFalse);
      expect(CbtEvaluator.evaluateNat('1.5', '1.2 - 1.8'), isTrue);
      expect(CbtEvaluator.evaluateNat('', '1.5'), isFalse);
    });

    test('evaluates MSQ exact option set ignoring order', () {
      expect(CbtEvaluator.evaluateMsq(['C', 'A', 'D'], 'A;C;D'), isTrue);
      expect(CbtEvaluator.evaluateMsq(['A', 'C'], 'A;C;D'), isFalse);
      expect(CbtEvaluator.evaluateMsq([], 'A;C'), isFalse);
    });

    test('evaluates MCQ negative marking and MTA correctly', () {
      const mcq = ExamQuestion(
        id: 'JAM_2026_Q1',
        portal: ExamPortal.jam,
        year: 'JAM 2026',
        qNum: 1,
        type: 'MCQ',
        marks: 1,
        negativeMarks: 0.33,
        answerKey: 'D',
      );
      expect(CbtEvaluator.evaluateSingle(mcq, 'D').earnedMarks, 1);
      expect(CbtEvaluator.evaluateSingle(mcq, 'A').earnedMarks, -0.33);
      expect(CbtEvaluator.evaluateSingle(mcq, null).status, QuestionEvalStatus.unattempted);

      const mta = ExamQuestion(
        id: 'JAM_2026_Q2',
        portal: ExamPortal.jam,
        year: 'JAM 2026',
        qNum: 2,
        type: 'MCQ',
        marks: 2,
        negativeMarks: 0.67,
        answerKey: 'MTA',
      );
      expect(CbtEvaluator.evaluateSingle(mta, null).earnedMarks, 2);
      expect(CbtEvaluator.evaluateSingle(mta, null).status, QuestionEvalStatus.mta);
    });
  });

  group('SciCalculator', () {
    test('evaluates arithmetic, powers, factorial, and constants', () {
      expect(SciCalculator.evaluate('2+3*4'), 14);
      expect(SciCalculator.evaluate('2^3^2'), 512);
      expect(SciCalculator.evaluate('5!'), 120);
      expect(SciCalculator.evaluate('sqrt(16)+cbrt(27)'), 7);
      expect(SciCalculator.evaluate('2(3+4)'), 14);
    });

    test('handles trig DEG/RAD and logs', () {
      expect(SciCalculator.evaluate('sin(30)', useDegrees: true), closeTo(0.5, 1e-9));
      expect(SciCalculator.evaluate('cos(0)', useDegrees: false), closeTo(1.0, 1e-9));
      expect(SciCalculator.evaluate('log(1000)'), closeTo(3.0, 1e-9));
      expect(SciCalculator.evaluate('ln(e)'), closeTo(1.0, 1e-9));
      expect(() => SciCalculator.evaluate('1/0'), throwsFormatException);
    });
  });

  testWidgets('VaibhavGeometerApp renders home dashboard and tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VaibhavGeometerApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Vaibhav Geometer'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('IIT JAM'), findsOneWidget);
    expect(find.text('UNPG'), findsOneWidget);
    expect(find.text('Art'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(
      find.text('Math, Chess, Coding, Vibecoding, Badminton, Football, Philosophy'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('UNPG Sem VI (Active Portal)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('UNPG Sem VI (Active Portal)'), findsOneWidget);
  });
}
