import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/game_mode.dart';
import '../../domain/services/board_analyzer.dart';
import '../../domain/services/puzzle_generator.dart';
import '../../domain/services/score_calculator.dart';
import '../controllers/game_controller.dart';
import '../widgets/board_widget.dart';
import '../widgets/completed_words_widget.dart';
import '../widgets/season_background.dart';
import 'result_page.dart';

class GamePage extends StatefulWidget {
  const GamePage({
    super.key,
    required this.mode,
  });

  final GameMode mode;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      puzzleGenerator: PuzzleGenerator(),
      boardAnalyzer: BoardAnalyzer(),
      scoreCalculator: ScoreCalculator(),
    );
    _controller.onGameFinished = (result) {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultPage(
            result: result,
            mode: _controller.mode,
          ),
        ),
      );
    };
    _controller.startGame(mode: widget.mode);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _confirmExit() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('ゲームを終了しますか？'),
            content: const Text('現在のプレイ結果は保存されません。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('続ける'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('終了してホームへ'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          return;
        }
        final navigator = Navigator.of(context);
        final shouldPop = await _confirmExit();
        if (shouldPop && mounted) {
          navigator.pop();
        }
      },
      child: ChangeNotifierProvider<GameController>.value(
        value: _controller,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('ゲーム'),
            backgroundColor: const Color(0xEFFFFFFF),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final shouldPop = await _confirmExit();
                if (shouldPop && mounted) {
                  navigator.pop();
                }
              },
            ),
          ),
          body: Consumer<GameController>(
            builder: (context, controller, _) {
              final board = controller.boardState;
              if (board == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return SafeArea(
                child: SeasonBackground(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xBFFFFFFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (controller.mode == GameMode.timeAttack)
                                Text(
                                  '残り ${controller.remainingSeconds}秒',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: controller.remainingSeconds <= 10
                                        ? const Color(0xFFFF6B6B)
                                        : const Color(0xFF111111),
                                  ),
                                )
                              else
                                const Text(
                                  '時間無制限',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF111111),
                                  ),
                                ),
                              Text(
                                'ミス ${controller.missCount}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF333333),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        BoardWidget(
                          boardState: board,
                          onTileTap: controller.onTileTapped,
                        ),
                        const SizedBox(height: 16),
                        CompletedWordsWidget(
                          words: controller.completedWords.toList(),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => controller.startGame(
                              mode: controller.mode,
                            ),
                            child: const Text('リセット'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
