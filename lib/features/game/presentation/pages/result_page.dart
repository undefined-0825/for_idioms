import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/models/game_result.dart';
import '../widgets/season_background.dart';
import 'game_page.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, required this.result});

  final GameResult result;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _busy = false;

  String get _shareText =>
      '四字熟語1分チャレンジで「${widget.result.rank}」でした！\n'
      '完成: ${widget.result.completedWordCount}/3\n'
      '残り: ${widget.result.remainingSeconds}秒\n'
      'ミス: ${widget.result.missCount}\n\n'
      '#四字熟語1分チャレンジ';

  Future<String> _captureToTempFile() async {
    final Uint8List? image = await _screenshotController.capture(
      delay: const Duration(milliseconds: 40),
      pixelRatio: 2,
    );
    if (image == null) {
      throw Exception('画像生成に失敗しました');
    }

    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}result_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(image, flush: true);
    return file.path;
  }

  Future<void> _shareToXStyle() async {
    setState(() => _busy = true);
    try {
      final imagePath = await _captureToTempFile();
      await SharePlus.instance.share(
        ShareParams(text: _shareText, files: [XFile(imagePath)]),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveImage() async {
    setState(() => _busy = true);
    try {
      final sourcePath = await _captureToTempFile();
      final docs = await getApplicationDocumentsDirectory();
      final targetPath =
          '${docs.path}${Platform.pathSeparator}for_idioms_result_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(sourcePath).copy(targetPath);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('画像を保存しました: $targetPath')));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('結果'),
        backgroundColor: const Color(0xEFFFFFFF),
      ),
      body: SafeArea(
        child: SeasonBackground(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Screenshot(
                  controller: _screenshotController,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xF7FFFFFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '結果',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.result.rank,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('完成: ${widget.result.completedWordCount} / 3'),
                        Text('残り: ${widget.result.remainingSeconds}秒'),
                        Text('ミス: ${widget.result.missCount}'),
                        Text('スコア: ${widget.result.score}'),
                        if (widget.result.completedWords.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            '完成語: ${widget.result.completedWords.join(' / ')}',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _shareToXStyle,
                    child: const Text('Xでシェア'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _busy ? null : _saveImage,
                    child: const Text('画像を保存'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => const GamePage(),
                              ),
                            );
                          },
                    child: const Text('もう一度'),
                  ),
                ),
                const Spacer(),
                Text(
                  _busy ? '処理中です...' : '共有文面は下記テンプレートです\n$_shareText',
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
