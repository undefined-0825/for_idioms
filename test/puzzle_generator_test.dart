import 'package:flutter_test/flutter_test.dart';
import 'package:for_idioms_app/features/game/domain/services/puzzle_generator.dart';

void main() {
  test('pickWordsは重複なしで3件選ぶ', () {
    final generator = PuzzleGenerator();
    final words = generator.pickWords();

    expect(words.length, 3);
    expect(words.map((e) => e.text).toSet().length, 3);
  });

  test('generateBoardは16マスで空白1つ', () {
    final generator = PuzzleGenerator();
    final words = generator.pickWords();
    final board = generator.generateBoard(words);

    expect(board.tiles.length, 16);
    expect(board.tiles.where((t) => t.isEmpty).length, 1);
  });
}
