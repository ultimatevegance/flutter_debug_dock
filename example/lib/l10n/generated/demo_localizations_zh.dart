// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class DemoLocalizationsZh extends DemoLocalizations {
  DemoLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get language => '语言';

  @override
  String get development => '开发';

  @override
  String get developmentHint => '本地模拟接口和详细日志';

  @override
  String get staging => '预发布';

  @override
  String get stagingHint => '发布前测试环境';

  @override
  String get production => '生产';

  @override
  String get productionHint => '只读生产灰度环境';

  @override
  String get prefs => '应用偏好';

  @override
  String get intro => '运行一个示例，再点击“打开面板”查看结果。';

  @override
  String requestError(String method, String error) {
    return '$method 出错，$error';
  }

  @override
  String captured(String request) {
    return '$request（已捕获）';
  }

  @override
  String get logsEmitted => '已输出 4 条控制台日志（含堆栈）';

  @override
  String get channelsRecorded => '已记录 2 条平台通道事件';

  @override
  String get jankSimulated => '已模拟约 48ms 的卡顿';

  @override
  String switched(String name) {
    return '已切换至$name环境';
  }

  @override
  String get sendExamples => '发送示例请求';

  @override
  String get sendExamplesHint => '通过 Dio 模拟 GET 200 与 500 错误';

  @override
  String get sendLog => '输出示例错误日志';

  @override
  String get sendLogHint => '记录诊断警告与错误堆栈';

  @override
  String get lab => 'Debug Dock 实验室';

  @override
  String get open => '打开面板';

  @override
  String environment(String name) {
    return '环境 · $name';
  }

  @override
  String get requests => '网络请求';

  @override
  String get requestsHint => '试试下单成功、请求延迟或结账失败，所有示例都在本地运行。';

  @override
  String get order => 'POST 201 下单';

  @override
  String get slow => '延迟 320ms';

  @override
  String get postError => 'POST 500 错误';

  @override
  String get diagnostics => '日志、通道与慢帧';

  @override
  String get diagnosticsHint => '生成不同级别的日志、MethodChannel 调用记录和界面卡顿。';

  @override
  String get emitLogs => '输出控制台日志';

  @override
  String get recordCalls => '记录通道调用';

  @override
  String get triggerJank => '模拟 48ms 卡顿';

  @override
  String get inspect => '检查颜色与间距';

  @override
  String get inspectHint => '在下方色块上试用取色器、组件检查器和对齐标尺。';

  @override
  String get blue => '蓝色';

  @override
  String get violet => '紫色';

  @override
  String get emerald => '翠绿';

  @override
  String get amber => '琥珀色';

  @override
  String get crimson => '绯红';

  @override
  String get boxA => '目标框 A\n固定后测量';

  @override
  String get boxB => '目标框 B\n间距 24px';

  @override
  String get stateTitle => '状态变化';

  @override
  String get stateHint => '添加商品、切换优惠券或模拟结算失败，再打开检查器查看变化。';

  @override
  String get stateCart => '添加商品';

  @override
  String get stateCoupon => '切换优惠券';

  @override
  String get stateCheckout => '模拟结算';

  @override
  String get stateOpen => '状态检查器';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class DemoLocalizationsZhHant extends DemoLocalizationsZh {
  DemoLocalizationsZhHant() : super('zh_Hant');

  @override
  String get language => '語言';

  @override
  String get development => '開發';

  @override
  String get developmentHint => '本機模擬端點與詳細日誌';

  @override
  String get staging => '預發佈';

  @override
  String get stagingHint => '發佈前測試環境';

  @override
  String get production => '正式';

  @override
  String get productionHint => '唯讀正式環境測試';

  @override
  String get prefs => '應用程式偏好';

  @override
  String get intro => '執行範例後，點選「開啟面板」查看結果。';

  @override
  String requestError(String method, String error) {
    return '$method 錯誤，$error';
  }

  @override
  String captured(String request) {
    return '$request（已擷取）';
  }

  @override
  String get logsEmitted => '已輸出 4 筆主控台日誌（含堆疊追蹤）';

  @override
  String get channelsRecorded => '已記錄 2 筆平台通道事件';

  @override
  String get jankSimulated => '已模擬約 48ms 的卡頓';

  @override
  String switched(String name) {
    return '已切換至$name環境';
  }

  @override
  String get sendExamples => '傳送範例請求';

  @override
  String get sendExamplesHint => '透過 Dio 模擬 GET 200 與 500 錯誤';

  @override
  String get sendLog => '輸出範例錯誤日誌';

  @override
  String get sendLogHint => '記錄診斷警告與錯誤堆疊';

  @override
  String get lab => 'Debug Dock 實驗室';

  @override
  String get open => '開啟面板';

  @override
  String environment(String name) {
    return '環境 · $name';
  }

  @override
  String get requests => '網路請求';

  @override
  String get requestsHint => '試試下單成功、請求延遲或結帳失敗，所有範例都在本機執行。';

  @override
  String get order => 'POST 201 下單';

  @override
  String get slow => '延遲 320ms';

  @override
  String get postError => 'POST 500 錯誤';

  @override
  String get diagnostics => '日誌、通道與慢速影格';

  @override
  String get diagnosticsHint => '產生不同層級的日誌、MethodChannel 呼叫紀錄與畫面卡頓。';

  @override
  String get emitLogs => '輸出主控台日誌';

  @override
  String get recordCalls => '記錄通道呼叫';

  @override
  String get triggerJank => '模擬 48ms 卡頓';

  @override
  String get inspect => '檢查顏色與間距';

  @override
  String get inspectHint => '在下方色塊試用取色器、元件檢查器與對齊尺規。';

  @override
  String get blue => '藍色';

  @override
  String get violet => '紫色';

  @override
  String get emerald => '翠綠';

  @override
  String get amber => '琥珀色';

  @override
  String get crimson => '緋紅';

  @override
  String get boxA => '目標框 A\n固定後測量';

  @override
  String get boxB => '目標框 B\n間距 24px';

  @override
  String get stateTitle => '狀態變更';

  @override
  String get stateHint => '加入商品、切換優惠券或模擬結帳失敗，再開啟檢查器查看變更。';

  @override
  String get stateCart => '加入商品';

  @override
  String get stateCoupon => '切換優惠券';

  @override
  String get stateCheckout => '模擬結帳';

  @override
  String get stateOpen => '狀態檢查器';
}
