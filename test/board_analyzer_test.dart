import 'package:flutter_test/flutter_test.dart';
import 'package:for_idioms_app/features/game/domain/services/board_analyzer.dart';
import 'package:for_idioms_app/features/game/domain/services/puzzle_generator.dart';

void main() {
  test('完成形で3つの四字熟語を検出できる', () {
    final generator = PuzzleGenerator();
    final analyzer = BoardAnalyzer();

    final words = generator.pickWords();
    final solved = generator.buildSolvedBoard(words);
    final dictionary = words.map((w) => w.text).toSet();

    final found = analyzer.findCompletedWords(solved, dictionary);

    expect(found.length, 3);
    expect(found.toSet(), dictionary);
  });
}
