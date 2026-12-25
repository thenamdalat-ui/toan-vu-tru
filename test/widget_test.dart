import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:toan_vu_tru/main.dart';
import 'package:toan_vu_tru/models/math_models.dart';
import 'package:toan_vu_tru/services/progress_service.dart';
import 'package:toan_vu_tru/services/question_generator.dart';

void main() {
  group('QuestionGenerator', () {
    final gen = QuestionGenerator(random: Random(12345));

    test('generates valid sessions for every topic and mixed mode', () {
      for (final topic in TopicType.values) {
        final expectedCount = metaForTopic(topic).questionCount;
        final session = gen.generateSession(topic);
        expect(session.length, expectedCount, reason: 'topic=$topic');

        for (final q in session) {
          final choiceIds = q.choices.map((c) => c.id).toSet();
          expect(
            choiceIds.length,
            q.choices.length,
            reason: 'duplicate choices in ${q.kind}',
          );
          expect(
            choiceIds.contains(q.correctChoiceId),
            isTrue,
            reason: 'missing correct choice in ${q.kind}',
          );
        }
      }
    });

    test('keeps arithmetic and word problems strictly within 0..10', () {
      for (var run = 0; run < 20; run++) {
        final arithmetic = gen.generateSession(TopicType.arithmetic);
        for (final q in arithmetic) {
          final a = q.leftCount!;
          final b = q.rightCount!;
          if (q.operatorSymbol == '+') {
            expect(a + b, lessThanOrEqualTo(10));
            expect(a + b, greaterThanOrEqualTo(0));
            if (q.kind == QuestionKind.arithmetic) {
              expect(q.correctChoiceId, '${a + b}');
            } else {
              expect(q.correctChoiceId, '$b');
            }
          } else {
            expect(a, lessThanOrEqualTo(10));
            expect(a - b, greaterThanOrEqualTo(0));
            expect(q.correctChoiceId, '${a - b}');
          }
        }

        final words = gen.generateSession(TopicType.wordProblem);
        for (final q in words) {
          final a = q.leftCount!;
          final b = q.rightCount!;
          final ans = q.operatorSymbol == '+' ? a + b : a - b;
          expect(ans, inInclusiveRange(0, 10));
          expect(q.correctChoiceId, '$ans');
        }
      }
    });

    test('generates valid exact-hour clock questions (1..12)', () {
      final clocks = gen.generateSession(TopicType.clock, count: 16);
      for (final q in clocks) {
        expect(q.clockHour, inInclusiveRange(1, 12));
        expect(q.correctChoiceId, '${q.clockHour}');
        if (q.kind == QuestionKind.pickClock) {
          for (final c in q.choices) {
            expect(c.clockHour, inInclusiveRange(1, 12));
          }
        }
      }
    });
  });

  testWidgets('HomeScreen renders all 5 planet topics and opens quiz', (tester) async {
    final progress = ProgressService();
    await tester.pumpWidget(ToanVuTruApp(progress: progress));
    await tester.pump();

    expect(find.text('Toán Vũ Trụ'), findsOneWidget);
    expect(find.text('Phiêu lưu hỗn hợp'), findsOneWidget);
    expect(find.text('Đếm & So sánh'), findsOneWidget);
    expect(find.text('Cộng & Trừ ≤ 10'), findsOneWidget);
    expect(find.text('Hình học vui'), findsOneWidget);
    expect(find.text('Xem đồng hồ'), findsOneWidget);
    expect(find.text('Toán đố vũ trụ'), findsOneWidget);

    await tester.tap(find.text('Đếm & So sánh'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Câu 1 / 8'), findsOneWidget);
  });
}
