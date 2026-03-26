import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/board_state.dart';
import '../../domain/models/four_char_word.dart';
import '../../domain/models/game_mode.dart';
import '../../domain/models/game_result.dart';
import '../../domain/services/board_analyzer.dart';
import '../../domain/services/puzzle_generator.dart';
import '../../domain/services/score_calculator.dart';

class GameController extends ChangeNotifier {
  GameController({
    required PuzzleGenerator puzzleGenerator,
    required BoardAnalyzer boardAnalyzer,
    required ScoreCalculator scoreCalculator,
  }) : _puzzleGenerator = puzzleGenerator,
       _boardAnalyzer = boardAnalyzer,
       _scoreCalculator = scoreCalculator;

  final PuzzleGenerator _puzzleGenerator;
  final BoardAnalyzer _boardAnalyzer;
  final ScoreCalculator _scoreCalculator;

  Timer? _timer;
  bool _isFinishing = false;

  void Function(GameResult result)? onGameFinished;

  List<FourCharWord> selectedWords = const [];
  BoardState? boardState;
  Set<String> completedWords = <String>{};
  int missCount = 0;
  int moveCount = 0;
  int remainingSeconds = 60;
  bool isRunning = false;
  GameMode mode = GameMode.timeAttack;

  void startGame({required GameMode mode}) {
    _timer?.cancel();
    _isFinishing = false;

    this.mode = mode;

    selectedWords = _puzzleGenerator.pickWords();
    boardState = _puzzleGenerator.generateBoard(selectedWords);
    completedWords = <String>{};
    missCount = 0;
    moveCount = 0;
    remainingSeconds = mode == GameMode.timeAttack ? 60 : 0;
    isRunning = true;

    if (mode == GameMode.timeAttack) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (remainingSeconds <= 0) {
          finishGame();
          return;
        }
        remainingSeconds -= 1;
        if (remainingSeconds <= 0) {
          finishGame();
          return;
        }
        notifyListeners();
      });
    }

    notifyListeners();
  }

  void onTileTapped(int index) {
    if (!isRunning || boardState == null) {
      return;
    }

    final emptyIndex = boardState!.emptyIndex;
    if (!_canMove(index, emptyIndex)) {
      missCount += 1;
      notifyListeners();
      return;
    }

    final nextTiles = List.of(boardState!.tiles);
    final temp = nextTiles[index];
    nextTiles[index] = nextTiles[emptyIndex];
    nextTiles[emptyIndex] = temp;
    boardState = BoardState(tiles: nextTiles);
    moveCount += 1;

    final foundWords = _boardAnalyzer.findCompletedWords(
      boardState!,
      selectedWords.map((word) => word.text).toSet(),
    );

    for (final word in foundWords) {
      completedWords.add(word);
    }

    if (completedWords.length >= 3) {
      finishGame();
      return;
    }

    notifyListeners();
  }

  bool _canMove(int index, int emptyIndex) {
    final row = index ~/ 4;
    final col = index % 4;
    final emptyRow = emptyIndex ~/ 4;
    final emptyCol = emptyIndex % 4;
    final rowDiff = (row - emptyRow).abs();
    final colDiff = (col - emptyCol).abs();
    return (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1);
  }

  void finishGame() {
    if (_isFinishing || !isRunning) {
      return;
    }
    _isFinishing = true;

    _timer?.cancel();
    isRunning = false;

    final score = _scoreCalculator.calculate(
      completedWordCount: completedWords.length,
      remainingSeconds: remainingSeconds,
      missCount: missCount,
    );

    final result = GameResult(
      completedWordCount: completedWords.length,
      missCount: missCount,
      moveCount: moveCount,
      remainingSeconds: remainingSeconds,
      score: score,
      rank: _scoreCalculator.rankOf(score),
      completedWords: completedWords.toList(),
    );

    notifyListeners();
    onGameFinished?.call(result);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
