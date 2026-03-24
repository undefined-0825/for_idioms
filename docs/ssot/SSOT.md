# SSOT: 四字熟語1分チャレンジ 実装仕様 v1

## 0. 文書目的

本書は **「四字熟語1分チャレンジ」** の実装用SSOTである。  
目的は、Copilot あるいはAI支援付き実装環境で、**この文書だけを起点に最短でMVPを実装できること** とする。

---

## 1. プロダクト概要

### 1.1 アプリ名
**四字熟語1分チャレンジ**

### 1.2 目的
- 無料で配布し、認知を獲得する
- 起動後すぐに遊べる、短時間で完結するカジュアルパズルを提供する
- プレイ結果をSNSで共有したくなる導線を設計する

### 1.3 コア価値
- **10秒以内にルールが理解できる**
- **1プレイ60秒以内**
- **タップのみで遊べる**
- **結果を共有したくなる**
- **日本語ネイティブが直感的に楽しめる**

### 1.4 非目的
- 初期段階での収益化
- アカウント機能
- 複雑なソーシャル要素
- 大量のアニメーション演出
- 高度なランキングサーバー

---

## 2. 開発方針

### 2.1 技術スタック
- **Flutter**
- **Dart**
- 状態管理: まずは `ChangeNotifier` もしくは `ValueNotifier` ベースでよい
- 対象OS: **Android先行**
- iOSは後追い対応
- 2Dゲームエンジン（Flameなど）は **初期MVPでは不使用**

### 2.2 実装ポリシー
- 複雑な仕組みを避け、UIとロジックを分離する
- 初期リリースはオフライン完結
- 依存ライブラリは必要最小限
- データはアプリ内固定同梱でよい
- 将来拡張を見据え、問題生成ロジックと表示ロジックは分離する

---

## 3. ゲーム概要

### 3.1 ゲームジャンル
- 四字熟語テーマのスライドパズル
- 4x4盤面
- 1マス空白
- 15パズル系のルール

### 3.2 1プレイの基本ループ
1. ゲーム開始
2. ランダムに生成された盤面を表示
3. プレイヤーがタイルをスライド
4. 四字熟語が完成するとカウント
5. 60秒経過または盤面クリアで結果表示
6. 結果を共有できる

### 3.3 コアループ
- **考える**
- **動かす**
- **揃う**
- **気持ちよく結果が見える**
- **共有したくなる**

---

## 4. ルール定義

### 4.1 盤面サイズ
- **4x4固定**
- 合計16マス
- うち **15マスは文字タイル**
- **1マスは空白**

### 4.2 タイル内容
初期MVPでは以下の構成とする。

- **4つの四字熟語 = 16文字** では空白が置けないため不可
- よって **3つの四字熟語 = 12文字**
- 残りは **ダミー文字3文字**
- 空白1マス
- 合計16マス

#### 構成
- 四字熟語A: 4文字
- 四字熟語B: 4文字
- 四字熟語C: 4文字
- ダミー文字: 3文字
- 空白: 1マス

合計:
- 12 + 3 + 1 = 16

### 4.3 プレイヤーの操作
- 空白マスに隣接する上下左右のタイルのみ移動可能
- タップで移動
- スワイプは初期MVPでは任意。未実装でもよい

### 4.4 完成判定
以下を満たしたとき、四字熟語完成とみなす。

- 盤面の **任意の連続4マス** が
  - 横方向、または
  - 縦方向
- かつ、登録済み四字熟語の文字列と完全一致する

### 4.5 同一プレイ中の重複カウント
- 同じ四字熟語を同じ盤面状態で何度も加点しない
- 一度完成として認識した四字熟語は、そのプレイ中は **completedWords** に保持する
- 盤面上から崩れても、再完成で再加点しない

### 4.6 終了条件
以下のいずれか:
- 制限時間60秒到達
- 全対象四字熟語（3個）を完成
- 手動リタイア（任意、初期MVPでは不要）

---

## 5. ランダム生成仕様（重要）

### 5.1 目的
毎回同じ問題ではなく、**ランダムで四字熟語を生成して遊べる** ようにする。

### 5.2 問題生成の考え方
1プレイごとに以下を行う。

