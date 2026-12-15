// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class DemoLocalizationsJa extends DemoLocalizations {
  DemoLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get language => '言語';

  @override
  String get development => '開発';

  @override
  String get developmentHint => 'ローカルのモック API と詳細ログ';

  @override
  String get staging => 'ステージング';

  @override
  String get stagingHint => 'リリース前の検証環境';

  @override
  String get production => '本番';

  @override
  String get productionHint => '読み取り専用の本番カナリア環境';

  @override
  String get prefs => 'アプリ設定';

  @override
  String get intro => 'サンプルを実行後、「パネルを開く」で結果を確認します。';

  @override
  String requestError(String method, String error) {
    return '$method エラー（$error）';
  }

  @override
  String captured(String request) {
    return '$request（記録済み）';
  }

  @override
  String get logsEmitted => 'スタックトレースを含むログを 4 件出力しました';

  @override
  String get channelsRecorded => 'チャネルイベントを 2 件記録しました';

  @override
  String get jankSimulated => '約 48ms のフレーム遅延を再現しました';

  @override
  String switched(String name) {
    return '環境を $name に変更しました';
  }

  @override
  String get sendExamples => 'サンプルリクエストを送信';

  @override
  String get sendExamplesHint => 'Dio で GET 200 と 500 エラーを再現';

  @override
  String get sendLog => 'サンプルエラーログを出力';

  @override
  String get sendLogHint => '警告とエラーのスタックトレースを記録';

  @override
  String get lab => 'Debug Dock ラボ';

  @override
  String get open => 'パネルを開く';

  @override
  String environment(String name) {
    return '環境 · $name';
  }

  @override
  String get requests => 'ネットワークリクエスト';

  @override
  String get requestsHint => '注文成功、低速通信、決済失敗をオフラインで試せます。';

  @override
  String get order => 'POST 201 注文';

  @override
  String get slow => '遅延 320ms';

  @override
  String get postError => 'POST 500 エラー';

  @override
  String get diagnostics => 'ログ、チャネル、フレーム遅延';

  @override
  String get diagnosticsHint => '各レベルのログ、MethodChannel の記録、描画の遅延を生成します。';

  @override
  String get emitLogs => 'ログを出力';

  @override
  String get recordCalls => 'チャネル呼び出しを記録';

  @override
  String get triggerJank => '48ms の遅延を再現';

  @override
  String get inspect => '色と間隔を確認';

  @override
  String get inspectHint => '色見本でカラーピッカー、ウィジェット検査、整列定規を試してください。';

  @override
  String get blue => '青';

  @override
  String get violet => '紫';

  @override
  String get emerald => '緑';

  @override
  String get amber => '琥珀';

  @override
  String get crimson => '深紅';

  @override
  String get boxA => '対象 A\n固定して測定';

  @override
  String get boxB => '対象 B\n間隔 24px';

  @override
  String get stateTitle => '状態の変更';

  @override
  String get stateHint => '商品追加、クーポンの切り替え、決済エラーを試し、変更を確認できます。';

  @override
  String get stateCart => '商品を追加';

  @override
  String get stateCoupon => 'クーポン切替';

  @override
  String get stateCheckout => '決済を試す';

  @override
  String get stateOpen => '状態インスペクタ';
}
