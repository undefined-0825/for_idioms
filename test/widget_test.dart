import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:for_idioms_app/features/game/domain/models/game_mode.dart';
import 'package:for_idioms_app/features/game/domain/models/game_result.dart';
import 'package:for_idioms_app/features/game/presentation/pages/result_page.dart';
import 'package:for_idioms_app/main.dart';

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(1080, 1920);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('Home画面の主要要素が表示される', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const FourIdiomsApp());

    expect(find.text('四字熟語1分チャレンジ'), findsOneWidget);
    expect(find.text('タイムアタック（1分）'), findsOneWidget);
    expect(find.text('リラックス（時間無制限）'), findsOneWidget);
    expect(find.textContaining('1プレイ60秒'), findsOneWidget);
  });

  testWidgets('Homeから開始するとGame画面へ遷移する', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const FourIdiomsApp());

    await tester.tap(find.text('タイムアタック（1分）'));
    await tester.pumpAndSettle();

    expect(find.text('ゲーム'), findsOneWidget);
    expect(find.textContaining('残り '), findsOneWidget);
    expect(find.text('完成した四字熟語'), findsOneWidget);
    expect(find.text('リセット'), findsOneWidget);
  });

  testWidgets('Game画面の戻るで確認ダイアログが表示される', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(const FourIdiomsApp());
    await tester.tap(find.text('タイムアタック（1分）'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('ゲームを終了しますか？'), findsOneWidget);
    expect(find.text('現在のプレイ結果は保存されません。'), findsOneWidget);
    expect(find.text('続ける'), findsOneWidget);
    expect(find.text('終了してホームへ'), findsOneWidget);
  });

  testWidgets('Result画面の主要情報と操作ボタンが表示される', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    const result = GameResult(
      completedWordCount: 2,
      missCount: 1,
      moveCount: 12,
      remainingSeconds: 34,
      score: 229,
      rank: '普通',
      completedWords: ['一石二鳥', '異口同音'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ResultPage(
          result: result,
          mode: GameMode.timeAttack,
        ),
      ),
    );

    expect(find.text('結果'), findsAtLeastNWidgets(1));
    expect(find.text('普通'), findsOneWidget);
    expect(find.text('完成: 2 / 3'), findsOneWidget);
    expect(find.text('残り: 34秒'), findsOneWidget);
    expect(find.text('ミス: 1'), findsOneWidget);
    expect(find.text('スコア: 229'), findsOneWidget);
    expect(find.text('Xでシェア'), findsOneWidget);
    expect(find.text('画像を保存'), findsOneWidget);
    expect(find.text('もう一度'), findsOneWidget);
    expect(find.textContaining('#四字熟語1分チャレンジ'), findsOneWidget);
  });

  testWidgets('Result画面のもう一度でGame画面へ遷移する', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    const result = GameResult(
      completedWordCount: 3,
      missCount: 0,
      moveCount: 8,
      remainingSeconds: 41,
      score: 341,
      rank: '天才',
      completedWords: ['一石二鳥', '異口同音', '以心伝心'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ResultPage(
          result: result,
          mode: GameMode.timeAttack,
        ),
      ),
    );

    await tester.tap(find.text('もう一度'));
    await tester.pumpAndSettle();

    expect(find.text('ゲーム'), findsOneWidget);
    expect(find.text('リセット'), findsOneWidget);
  });
}