1. 四字熟語辞書からランダムに3件選択
2. 各四字熟語を4文字に分解
3. ダミー文字を3文字選ぶ
4. 盤面用タイル配列を作る
5. 完成形の基準盤面を生成する
6. 空白を追加する
7. 可解状態を保つ形でシャッフルする

### 5.3 四字熟語辞書の条件
- 4文字固定
- 一般的で認知しやすいものを優先
- 難読・専門語・古典寄りすぎる語は避ける
- 初期MVPでは 50〜100語程度あれば十分

### 5.4 四字熟語辞書データ構造
```dart
class FourCharWord {
  final String text;        // 例: "一石二鳥"
  final String reading;     // 例: "いっせきにちょう"
  final String meaning;     // 例: "一つの行動で二つの利益を得ること"
  final String difficulty;  // "easy" | "normal" | "hard"
}
```

### 5.5 初期選定ルール
- `difficulty == easy` を優先してランダム抽選
- 重複なしで3件取得
- 同じ漢字が多すぎる組み合わせは避けてもよいが、MVPでは未対応可

### 5.6 ダミー文字の生成ルール
ダミー文字は以下の優先順で生成する。

1. 選ばれた四字熟語に含まれない漢字から選ぶ
2. 難度が高くない一般的な漢字を使う
3. 見た目が紛らわしすぎる漢字は避ける

#### 推奨ダミー候補例
```dart
const dummyChars = [
  '花', '空', '山', '川', '天', '雨', '音', '光', '心', '風',
  '白', '青', '赤', '木', '石', '王', '円', '玉', '文', '早',
];
```

### 5.7 完成形盤面の定義
完成形盤面は、四字熟語3件を最初から完成状態で埋めた盤面である。  
初期MVPでは以下の形式とする。

#### 完成形例
- 1行目: 四字熟語A
- 2行目: 四字熟語B
- 3行目: 四字熟語C
- 4行目: ダミー3文字 + 空白

例:
```text
一 石 二 鳥
異 口 同 音
以 心 伝 心
花 空 山 □
```

### 5.8 シャッフル方式
完成形から、**空白と隣接タイルの合法移動** を多数回適用してシャッフルする。

#### 理由
- 15パズル系で確実に可解状態を作れる
- パリティ計算を直接実装しなくても安全

#### 推奨回数
- 100〜300回
- 直前の逆戻りだけは避ける

### 5.9 シャッフル制約
- 完成状態のまま開始しない
- 完成済み四字熟語が0〜1個程度に崩れている開始状態が望ましい
- シャッフル後に最低10手以上は必要そうな状態を目安とする
- 厳密な最短手数計算はMVPでは不要

---

## 6. スコア仕様

### 6.1 記録する値
- 完成四字熟語数
- ミス回数
- 経過時間
- 残り時間
- 総移動回数

### 6.2 ミスの定義
初期MVPでは以下をミスとする。

- **完成に寄与しない移動** をミスとはしない
- **移動不能タップ** が発生したらミス +1

理由:
- ユーザーに厳しすぎないため
- 実装が単純なため

### 6.3 スコア計算式
```text
score =
  (completedWordCount * 100)
  + remainingSeconds
  - (missCount * 5)
```

### 6.4 ランク判定
```text
score >= 320 -> 天才
score >= 240 -> 上級者
score >= 160 -> 普通
それ未満      -> 修行中
```

### 6.5 表示優先度
結果画面では以下の順に目立たせる。

1. ランク
2. 完成数
3. 残り時間
4. ミス回数
5. スコア

---

## 7. 画面仕様

## 7.1 画面一覧
- Splash（任意、初期MVPでは省略可）
- Home
- Game
- Result

### 7.2 Home画面
#### 目的
- すぐ遊べる印象を与える
- 余計な設定を置かない

#### 必須要素
- タイトル
- 「はじめる」ボタン
- ルール説明1〜2行
- 過剰な説明は禁止

#### 表示例
```text
四字熟語1分チャレンジ

漢字を動かして四字熟語をそろえよう
1プレイ60秒 / タップだけで遊べる

[はじめる]
```

