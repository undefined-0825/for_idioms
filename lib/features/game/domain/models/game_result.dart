class GameResult {
  const GameResult({
    required this.completedWordCount,
    required this.missCount,
    required this.moveCount,
    required this.remainingSeconds,
    required this.score,
    required this.rank,
    required this.completedWords,
  });

  final int completedWordCount;
  final int missCount;
  final int moveCount;
  final int remainingSeconds;
  final int score;
  final String rank;
  final List<String> completedWords;
}
