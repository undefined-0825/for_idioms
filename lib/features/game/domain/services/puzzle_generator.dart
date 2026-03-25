import 'dart:math';

import '../../data/dummy_chars.dart';
import '../../data/four_char_words.dart';
import '../models/board_state.dart';
import '../models/four_char_word.dart';
import '../models/tile_model.dart';

class PuzzleGenerator {
  PuzzleGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<FourCharWord> pickWords() {
    final easy = fourCharWords
        .where((word) => word.difficulty == 'easy')
        .toList();
    easy.shuffle(_random);

    final picked = <FourCharWord>[];
    picked.addAll(easy.take(3));

    if (picked.length < 3) {
      final rest =
          fourCharWords
              .where((word) => !picked.map((w) => w.text).contains(word.text))
              .toList()
            ..shuffle(_random);
      picked.addAll(rest.take(3 - picked.length));
    }

    return picked.take(3).toList();
  }

  List<String> pickDummyChars(List<FourCharWord> words) {
    final usedChars = words
        .map((word) => word.text.split(''))
        .expand((c) => c)
        .toSet();
    final available = dummyChars
        .where((char) => !usedChars.contains(char))
        .toList();
    available.shuffle(_random);

    if (available.length >= 3) {
      return available.take(3).toList();
    }

    final result = <String>[...available];
    final fallback = [...dummyChars]..shuffle(_random);
    for (final char in fallback) {
      if (result.length == 3) {
        break;
      }
      result.add(char);
    }
    return result.take(3).toList();
  }

  BoardState buildSolvedBoard(List<FourCharWord> words) {
    final dummies = pickDummyChars(words);
    final chars = <String>[
      ...words[0].text.split(''),
      ...words[1].text.split(''),
      ...words[2].text.split(''),
      ...dummies,
    ];

    final tiles = <TileModel>[];
    int id = 0;
    for (final char in chars) {
      tiles.add(TileModel(id: id++, char: char, isEmpty: false));
    }
    tiles.add(TileModel(id: id, char: '', isEmpty: true));

    return BoardState(tiles: tiles);
  }

  BoardState shuffleBoardByLegalMoves(
    BoardState solvedBoard, {
    int steps = 150,
  }) {
    final shuffledTiles = List<TileModel>.from(solvedBoard.tiles);
    int emptyIndex = shuffledTiles.indexWhere((tile) => tile.isEmpty);
    int? previousEmpty;

    for (int i = 0; i < steps; i++) {
      final candidates = _adjacentIndexes(
        emptyIndex,
      ).where((index) => index != previousEmpty).toList();
      final moveFrom =
          (candidates.isNotEmpty
          ? candidates
          : _adjacentIndexes(emptyIndex))[_random.nextInt(
            candidates.isNotEmpty
                ? candidates.length
                : _adjacentIndexes(emptyIndex).length,
          )];

      final temp = shuffledTiles[moveFrom];
      shuffledTiles[moveFrom] = shuffledTiles[emptyIndex];
      shuffledTiles[emptyIndex] = temp;

      previousEmpty = emptyIndex;
      emptyIndex = moveFrom;
    }

    if (_isSolved(shuffledTiles, solvedBoard.tiles)) {
      final neighbors = _adjacentIndexes(emptyIndex);
      final moveFrom = neighbors[_random.nextInt(neighbors.length)];
      final temp = shuffledTiles[moveFrom];
      shuffledTiles[moveFrom] = shuffledTiles[emptyIndex];
      shuffledTiles[emptyIndex] = temp;
    }

    return BoardState(tiles: shuffledTiles);
  }

  BoardState generateBoard(List<FourCharWord> words) {
    final solved = buildSolvedBoard(words);
    return shuffleBoardByLegalMoves(solved);
  }

  List<int> _adjacentIndexes(int index) {
    final row = index ~/ 4;
    final col = index % 4;
    final result = <int>[];

    if (row > 0) {
      result.add(index - 4);
    }
    if (row < 3) {
      result.add(index + 4);
    }
    if (col > 0) {
      result.add(index - 1);
    }
    if (col < 3) {
      result.add(index + 1);
    }

    return result;
  }

  bool _isSolved(List<TileModel> tiles, List<TileModel> solvedTiles) {
    if (tiles.length != solvedTiles.length) {
      return false;
    }
    for (int i = 0; i < tiles.length; i++) {
      if (tiles[i].id != solvedTiles[i].id) {
        return false;
      }
    }
    return true;
  }
}