### 7.3 Game画面
#### 必須要素
- 残り時間表示
- 4x4盤面
- 完成した四字熟語一覧
- リセットボタン
- 終了時の自動遷移

#### レイアウト指針
- 上部: タイマー
- 中央: 盤面
- 下部: 完成一覧
- 最下部: 小さめの補助ボタン

#### UI制約
- 文字は読みやすく大きめ
- 盤面の1マスは正方形
- 漢字は中央揃え
- 空白マスは枠のみ、または薄い背景

### 7.4 Result画面
#### 目的
- 結果を一目で理解させる
- シェア導線を最大化する

#### 必須要素
- ランク
- 完成数
- 残り時間 or タイム
- ミス回数
- シェアボタン
- もう一度ボタン

#### 表示例
```text
結果

上級者
完成: 2 / 3
残り: 12秒
ミス: 3
スコア: 209

[Xでシェア]
[画像を保存]
[もう一度]
```

---

## 8. UX仕様

### 8.1 最重要UX要件
- 起動後すぐ遊べる
- 迷わせない
- 短時間で結果が出る
- 共有導線が自然

### 8.2 チュートリアル
- 初期MVPでは不要
- Home画面の1〜2行説明のみ

### 8.3 難易度
- 初期は easy 四字熟語中心
- ダミー文字は混乱しすぎないものにする
- 詰み状態は発生しない

### 8.4 演出
- 四字熟語完成時に軽いハイライト
- 過剰なエフェクトは不要
- 60秒以内のテンポを阻害しない

---

## 9. SNS共有仕様

### 9.1 目的
- アプリの認知拡大
- プレイヤーが自然に結果を見せたくなる導線づくり

### 9.2 共有方式
初期MVPでは以下のいずれか、または両方:
- テキスト共有
- 結果画像の保存／共有

### 9.3 共有テキストテンプレート
```text
四字熟語1分チャレンジで「{rank}」でした！
完成: {completedWordCount}/3
残り: {remainingSeconds}秒
ミス: {missCount}

#四字熟語1分チャレンジ
```

### 9.4 結果画像仕様
- サイズ: 1080x1080
- 正方形
- 背景は落ち着いた和風または明るいカジュアル系
- 文字情報を中央寄せ
- 小さく盤面のスナップショットを載せてもよい

### 9.5 シェア優先順位
1. X共有
2. 画像保存
3. テキストコピー

---

## 10. データモデル

## 10.1 ドメインモデル
```dart
class FourCharWord {
  final String text;
  final String reading;
  final String meaning;
  final String difficulty;
}

class TileModel {
  final int id;
  final String char;
  final bool isEmpty;
}

class GameResult {
  final int completedWordCount;
  final int missCount;
  final int moveCount;
  final int remainingSeconds;
  final int score;
  final String rank;
  final List<String> completedWords;
}
```

## 10.2 盤面モデル
```dart
class BoardState {
  final List<TileModel> tiles; // length 16
  final int emptyIndex;
}
```

---

## 11. ディレクトリ構成案

```text
lib/
  main.dart
  app.dart

  core/
    constants/
      app_constants.dart
    utils/
      random_util.dart

  features/
    game/
      data/
        four_char_words.dart
        dummy_chars.dart
      domain/
        models/
          four_char_word.dart
          tile_model.dart
          board_state.dart
          game_result.dart
        services/
          puzzle_generator.dart
          board_analyzer.dart
          score_calculator.dart
      presentation/
        controllers/
          game_controller.dart
        pages/
          home_page.dart
          game_page.dart
          result_page.dart
        widgets/
          board_widget.dart
          tile_widget.dart
          timer_widget.dart
          completed_words_widget.dart
```

---

## 12. 実装責務分離

### 12.1 puzzle_generator.dart
責務:
- 四字熟語3件選択
- ダミー文字3件選択
- 完成形盤面作成
- 合法手シャッフル
- 初期盤面生成

### 12.2 board_analyzer.dart
責務:
- 横方向4連続チェック
- 縦方向4連続チェック
- 完成四字熟語抽出

### 12.3 score_calculator.dart
責務:
- スコア計算
- ランク判定

### 12.4 game_controller.dart
責務:
- タイマー管理
- 入力処理
- 盤面更新
- 完成判定
- 結果生成
- UI通知

