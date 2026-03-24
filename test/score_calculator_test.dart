import 'package:flutter_test/flutter_test.dart';
import 'package:for_idioms_app/features/game/domain/services/score_calculator.dart';

void main() {
  test('スコア計算が仕様どおり', () {
    final calc = ScoreCalculator();
    final score = calc.calculate(
      completedWordCount: 2,
      remainingSeconds: 12,
      missCount: 3,
    );

    expect(score, 197);
  });

  test('ランク判定が仕様どおり', () {
    final calc = ScoreCalculator();
    expect(calc.rankOf(350), '天才');
    expect(calc.rankOf(260), '上級者');
    expect(calc.rankOf(170), '普通');
    expect(calc.rankOf(100), '修行中');
  });
}
