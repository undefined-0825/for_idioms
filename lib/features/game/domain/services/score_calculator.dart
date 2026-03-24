class ScoreCalculator {
  int calculate({
    required int completedWordCount,
    required int remainingSeconds,
    required int missCount,
  }) {
    return (completedWordCount * 100) + remainingSeconds - (missCount * 5);
  }

  String rankOf(int score) {
    if (score >= 320) {
      return '天才';
    }
    if (score >= 240) {
      return '上級者';
    }
    if (score >= 160) {
      return '普通';
    }
    return '修行中';
  }
}