---

## 13. アルゴリズム仕様

## 13.1 四字熟語選択アルゴリズム
```text
入力: 全四字熟語辞書
出力: プレイ用3件

1. difficulty=easy を抽出
2. シャッフル
3. 先頭から重複なしで3件取得
4. 不足時のみ normal を補完
```

## 13.2 ダミー文字選択アルゴリズム
```text
入力: 選ばれた3語の全漢字集合
出力: ダミー3文字

1. dummyChars から、使用済み漢字を除外
2. シャッフル
3. 先頭3件を採用
```

## 13.3 完成形盤面生成
```text
row0 = wordA の4文字
row1 = wordB の4文字
row2 = wordC の4文字
row3 = dummy1, dummy2, dummy3, empty
```

## 13.4 シャッフルアルゴリズム
```text
currentBoard = solvedBoard
repeat 150 times:
  empty の隣接位置一覧を取得
  ただし直前の位置に戻す候補は可能なら除外
  ランダムに1つ選ぶ
  empty と swap
```

## 13.5 完成判定アルゴリズム
### 横チェック
- 各行の4文字を文字列連結
- 辞書に一致するか判定

### 縦チェック
- 各列の4文字を文字列連結
- 辞書に一致するか判定

### 判定結果
- 現在盤面で成立している四字熟語一覧を返す
- `completedWords` に未登録のものだけ新規完了扱い

---

## 14. 疑似コード

## 14.1 初期ゲーム開始
```dart
void startGame() {
  selectedWords = puzzleGenerator.pickWords();
  boardState = puzzleGenerator.generateBoard(selectedWords);
  completedWords = {};
  missCount = 0;
  moveCount = 0;
  remainingSeconds = 60;
  startTimer();
  notifyListeners();
}
```

## 14.2 タイルタップ
```dart
void onTileTapped(int index) {
  if (!canMove(index, boardState.emptyIndex)) {
    missCount++;
    notifyListeners();
    return;
  }

  boardState = move(boardState, index);
  moveCount++;

  final found = boardAnalyzer.findCompletedWords(boardState, selectedWords);

  for (final word in found) {
    completedWords.add(word);
  }

  if (completedWords.length == 3) {
    finishGame();
    return;
  }

  notifyListeners();
}
```

## 14.3 終了処理
```dart
void finishGame() {
  stopTimer();

  final score = scoreCalculator.calculate(
    completedWordCount: completedWords.length,
    remainingSeconds: remainingSeconds,
    missCount: missCount,
  );

  final rank = scoreCalculator.rankOf(score);

  result = GameResult(
    completedWordCount: completedWords.length,
    missCount: missCount,
    moveCount: moveCount,
    remainingSeconds: remainingSeconds,
    score: score,
    rank: rank,
    completedWords: completedWords.toList(),
  );

  navigateToResult();
}
```

---

## 15. サンプル四字熟語データ

```dart
const fourCharWords = <FourCharWord>[
  FourCharWord(
    text: '一石二鳥',
    reading: 'いっせきにちょう',
    meaning: '一つの行動で二つの利益を得ること',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '異口同音',
    reading: 'いくどうおん',
    meaning: '多くの人が同じことを口にすること',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '以心伝心',
    reading: 'いしんでんしん',
    meaning: '言葉にしなくても気持ちが通じ合うこと',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '十人十色',
    reading: 'じゅうにんといろ',
    meaning: '人にはそれぞれ違いがあること',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '電光石火',
    reading: 'でんこうせっか',
    meaning: '動きや行動がきわめて素早いこと',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '温故知新',
    reading: 'おんこちしん',
    meaning: '昔のことを学び、新しい知識を得ること',
    difficulty: 'easy',
  ),
  FourCharWord(
    text: '起死回生',
    reading: 'きしかいせい',
    meaning: '絶望的な状況から一気に立ち直ること',
    difficulty: 'normal',
  ),
  FourCharWord(
    text: '試行錯誤',
    reading: 'しこうさくご',
    meaning: 'いろいろ試しながら工夫すること',
    difficulty: 'normal',
  ),
];
```

---

## 16. UI詳細仕様

