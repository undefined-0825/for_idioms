import '../models/board_state.dart';

class BoardAnalyzer {
  List<String> findCompletedWords(
    BoardState boardState,
    Set<String> dictionary,
  ) {
    final found = <String>{};

    for (int row = 0; row < 4; row++) {
      final start = row * 4;
      final rowTiles = boardState.tiles.sublist(start, start + 4);
      if (rowTiles.any((tile) => tile.isEmpty)) {
        continue;
      }
      final text = rowTiles.map((tile) => tile.char).join();
      if (dictionary.contains(text)) {
        found.add(text);
      }
    }

    for (int col = 0; col < 4; col++) {
      final colTiles = <String>[];
      bool hasEmpty = false;
      for (int row = 0; row < 4; row++) {
        final tile = boardState.tiles[(row * 4) + col];
        if (tile.isEmpty) {
          hasEmpty = true;
          break;
        }
        colTiles.add(tile.char);
      }
      if (hasEmpty) {
        continue;
      }
      final text = colTiles.join();
      if (dictionary.contains(text)) {
        found.add(text);
      }
    }

    return found.toList();
  }
}
