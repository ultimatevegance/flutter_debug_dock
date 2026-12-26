// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class DockLocalizationsJa extends DockLocalizations {
  DockLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get language => '言語';

  @override
  String get backToTools => 'ツールに戻る';

  @override
  String get unpinTool => '固定を解除';

  @override
  String get pinTool => 'ツールを固定';

  @override
  String unpinNamed(String name) {
    return '$nameの固定を解除';
  }

  @override
  String pinNamed(String name) {
    return '$nameを固定';
  }

  @override
  String get closeDock => 'Debug Dock を閉じる';

  @override
  String get openDock => 'Debug Dock を開く';

  @override
  String get expandDock => 'Debug Dock を展開';

  @override
  String get collapseDock => 'Debug Dock を折りたたむ';

  @override
  String get toggleTheme => 'Debug Dock のテーマを切り替え';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS、未読のエラー $count 件';
  }

  @override
  String get search => '検索…';

  @override
  String get searchTools => 'ツール、キーワード、アクションを検索…';

  @override
  String get all => 'すべて';

  @override
  String get inspect => '検査';

  @override
  String get network => 'ネットワーク';

  @override
  String get logs => 'ログ';

  @override
  String get perf => '性能';

  @override
  String get system => 'システム';

  @override
  String get quickActions => 'クイック操作';

  @override
  String get emptyCategory => 'このカテゴリにツールはありません。';

  @override
  String noTools(String query) {
    return '「$query」に一致するツールや操作はありません。';
  }

  @override
  String actionFailed(String name, String error) {
    return '「$name」に失敗しました（$error）';
  }

  @override
  String get layoutBounds => 'レイアウト境界';

  @override
  String get slowTwice => '1/2 倍速';

  @override
  String get touchDots => 'タッチ位置';

  @override
  String get action => '操作';

  @override
  String get dock => 'パネル';

  @override
  String get exit => '終了';

  @override
  String switchedEnvironment(String name) {
    return '環境を $name に変更しました';
  }

  @override
  String get console => 'コンソール';

  @override
  String get consoleHint => 'ログと例外';

  @override
  String get networkHint => 'HTTP、JSON、cURL';

  @override
  String get performance => 'パフォーマンス';

  @override
  String get performanceHint => 'フレーム時間とメモリ';

  @override
  String get inspector => 'ウィジェット検査';

  @override
  String get inspectorHint => '境界と間隔';

  @override
  String get loupe => 'カラーピッカー';

  @override
  String get loupeHint => '画面から色を取得';

  @override
  String get ruler => '整列定規';

  @override
  String get rulerHint => 'ガイドとグリッド';

  @override
  String get channels => 'チャネル';

  @override
  String get channelsHint => 'ネイティブ連携';

  @override
  String get systemEnv => 'システムと環境';

  @override
  String get systemEnvHint => 'デバイスと画面';

  @override
  String get storage => 'ストレージ';

  @override
  String get storageHint => 'キー、値、ファイル';

  @override
  String get cancel => 'キャンセル';

  @override
  String get copy => 'コピー';

  @override
  String get clear => 'クリア';

  @override
  String get resetFilters => 'フィルターをリセット';

  @override
  String copied(String name) {
    return '$name をコピーしました';
  }

  @override
  String get valueCopied => '値をクリップボードにコピーしました';

  @override
  String get none => 'なし';

  @override
  String get dartToNative => 'Dart → ネイティブ';

  @override
  String get nativeToDart => 'ネイティブ → Dart';

  @override
  String get errors => 'エラー';

  @override
  String get channelCleared => 'チャネルログを消去しました';

  @override
  String get filterChannels => 'チャネル名またはメソッドで絞り込み…';

  @override
  String get channelFailed => 'チャネル呼び出しに失敗しました';

  @override
  String get copiedError => 'エラーメッセージをコピーしました';

  @override
  String get arguments => '引数';

  @override
  String get noArguments => '引数なし';

  @override
  String get argumentsCopied => '引数をコピーしました';

  @override
  String get result => '結果';

  @override
  String get resultCopied => '結果をコピーしました';

  @override
  String get noChannelMatches => '一致するチャネル呼び出しがありません';

  @override
  String get adjustChannels => '呼び出し方向や検索語を変更してください。';

  @override
  String get emptyChannels => 'プラットフォームチャネルのメッセージはまだありません';

  @override
  String get captureChannels =>
      '次のいずれかの方法で MethodChannel や BinaryMessenger の呼び出しを記録できます。';

  @override
  String get traceChannel => '1. MethodChannel の呼び出しを個別に追跡';

  @override
  String get traceCopied => 'traceInvoke のコードをコピーしました';

  @override
  String get traceAll => '2. 起動時にすべての BinaryMessenger 通信を自動記録';

  @override
  String get bindingCopied => 'DebugKitWidgetsBinding のコードをコピーしました';

  @override
  String get debugLevel => 'デバッグ';

  @override
  String get infoLevel => '情報';

  @override
  String get warnLevel => '警告';

  @override
  String get errorLevel => 'エラー';

  @override
  String get fatalLevel => '致命的';

  @override
  String get logCopied => 'ログをコピーしました';

  @override
  String logsCopied(int count) {
    return 'ログを $count 件コピーしました';
  }

  @override
  String get consoleCleared => 'コンソールログを消去しました';

  @override
  String get regexFilter => '正規表現でログを絞り込み…';

  @override
  String get filterLogs => 'ログ、タグ、スタックを絞り込み…';

  @override
  String logCount(int count, int total) {
    return 'ログ $count / $total 件';
  }

  @override
  String get autoScroll => '自動スクロール';

  @override
  String get toggleRegex => '正規表現検索を切り替え';

  @override
  String invalidRegex(String message) {
    return '無効な正規表現（$message）';
  }

  @override
  String get hideStack => 'スタックトレースを隠す';

  @override
  String get stack => 'スタックトレース';

  @override
  String get regexError => '正規表現が無効です';

  @override
  String get fixRegex => '正規表現を修正するか、.* モードをオフにしてください。';

  @override
  String get noLogMatches => '一致するログがありません';

  @override
  String get adjustLogs => 'ログレベルや検索語を変更してください。';

  @override
  String get emptyConsole => 'コンソールは空です';

  @override
  String get consoleHelp =>
      'debugPrint()、FlutterError.onError、未処理のプラットフォームエラーが自動的に表示されます。';

  @override
  String replayed(String method, String path) {
    return '$method $path を再送しました';
  }

  @override
  String get replayFailed => '再送できませんでした。最新の通信記録を確認してください。';

  @override
  String get networkCleared => '通信履歴を消去しました';

  @override
  String get curlCopied => 'cURL コマンドをコピーしました';

  @override
  String get pending => '待機中';

  @override
  String get failed => '失敗';

  @override
  String get filterNetwork => 'URL、メソッド、状態で絞り込み…';

  @override
  String get requests => 'リクエスト';

  @override
  String get failures => '失敗';

  @override
  String get averageLatency => '平均遅延';

  @override
  String get backToList => 'リクエスト一覧に戻る';

  @override
  String get overview => '概要';

  @override
  String get headers => 'ヘッダー';

  @override
  String get request => 'リクエスト';

  @override
  String get response => 'レスポンス';

  @override
  String get copyCurl => 'cURL をコピー';

  @override
  String confirmReplay(String method, String path) {
    return '$method $path を再送しますか？実際にリクエストが送信され、サーバー上で同じ変更が繰り返される可能性があります。';
  }

  @override
  String get sendAgain => '再送する';

  @override
  String get replaying => '再送中…';

  @override
  String get replay => '再送';

  @override
  String get requestBody => 'リクエスト本文';

  @override
  String get noRequestBody => 'リクエスト本文なし';

  @override
  String get responseBody => 'レスポンス本文';

  @override
  String get noResponseBody => 'レスポンス本文なし';

  @override
  String get timing => '時間とサイズ';

  @override
  String get inFlight => '通信中';

  @override
  String get started => '開始';

  @override
  String get finishedAt => '終了';

  @override
  String get completed => '完了';

  @override
  String get statusDetails => '状態と詳細';

  @override
  String get copyUrl => 'URL をコピー';

  @override
  String get urlCopied => 'URL をコピーしました';

  @override
  String get state => '状態';

  @override
  String get statusCode => 'ステータスコード';

  @override
  String get host => 'ホスト';

  @override
  String get path => 'パス';

  @override
  String queryParameters(int count) {
    return 'クエリパラメーター（$count）';
  }

  @override
  String get noQuery => 'クエリパラメーターなし';

  @override
  String get requestHeaders => 'リクエストヘッダー';

  @override
  String get requestHeadersCopied => 'リクエストヘッダーをコピーしました';

  @override
  String headerCopied(String name) {
    return 'ヘッダー $name をコピーしました';
  }

  @override
  String get responseHeaders => 'レスポンスヘッダー';

  @override
  String get responseHeadersCopied => 'レスポンスヘッダーをコピーしました';

  @override
  String get textFormat => 'テキスト';

  @override
  String get copyRaw => '原文をコピー';

  @override
  String get rawCopied => '元のデータをコピーしました';

  @override
  String get searchJson => 'キーまたは値を検索…';

  @override
  String get previousJsonMatch => '前の一致項目';

  @override
  String get nextJsonMatch => '次の一致項目';

  @override
  String get noJsonMatches => '一致する項目なし';

  @override
  String get expandAllJson => 'すべて展開';

  @override
  String get collapseAllJson => 'すべて折りたたむ';

  @override
  String get copyJsonKey => 'キーをコピー';

  @override
  String get copyJsonPath => 'パスをコピー';

  @override
  String get jsonKeyCopied => 'キーをコピーしました';

  @override
  String get jsonPathCopied => 'パスをコピーしました';

  @override
  String get jsonCopyUnavailable => 'この値は JSON としてコピーできません。「原文をコピー」を使用してください。';

  @override
  String get noNetworkMatches => '一致するリクエストがありません';

  @override
  String get emptyNetwork => 'HTTP 通信はまだありません';

  @override
  String get adjustNetwork => '状態フィルターや検索語を変更してください。';

  @override
  String get networkHelp => 'HttpClient または連携した Dio でリクエストを送信してください。';

  @override
  String get liveFps => '現在の FPS';

  @override
  String get paused => '記録を一時停止中';

  @override
  String samples(int count) {
    return '$count サンプル';
  }

  @override
  String get uiThread => 'UI スレッド';

  @override
  String maxMs(String value) {
    return '最大 $value ms';
  }

  @override
  String get rasterThread => 'ラスタースレッド';

  @override
  String get memoryRss => '常駐メモリ';

  @override
  String jankCount(int count) {
    return '遅延 $count フレーム';
  }

  @override
  String get frameTimes => 'フレーム時間の推移';

  @override
  String get raster => 'ラスター';

  @override
  String get jank => '遅延';

  @override
  String get resume => '再開';

  @override
  String get pause => '一時停止';

  @override
  String get framesPaused => 'フレーム記録を一時停止しました';

  @override
  String get framesResumed => 'フレーム記録を再開しました';

  @override
  String get memory => 'メモリ';

  @override
  String sampled(String value) {
    return 'メモリ使用量 $value MB';
  }

  @override
  String get reset => 'リセット';

  @override
  String get statsReset => '性能統計をリセットしました';

  @override
  String get performanceOverlay => 'パフォーマンス表示';

  @override
  String get showGraphs => 'Flutter 標準の GPU と UI のグラフを表示';

  @override
  String get waitingFrames => 'フレーム時間を取得中…';

  @override
  String get memoryStore => 'メモリストア';

  @override
  String get duplicateKey => 'このキーは存在します。直接編集してください。';

  @override
  String get emptyKey => 'キーを入力してください。';

  @override
  String invalidValue(String type) {
    return '$type の値が無効です。';
  }

  @override
  String savedKey(String key) {
    return '「$key」を保存しました';
  }

  @override
  String deletedKey(String key) {
    return '「$key」を削除しました';
  }

  @override
  String deleteFailed(String error) {
    return '削除できませんでした（$error）';
  }

  @override
  String clearedStore(String name) {
    return '$name を消去しました';
  }

  @override
  String clearFailed(String error) {
    return '消去できませんでした（$error）';
  }

  @override
  String get sandbox => 'サンドボックス';

  @override
  String get filterStorage => 'キーまたは値で絞り込み…';

  @override
  String get addKey => 'キーを追加';

  @override
  String get refreshEntries => '項目を更新';

  @override
  String confirmClear(String name) {
    return '$name の全項目を削除しますか？フィルターで非表示の項目も削除されます。';
  }

  @override
  String get deleteAll => 'すべて削除';

  @override
  String get clearAll => '全消去';

  @override
  String get loadingEntries => '読み込み中…';

  @override
  String emptyStore(String name) {
    return '$name にキーがありません。';
  }

  @override
  String noKeyMatches(String query) {
    return '「$query」に一致するキーがありません。';
  }

  @override
  String get addEntry => '項目を追加';

  @override
  String editKey(String key) {
    return '「$key」を編集';
  }

  @override
  String get keyName => 'キー名';

  @override
  String get stringValue => '文字列';

  @override
  String get integerValue => '整数（例 42）';

  @override
  String get decimalValue => '小数（例 3.14）';

  @override
  String get save => '保存';

  @override
  String get copyValue => '値をコピー';

  @override
  String copiedKey(String key) {
    return '「$key」をコピーしました';
  }

  @override
  String confirmDelete(String key, String name) {
    return '$name から「$key」を削除しますか？';
  }

  @override
  String get delete => '削除';

  @override
  String get deleteKey => 'キーを削除';

  @override
  String get noWebSandbox => 'Web ではサンドボックスを参照できません。';

  @override
  String sandboxCount(int count, int limit) {
    return 'サンドボックス直下（$count/$limit）';
  }

  @override
  String get refreshFiles => 'ファイルを更新';

  @override
  String get scanning => 'サンドボックスを検索中…';

  @override
  String get emptySandbox => 'ファイルが見つかりません。';

  @override
  String get directory => 'フォルダ';

  @override
  String get visualSettings => '表示とアニメーション';

  @override
  String get touchIndicators => 'タッチ表示';

  @override
  String get touchHelp => 'タッチ位置と座標をリアルタイム表示';

  @override
  String get boundsHelp => 'Flutter ウィジェットの境界を表示';

  @override
  String get repaint => '再描画を色分け';

  @override
  String get repaintHelp => 'レイヤーを再描画するたびに枠の色を変更';

  @override
  String get nativeOverlay => '標準の性能グラフ';

  @override
  String get overlayHelp => 'GPU と UI の棒グラフを重ねて表示';

  @override
  String get slowAnimations => 'アニメーションの低速化';

  @override
  String get textScale => 'アプリの文字倍率';

  @override
  String get hostDefault => 'アプリ設定';

  @override
  String get hostBrightness => 'アプリの外観';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get dockTheme => 'Debug Dock のテーマ';

  @override
  String get resetFlags => '設定をすべてリセット';

  @override
  String get flagsReset => '実行時の設定をリセットしました';

  @override
  String get environments => '環境の切り替え';

  @override
  String get deviceMetrics => 'デバイスと画面の情報';

  @override
  String get active => '使用中';

  @override
  String get run => '実行';

  @override
  String get browser => 'ブラウザー';

  @override
  String get os => 'OS';

  @override
  String get osVersion => 'OS バージョン';

  @override
  String get dartVersion => 'Dart バージョン';

  @override
  String get logicalSize => '論理サイズ';

  @override
  String get physicalSize => '物理サイズ';

  @override
  String get pixelRatio => 'ピクセル比 (DPR)';

  @override
  String get refreshRate => 'リフレッシュレート';

  @override
  String get unknown => '不明';

  @override
  String get viewPadding => '画面の余白';

  @override
  String get viewInsets => '画面の隠れ領域';

  @override
  String get leftAxis => '左';

  @override
  String get rightAxis => '右';

  @override
  String get topAxis => '上';

  @override
  String get bottomAxis => '下';

  @override
  String get gridOff => 'グリッドなし';

  @override
  String gridSize(int step) {
    return 'グリッド ${step}px';
  }

  @override
  String snapped(String name) {
    return '吸着先 $name';
  }

  @override
  String get moveDown => 'カードを下に移動';

  @override
  String get moveUp => 'カードを上に移動';

  @override
  String get closeRuler => '整列定規を閉じる';

  @override
  String get snap => '吸着';

  @override
  String get safeArea => '安全領域';

  @override
  String topPadding(String value) {
    return '上 $value';
  }

  @override
  String bottomPadding(String value) {
    return '下 $value';
  }

  @override
  String get hostNotReady => 'アプリの画面はまだ準備中です。';

  @override
  String get hostUnavailable => 'アプリの画面を取得できません。';

  @override
  String get bufferUnavailable => 'ピクセルバッファを読み取れません。';

  @override
  String frameCaptured(int width, int height) {
    return '$width×$height の画面を取得しました';
  }

  @override
  String get captureFailed => '画面の取得に失敗しました。「更新」で再試行してください。';

  @override
  String get capturing => '取得中…';

  @override
  String get pickColor => 'タップまたはドラッグで色を取得';

  @override
  String luminance(int percent, String tone) {
    return '輝度 $percent% · $tone';
  }

  @override
  String get closeLoupe => 'カラーピッカーを閉じる';

  @override
  String get copyHex => 'HEX をコピー';

  @override
  String get copyColor => 'Color(...) をコピー';

  @override
  String get refresh => '更新';

  @override
  String get recent => '履歴';

  @override
  String get refCleared => '基準 A を解除しました';

  @override
  String pinnedRef(String name) {
    return '$name を基準 A に固定しました';
  }

  @override
  String get tapWidget => 'アプリのウィジェットをタップ';

  @override
  String refName(String name) {
    return '基準 $name';
  }

  @override
  String get referenceA => '基準 A';

  @override
  String get closeInspector => 'ウィジェット検査を閉じる';

  @override
  String get inspectHelp => '画面をタップまたはドラッグして境界と間隔を確認できます。';

  @override
  String get size => 'サイズ';

  @override
  String get origin => '原点';

  @override
  String get render => '描画';

  @override
  String get clearRef => '基準を解除';

  @override
  String get pinRef => '基準を固定';

  @override
  String get copyType => '型をコピー';

  @override
  String get chainProps => '親階層とプロパティ';

  @override
  String filterAncestors(int count) {
    return '親階層を絞り込み（$count）…';
  }

  @override
  String get noAncestors => '一致する親要素がありません。';

  @override
  String get renderProps => '描画プロパティ';

  @override
  String get noProps => '描画の診断プロパティがありません。';

  @override
  String get property => 'プロパティ';

  @override
  String get copySubtree => 'ウィジェットのサブツリーをコピー';

  @override
  String get stateInspector => '状態インスペクタ';

  @override
  String get stateInspectorHint => 'Bloc・Cubit・Riverpod';

  @override
  String get stateSearch => 'インスタンス・イベント・型を検索…';

  @override
  String get stateCreated => '作成';

  @override
  String get stateChanged => '変更';

  @override
  String get stateEvent => 'イベント';

  @override
  String get stateDisposed => '破棄';

  @override
  String get stateEmpty => '状態の変更はまだありません';

  @override
  String get stateConnect => 'Bloc または Riverpod のオブザーバーを追加して、アプリを操作してください。';

  @override
  String get stateNoResults => '一致する記録はありません';

  @override
  String get stateTimeline => 'タイムラインに戻る';

  @override
  String get stateInstance => 'このインスタンスのみ';

  @override
  String get stateBefore => '変更前';

  @override
  String get stateAfter => '変更後';

  @override
  String get stateDiff => 'フィールドの変更';

  @override
  String get stateChangedOnly => '変更のみ';

  @override
  String get stateNoChanges => '記録したフィールドに変更はありません。';

  @override
  String get stateMetadata =>
      '型のみを記録しました。値を比較するには StateCollector(snapshot: …) でフィールドを選んでください。';

  @override
  String get statePartial => '一部のフィールドや値を省略しています。';

  @override
  String get stateFailed => '選択したフィールドを記録できませんでした。';

  @override
  String get stateNoBefore => '比較できる以前のスナップショットがありません。';

  @override
  String get stateCleared => '状態の履歴を消去しました';

  @override
  String get stateCopy => '記録をコピー';

  @override
  String get stateCopied => '記録をコピーしました';
}