## 16.1 タイル見た目
- 正方形
- 背景色あり
- 角丸は軽め
- 漢字を中央に大きく表示
- タップ可能感を持たせる

## 16.2 空白タイル見た目
- 枠だけ表示
- 背景を薄くする
- 何も文字を置かない

## 16.3 完成四字熟語表示
- ゲーム画面下部に一覧表示
- 新規完成時に軽くアニメーション
- すでに完成した語は視覚的に区別する

## 16.4 タイマー表示
- 上部中央
- 60 → 0 を1秒ごとに更新
- 残り10秒以下は強調表示

---

## 17. 例外・境界条件

### 17.1 辞書不足
- easy が3件未満なら normal から補完
- 全体で3件未満ならアプリエラー扱い

### 17.2 ダミー候補不足
- 使用済み除外後に3件未満なら、重複を許可して補完してよい

### 17.3 完成語0件で終了
- 正常
- 結果画面では「修行中」になりうる

### 17.4 同じ文字の複数出現
- 許容
- タイルは `id` で識別すること

---

## 18. テスト観点

## 18.1 単体テスト
- 四字熟語3件が重複なしで選ばれる
- ダミー3件が生成される
- 盤面が16マスで生成される
- 空白が1件だけ存在する
- シャッフル後も可解である（完成形から合法手で生成しているため事実上保証）
- 横判定が機能する
- 縦判定が機能する
- スコア計算が正しい
- ランク判定が正しい

## 18.2 UIテスト
- Game画面が表示される
- タイルタップで移動できる
- 移動不能タップでミスが増える
- 60秒後に結果画面へ遷移する
- 完成時に一覧へ表示される

---

## 19. MVP完成条件

以下を満たしたらMVP完成とする。

- Home画面からゲーム開始できる
- 4x4スライドパズルが動作する
- 四字熟語がランダムで3件選ばれる
- ダミー文字と空白を含む盤面が生成される
- 合法手シャッフルで開始される
- 四字熟語完成判定が動く
- 60秒タイマーで終了する
- 結果画面が表示される
- テキスト共有ができる

---

## 20. 初期実装順序（固定）

1. ドメインモデル作成
2. 四字熟語辞書作成
3. PuzzleGenerator作成
4. BoardAnalyzer作成
5. ScoreCalculator作成
6. GameController作成
7. Game画面実装
8. Result画面実装
9. 共有実装
10. 仕上げの軽微な演出

---

## 21. Copilot向け実装指示

以下の順でコード生成を依頼すること。

### Step 1
- `FourCharWord`, `TileModel`, `BoardState`, `GameResult` を作成

### Step 2
- `four_char_words.dart`
- `dummy_chars.dart`
- サンプル辞書を最低30件まで追加

### Step 3
- `PuzzleGenerator` 実装
  - `pickWords()`
  - `pickDummyChars()`
  - `buildSolvedBoard()`
  - `shuffleBoardByLegalMoves()`
  - `generateBoard()`

### Step 4
- `BoardAnalyzer` 実装
  - `findCompletedWords()`
  - 横4マス判定
  - 縦4マス判定

### Step 5
- `ScoreCalculator` 実装
  - `calculate()`
  - `rankOf()`

### Step 6
- `GameController` 実装
  - startGame
  - onTileTapped
  - timer
  - finishGame

### Step 7
- `GamePage`
  - 4x4盤面
  - タイマー
  - 完成一覧

### Step 8
- `ResultPage`
  - スコア表示
  - シェアボタン
  - 再挑戦ボタン

---

## 22. 将来拡張（MVP外）

- デイリーチャレンジ
- 難易度選択
- 語の意味表示
- 学習モード
- ランキング
- サウンド追加
- 結果画像自動生成
- 漢字テーマ別問題

---

## 23. 最終判断

このアプリのMVPは、**「四字熟語をランダム生成できる1分スライドパズル」** として成立する。  
実装上のキモは以下の3点のみである。

1. **完成形盤面を基準にした合法手シャッフル**
2. **横・縦4連続の四字熟語完成判定**
3. **60秒で終わる軽量なゲームループ**

この3点を守れば、Copilotで十分実装可能である。
