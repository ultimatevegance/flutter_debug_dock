// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class DockLocalizationsZh extends DockLocalizations {
  DockLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get language => '语言';

  @override
  String get backToTools => '返回工具列表';

  @override
  String get unpinTool => '取消置顶';

  @override
  String get pinTool => '置顶工具';

  @override
  String unpinNamed(String name) {
    return '取消置顶$name';
  }

  @override
  String pinNamed(String name) {
    return '置顶$name';
  }

  @override
  String get closeDock => '关闭 Debug Dock';

  @override
  String get openDock => '打开 Debug Dock';

  @override
  String get expandDock => '展开 Debug Dock';

  @override
  String get collapseDock => '收起 Debug Dock';

  @override
  String get toggleTheme => '切换 Debug Dock 主题';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS，$count 条未读错误';
  }

  @override
  String get search => '搜索…';

  @override
  String get searchTools => '搜索工具、关键词或快捷操作…';

  @override
  String get all => '全部';

  @override
  String get inspect => '检查';

  @override
  String get network => '网络';

  @override
  String get logs => '日志';

  @override
  String get perf => '性能';

  @override
  String get system => '系统';

  @override
  String get quickActions => '快捷操作';

  @override
  String get emptyCategory => '此分类下暂无工具。';

  @override
  String noTools(String query) {
    return '没有与“$query”匹配的工具或操作。';
  }

  @override
  String actionFailed(String name, String error) {
    return '操作“$name”失败，$error';
  }

  @override
  String get layoutBounds => '布局边界';

  @override
  String get slowTwice => '慢放 2 倍';

  @override
  String get touchDots => '触摸点';

  @override
  String get action => '操作';

  @override
  String get dock => '面板';

  @override
  String get exit => '退出';

  @override
  String switchedEnvironment(String name) {
    return '已切换至$name环境';
  }

  @override
  String get console => '控制台';

  @override
  String get consoleHint => '日志与异常';

  @override
  String get networkHint => 'HTTP、JSON 和 cURL';

  @override
  String get performance => '性能监控';

  @override
  String get performanceHint => '帧耗时与内存';

  @override
  String get inspector => '组件检查器';

  @override
  String get inspectorHint => '边界与间距';

  @override
  String get loupe => '取色器';

  @override
  String get loupeHint => '拾取屏幕颜色';

  @override
  String get ruler => '对齐标尺';

  @override
  String get rulerHint => '辅助线与网格';

  @override
  String get channels => '平台通道';

  @override
  String get channelsHint => '原生平台调用';

  @override
  String get systemEnv => '系统与环境';

  @override
  String get systemEnvHint => '设备与显示';

  @override
  String get storage => '存储';

  @override
  String get storageHint => '键值与文件';

  @override
  String get cancel => '取消';

  @override
  String get copy => '复制';

  @override
  String get clear => '清空';

  @override
  String get resetFilters => '重置筛选';

  @override
  String copied(String name) {
    return '已复制 $name';
  }

  @override
  String get valueCopied => '值已复制到剪贴板';

  @override
  String get none => '无';

  @override
  String get dartToNative => 'Dart → 原生';

  @override
  String get nativeToDart => '原生 → Dart';

  @override
  String get errors => '错误';

  @override
  String get channelCleared => '通道日志已清空';

  @override
  String get filterChannels => '按通道或方法筛选…';

  @override
  String get channelFailed => '通道调用失败';

  @override
  String get copiedError => '错误信息已复制';

  @override
  String get arguments => '参数';

  @override
  String get noArguments => '无参数';

  @override
  String get argumentsCopied => '参数已复制';

  @override
  String get result => '结果';

  @override
  String get resultCopied => '结果已复制';

  @override
  String get noChannelMatches => '没有匹配的通道调用';

  @override
  String get adjustChannels => '请调整调用方向或搜索内容。';

  @override
  String get emptyChannels => '暂无平台通道消息';

  @override
  String get captureChannels =>
      '可用以下任一方式捕获 MethodChannel 和 BinaryMessenger 调用。';

  @override
  String get traceChannel => '1. 跟踪单次 MethodChannel 调用';

  @override
  String get traceCopied => '已复制 traceInvoke 代码';

  @override
  String get traceAll => '2. 启动时自动捕获所有 BinaryMessenger 消息';

  @override
  String get bindingCopied => '已复制 DebugKitWidgetsBinding 代码';

  @override
  String get debugLevel => '调试';

  @override
  String get infoLevel => '信息';

  @override
  String get warnLevel => '警告';

  @override
  String get errorLevel => '错误';

  @override
  String get fatalLevel => '致命';

  @override
  String get logCopied => '日志已复制';

  @override
  String logsCopied(int count) {
    return '已复制 $count 条日志';
  }

  @override
  String get consoleCleared => '控制台日志已清空';

  @override
  String get regexFilter => '用正则表达式筛选日志…';

  @override
  String get filterLogs => '筛选日志、标签或堆栈…';

  @override
  String logCount(int count, int total) {
    return '$count / $total 条日志';
  }

  @override
  String get autoScroll => '自动滚动';

  @override
  String get toggleRegex => '切换正则表达式搜索';

  @override
  String invalidRegex(String message) {
    return '正则表达式无效，$message';
  }

  @override
  String get hideStack => '收起堆栈';

  @override
  String get stack => '堆栈跟踪';

  @override
  String get regexError => '正则表达式无效';

  @override
  String get fixRegex => '请修正正则表达式或关闭 .* 模式以查看日志。';

  @override
  String get noLogMatches => '没有匹配的日志';

  @override
  String get adjustLogs => '请调整日志级别或搜索内容。';

  @override
  String get emptyConsole => '控制台暂无日志';

  @override
  String get consoleHelp =>
      '这里会自动显示 debugPrint() 输出、FlutterError.onError 和未捕获的平台错误。';

  @override
  String replayed(String method, String path) {
    return '已重放 $method $path';
  }

  @override
  String get replayFailed => '重放失败，请查看最新的网络记录。';

  @override
  String get networkCleared => '网络记录已清空';

  @override
  String get curlCopied => 'cURL 命令已复制';

  @override
  String get pending => '等待中';

  @override
  String get failed => '失败';

  @override
  String get filterNetwork => '按网址、方法或状态筛选…';

  @override
  String get requests => '请求数';

  @override
  String get failures => '失败数';

  @override
  String get averageLatency => '平均延迟';

  @override
  String get backToList => '返回请求列表';

  @override
  String get overview => '概览';

  @override
  String get headers => 'HTTP 头';

  @override
  String get request => '请求';

  @override
  String get response => '响应';

  @override
  String get copyCurl => '复制 cURL';

  @override
  String confirmReplay(String method, String path) {
    return '再次发送 $method $path 吗？这会发出真实请求，可能重复修改服务器数据。';
  }

  @override
  String get sendAgain => '再次发送';

  @override
  String get replaying => '重放中…';

  @override
  String get replay => '重放';

  @override
  String get requestBody => '请求体';

  @override
  String get noRequestBody => '无请求体';

  @override
  String get responseBody => '响应体';

  @override
  String get noResponseBody => '无响应体';

  @override
  String get timing => '耗时与大小';

  @override
  String get inFlight => '传输中';

  @override
  String get started => '开始时间';

  @override
  String get finishedAt => '完成时间';

  @override
  String get completed => '已完成';

  @override
  String get statusDetails => '状态与详情';

  @override
  String get copyUrl => '复制网址';

  @override
  String get urlCopied => '网址已复制';

  @override
  String get state => '状态';

  @override
  String get statusCode => '状态码';

  @override
  String get host => '主机';

  @override
  String get path => '路径';

  @override
  String queryParameters(int count) {
    return '查询参数（$count）';
  }

  @override
  String get noQuery => '无查询参数';

  @override
  String get requestHeaders => '请求头';

  @override
  String get requestHeadersCopied => '请求头已复制';

  @override
  String headerCopied(String name) {
    return '已复制标头 $name';
  }

  @override
  String get responseHeaders => '响应头';

  @override
  String get responseHeadersCopied => '响应头已复制';

  @override
  String get textFormat => '文本';

  @override
  String get copyRaw => '复制原文';

  @override
  String get rawCopied => '原始内容已复制';

  @override
  String get searchJson => '搜索键或值…';

  @override
  String get previousJsonMatch => '上一个匹配项';

  @override
  String get nextJsonMatch => '下一个匹配项';

  @override
  String get noJsonMatches => '无匹配项';

  @override
  String get expandAllJson => '全部展开';

  @override
  String get collapseAllJson => '全部折叠';

  @override
  String get copyJsonKey => '复制键';

  @override
  String get copyJsonPath => '复制路径';

  @override
  String get jsonKeyCopied => '键已复制';

  @override
  String get jsonPathCopied => '路径已复制';

  @override
  String get jsonCopyUnavailable => '无法将该值复制为 JSON，请使用「复制原文」。';

  @override
  String get noNetworkMatches => '没有匹配的请求';

  @override
  String get emptyNetwork => '暂无 HTTP 请求';

  @override
  String get adjustNetwork => '请调整状态筛选或搜索内容。';

  @override
  String get networkHelp => '请用 HttpClient 或已接入的 Dio 客户端发送请求。';

  @override
  String get liveFps => '实时帧率';

  @override
  String get paused => '已暂停记录';

  @override
  String samples(int count) {
    return '$count 个样本';
  }

  @override
  String get uiThread => 'UI 线程';

  @override
  String maxMs(String value) {
    return '最高 $value ms';
  }

  @override
  String get rasterThread => '光栅化线程';

  @override
  String get memoryRss => '常驻内存';

  @override
  String jankCount(int count) {
    return '卡顿 $count 帧';
  }

  @override
  String get frameTimes => '帧耗时趋势';

  @override
  String get raster => '光栅化';

  @override
  String get jank => '卡顿';

  @override
  String get resume => '继续';

  @override
  String get pause => '暂停';

  @override
  String get framesPaused => '已暂停帧记录';

  @override
  String get framesResumed => '已恢复帧记录';

  @override
  String get memory => '内存采样';

  @override
  String sampled(String value) {
    return '内存采样为 $value MB';
  }

  @override
  String get reset => '重置';

  @override
  String get statsReset => '已重置性能统计';

  @override
  String get performanceOverlay => '性能浮层';

  @override
  String get showGraphs => '显示 Flutter 原生 GPU 和 UI 帧耗时图';

  @override
  String get waitingFrames => '正在等待帧耗时数据…';

  @override
  String get memoryStore => '内存存储';

  @override
  String get duplicateKey => '该键已存在，请直接编辑。';

  @override
  String get emptyKey => '键名不能为空。';

  @override
  String invalidValue(String type) {
    return '$type 值无效。';
  }

  @override
  String savedKey(String key) {
    return '已保存“$key”';
  }

  @override
  String deletedKey(String key) {
    return '已删除“$key”';
  }

  @override
  String deleteFailed(String error) {
    return '删除失败，$error';
  }

  @override
  String clearedStore(String name) {
    return '已清空$name';
  }

  @override
  String clearFailed(String error) {
    return '清空失败，$error';
  }

  @override
  String get sandbox => '沙盒文件';

  @override
  String get filterStorage => '筛选键名或值…';

  @override
  String get addKey => '添加键';

  @override
  String get refreshEntries => '刷新条目';

  @override
  String confirmClear(String name) {
    return '要删除$name中的全部条目吗？当前筛选条件以外的条目也会被删除。';
  }

  @override
  String get deleteAll => '全部删除';

  @override
  String get clearAll => '全部清空';

  @override
  String get loadingEntries => '正在加载条目…';

  @override
  String emptyStore(String name) {
    return '$name中暂无数据。';
  }

  @override
  String noKeyMatches(String query) {
    return '没有与“$query”匹配的键。';
  }

  @override
  String get addEntry => '添加条目';

  @override
  String editKey(String key) {
    return '编辑“$key”';
  }

  @override
  String get keyName => '键名';

  @override
  String get stringValue => '字符串值';

  @override
  String get integerValue => '整数（如 42）';

  @override
  String get decimalValue => '浮点数（如 3.14）';

  @override
  String get save => '保存';

  @override
  String get copyValue => '复制值';

  @override
  String copiedKey(String key) {
    return '已复制“$key”';
  }

  @override
  String confirmDelete(String key, String name) {
    return '要从$name中删除“$key”吗？';
  }

  @override
  String get delete => '删除';

  @override
  String get deleteKey => '删除键';

  @override
  String get noWebSandbox => '网页版不支持浏览沙盒文件。';

  @override
  String sandboxCount(int count, int limit) {
    return '沙盒根目录（$count/$limit）';
  }

  @override
  String get refreshFiles => '刷新文件';

  @override
  String get scanning => '正在扫描沙盒目录…';

  @override
  String get emptySandbox => '未找到沙盒文件。';

  @override
  String get directory => '目录';

  @override
  String get visualSettings => '显示与动画';

  @override
  String get touchIndicators => '触摸指示器';

  @override
  String get touchHelp => '实时显示触摸位置和坐标';

  @override
  String get boundsHelp => '绘制 Flutter 组件的布局边框';

  @override
  String get repaint => '重绘彩虹';

  @override
  String get repaintHelp => '每次重绘图层时切换边框颜色';

  @override
  String get nativeOverlay => '原生性能浮层';

  @override
  String get overlayHelp => '叠加 GPU 和 UI 帧耗时图表';

  @override
  String get slowAnimations => '动画慢放';

  @override
  String get textScale => '应用文字缩放';

  @override
  String get hostDefault => '跟随应用';

  @override
  String get hostBrightness => '应用明暗模式';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get dockTheme => 'Debug Dock 主题';

  @override
  String get resetFlags => '重置运行时设置';

  @override
  String get flagsReset => '已重置所有运行时设置';

  @override
  String get environments => '环境切换';

  @override
  String get deviceMetrics => '设备与屏幕信息';

  @override
  String get active => '当前环境';

  @override
  String get run => '运行';

  @override
  String get browser => '浏览器';

  @override
  String get os => '操作系统';

  @override
  String get osVersion => '系统版本';

  @override
  String get dartVersion => 'Dart 版本';

  @override
  String get logicalSize => '逻辑尺寸';

  @override
  String get physicalSize => '物理尺寸';

  @override
  String get pixelRatio => '像素比 (DPR)';

  @override
  String get refreshRate => '刷新率';

  @override
  String get unknown => '未知';

  @override
  String get viewPadding => '视图安全边距';

  @override
  String get viewInsets => '视图遮挡边距';

  @override
  String get leftAxis => '左';

  @override
  String get rightAxis => '右';

  @override
  String get topAxis => '上';

  @override
  String get bottomAxis => '下';

  @override
  String get gridOff => '网格关闭';

  @override
  String gridSize(int step) {
    return '网格 ${step}px';
  }

  @override
  String snapped(String name) {
    return '吸附到 $name';
  }

  @override
  String get moveDown => '将卡片移到底部';

  @override
  String get moveUp => '将卡片移到顶部';

  @override
  String get closeRuler => '关闭对齐标尺';

  @override
  String get snap => '吸附';

  @override
  String get safeArea => '安全区域';

  @override
  String topPadding(String value) {
    return '顶部 $value';
  }

  @override
  String bottomPadding(String value) {
    return '底部 $value';
  }

  @override
  String get hostNotReady => '应用画面尚未就绪。';

  @override
  String get hostUnavailable => '无法获取应用画面。';

  @override
  String get bufferUnavailable => '无法读取像素缓冲区。';

  @override
  String frameCaptured(int width, int height) {
    return '已捕获 $width×$height 画面';
  }

  @override
  String get captureFailed => '画面捕获失败，请点“刷新”重试。';

  @override
  String get capturing => '正在捕获…';

  @override
  String get pickColor => '点击或拖动取色';

  @override
  String luminance(int percent, String tone) {
    return '亮度 $percent% · $tone';
  }

  @override
  String get closeLoupe => '关闭取色器';

  @override
  String get copyHex => '复制 HEX';

  @override
  String get copyColor => '复制 Color(...)';

  @override
  String get refresh => '刷新';

  @override
  String get recent => '最近取色';

  @override
  String get refCleared => '已清除参考点 A';

  @override
  String pinnedRef(String name) {
    return '已将 $name 设为参考点 A';
  }

  @override
  String get tapWidget => '点击应用组件';

  @override
  String refName(String name) {
    return '参考 $name';
  }

  @override
  String get referenceA => '参考点 A';

  @override
  String get closeInspector => '关闭组件检查器';

  @override
  String get inspectHelp => '在应用中点击或拖动，查看组件边界和间距。';

  @override
  String get size => '尺寸';

  @override
  String get origin => '原点';

  @override
  String get render => '渲染对象';

  @override
  String get clearRef => '清除参考点';

  @override
  String get pinRef => '固定参考点';

  @override
  String get copyType => '复制类型';

  @override
  String get chainProps => '组件链与属性';

  @override
  String filterAncestors(int count) {
    return '筛选祖先组件（$count）…';
  }

  @override
  String get noAncestors => '没有匹配的祖先组件。';

  @override
  String get renderProps => '渲染属性';

  @override
  String get noProps => '暂无可查看的渲染诊断属性。';

  @override
  String get property => '属性';

  @override
  String get copySubtree => '复制组件子树';

  @override
  String get stateInspector => '状态检查器';

  @override
  String get stateInspectorHint => '跟踪 Bloc、Cubit 和 Riverpod';

  @override
  String get stateSearch => '搜索实例、事件或类型…';

  @override
  String get stateCreated => '已创建';

  @override
  String get stateChanged => '状态变化';

  @override
  String get stateEvent => '事件';

  @override
  String get stateDisposed => '已释放';

  @override
  String get stateEmpty => '暂无状态变化';

  @override
  String get stateConnect => '接入 Bloc 或 Riverpod 观察者后，在应用里触发一次状态变化。';

  @override
  String get stateNoResults => '没有匹配的记录';

  @override
  String get stateTimeline => '返回时间线';

  @override
  String get stateInstance => '仅看此实例';

  @override
  String get stateBefore => '变化前';

  @override
  String get stateAfter => '变化后';

  @override
  String get stateDiff => '字段变化';

  @override
  String get stateChangedOnly => '只看变化';

  @override
  String get stateNoChanges => '已采集的字段没有变化。';

  @override
  String get stateMetadata =>
      '仅记录了类型。要对比字段，请通过 StateCollector(snapshot: …) 选择要记录的值。';

  @override
  String get statePartial => '预览受限，部分字段或值已省略。';

  @override
  String get stateFailed => '无法采集所选字段。';

  @override
  String get stateNoBefore => '没有可用的历史快照。';

  @override
  String get stateCleared => '已清空状态记录';

  @override
  String get stateCopy => '复制记录';

  @override
  String get stateCopied => '已复制记录';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class DockLocalizationsZhHant extends DockLocalizationsZh {
  DockLocalizationsZhHant() : super('zh_Hant');

  @override
  String get language => '語言';

  @override
  String get backToTools => '返回工具列表';

  @override
  String get unpinTool => '取消置頂';

  @override
  String get pinTool => '置頂工具';

  @override
  String unpinNamed(String name) {
    return '取消置頂$name';
  }

  @override
  String pinNamed(String name) {
    return '置頂$name';
  }

  @override
  String get closeDock => '關閉 Debug Dock';

  @override
  String get openDock => '開啟 Debug Dock';

  @override
  String get expandDock => '展開 Debug Dock';

  @override
  String get collapseDock => '收合 Debug Dock';

  @override
  String get toggleTheme => '切換 Debug Dock 主題';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS，$count 則未讀錯誤';
  }

  @override
  String get search => '搜尋…';

  @override
  String get searchTools => '搜尋工具、關鍵字或快速操作…';

  @override
  String get all => '全部';

  @override
  String get inspect => '檢查';

  @override
  String get network => '網路';

  @override
  String get logs => '日誌';

  @override
  String get perf => '效能';

  @override
  String get system => '系統';

  @override
  String get quickActions => '快速操作';

  @override
  String get emptyCategory => '此分類尚無工具。';

  @override
  String noTools(String query) {
    return '找不到符合「$query」的工具或操作。';
  }

  @override
  String actionFailed(String name, String error) {
    return '操作「$name」失敗，$error';
  }

  @override
  String get layoutBounds => '佈局邊界';

  @override
  String get slowTwice => '慢放 2 倍';

  @override
  String get touchDots => '觸控點';

  @override
  String get action => '操作';

  @override
  String get dock => '面板';

  @override
  String get exit => '結束';

  @override
  String switchedEnvironment(String name) {
    return '已切換至$name環境';
  }

  @override
  String get console => '主控台';

  @override
  String get consoleHint => '日誌與例外';

  @override
  String get networkHint => 'HTTP、JSON 與 cURL';

  @override
  String get performance => '效能監測';

  @override
  String get performanceHint => '影格耗時與記憶體';

  @override
  String get inspector => '元件檢查器';

  @override
  String get inspectorHint => '邊界與間距';

  @override
  String get loupe => '取色器';

  @override
  String get loupeHint => '擷取螢幕顏色';

  @override
  String get ruler => '對齊尺規';

  @override
  String get rulerHint => '輔助線與格線';

  @override
  String get channels => '平台通道';

  @override
  String get channelsHint => '原生平台呼叫';

  @override
  String get systemEnv => '系統與環境';

  @override
  String get systemEnvHint => '裝置與顯示';

  @override
  String get storage => '儲存空間';

  @override
  String get storageHint => '鍵值與檔案';

  @override
  String get cancel => '取消';

  @override
  String get copy => '複製';

  @override
  String get clear => '清除';

  @override
  String get resetFilters => '重設篩選';

  @override
  String copied(String name) {
    return '已複製 $name';
  }

  @override
  String get valueCopied => '值已複製至剪貼簿';

  @override
  String get none => '無';

  @override
  String get dartToNative => 'Dart → 原生';

  @override
  String get nativeToDart => '原生 → Dart';

  @override
  String get errors => '錯誤';

  @override
  String get channelCleared => '通道日誌已清除';

  @override
  String get filterChannels => '依通道或方法篩選…';

  @override
  String get channelFailed => '通道呼叫失敗';

  @override
  String get copiedError => '錯誤訊息已複製';

  @override
  String get arguments => '引數';

  @override
  String get noArguments => '沒有引數';

  @override
  String get argumentsCopied => '引數已複製';

  @override
  String get result => '結果';

  @override
  String get resultCopied => '結果已複製';

  @override
  String get noChannelMatches => '找不到符合的通道呼叫';

  @override
  String get adjustChannels => '請調整呼叫方向或搜尋內容。';

  @override
  String get emptyChannels => '尚無平台通道訊息';

  @override
  String get captureChannels =>
      '請選擇以下任一方式擷取 MethodChannel 和 BinaryMessenger 呼叫。';

  @override
  String get traceChannel => '1. 追蹤單次 MethodChannel 呼叫';

  @override
  String get traceCopied => '已複製 traceInvoke 程式碼';

  @override
  String get traceAll => '2. 啟動時自動擷取所有 BinaryMessenger 訊息';

  @override
  String get bindingCopied => '已複製 DebugKitWidgetsBinding 程式碼';

  @override
  String get debugLevel => '偵錯';

  @override
  String get infoLevel => '資訊';

  @override
  String get warnLevel => '警告';

  @override
  String get errorLevel => '錯誤';

  @override
  String get fatalLevel => '嚴重';

  @override
  String get logCopied => '日誌已複製';

  @override
  String logsCopied(int count) {
    return '已複製 $count 筆日誌';
  }

  @override
  String get consoleCleared => '主控台日誌已清除';

  @override
  String get regexFilter => '使用正規表示式篩選日誌…';

  @override
  String get filterLogs => '篩選日誌、標籤或堆疊追蹤…';

  @override
  String logCount(int count, int total) {
    return '$count / $total 筆日誌';
  }

  @override
  String get autoScroll => '自動捲動';

  @override
  String get toggleRegex => '切換正規表示式搜尋';

  @override
  String invalidRegex(String message) {
    return '正規表示式無效，$message';
  }

  @override
  String get hideStack => '收合堆疊追蹤';

  @override
  String get stack => '堆疊追蹤';

  @override
  String get regexError => '正規表示式無效';

  @override
  String get fixRegex => '請修正正規表示式或關閉 .* 模式以查看日誌。';

  @override
  String get noLogMatches => '找不到符合的日誌';

  @override
  String get adjustLogs => '請調整日誌層級或搜尋內容。';

  @override
  String get emptyConsole => '主控台尚無日誌';

  @override
  String get consoleHelp =>
      '這裡會自動顯示 debugPrint() 輸出、FlutterError.onError 及未捕捉的平台錯誤。';

  @override
  String replayed(String method, String path) {
    return '已重送 $method $path';
  }

  @override
  String get replayFailed => '重送失敗，請查看最新的網路紀錄。';

  @override
  String get networkCleared => '網路紀錄已清除';

  @override
  String get curlCopied => 'cURL 指令已複製';

  @override
  String get pending => '等待中';

  @override
  String get failed => '失敗';

  @override
  String get filterNetwork => '依網址、方法或狀態篩選…';

  @override
  String get requests => '請求數';

  @override
  String get failures => '失敗數';

  @override
  String get averageLatency => '平均延遲';

  @override
  String get backToList => '返回請求列表';

  @override
  String get overview => '概覽';

  @override
  String get headers => 'HTTP 標頭';

  @override
  String get request => '請求';

  @override
  String get response => '回應';

  @override
  String get copyCurl => '複製 cURL';

  @override
  String confirmReplay(String method, String path) {
    return '要再次傳送 $method $path 嗎？這會送出實際請求，可能重複修改伺服器資料。';
  }

  @override
  String get sendAgain => '再次傳送';

  @override
  String get replaying => '重送中…';

  @override
  String get replay => '重送';

  @override
  String get requestBody => '請求本文';

  @override
  String get noRequestBody => '沒有請求本文';

  @override
  String get responseBody => '回應本文';

  @override
  String get noResponseBody => '沒有回應本文';

  @override
  String get timing => '耗時與大小';

  @override
  String get inFlight => '傳輸中';

  @override
  String get started => '開始時間';

  @override
  String get finishedAt => '完成時間';

  @override
  String get completed => '已完成';

  @override
  String get statusDetails => '狀態與詳細資訊';

  @override
  String get copyUrl => '複製網址';

  @override
  String get urlCopied => '網址已複製';

  @override
  String get state => '狀態';

  @override
  String get statusCode => '狀態碼';

  @override
  String get host => '主機';

  @override
  String get path => '路徑';

  @override
  String queryParameters(int count) {
    return '查詢參數（$count）';
  }

  @override
  String get noQuery => '沒有查詢參數';

  @override
  String get requestHeaders => '請求標頭';

  @override
  String get requestHeadersCopied => '請求標頭已複製';

  @override
  String headerCopied(String name) {
    return '已複製標頭 $name';
  }

  @override
  String get responseHeaders => '回應標頭';

  @override
  String get responseHeadersCopied => '回應標頭已複製';

  @override
  String get textFormat => '文字';

  @override
  String get copyRaw => '複製原文';

  @override
  String get rawCopied => '原始內容已複製';

  @override
  String get searchJson => '搜尋鍵或值…';

  @override
  String get previousJsonMatch => '上一個相符項目';

  @override
  String get nextJsonMatch => '下一個相符項目';

  @override
  String get noJsonMatches => '沒有相符項目';

  @override
  String get expandAllJson => '全部展開';

  @override
  String get collapseAllJson => '全部收合';

  @override
  String get copyJsonKey => '複製鍵';

  @override
  String get copyJsonPath => '複製路徑';

  @override
  String get jsonKeyCopied => '鍵已複製';

  @override
  String get jsonPathCopied => '路徑已複製';

  @override
  String get jsonCopyUnavailable => '無法將此值複製為 JSON，請使用「複製原文」。';

  @override
  String get noNetworkMatches => '找不到符合的請求';

  @override
  String get emptyNetwork => '尚無 HTTP 請求';

  @override
  String get adjustNetwork => '請調整狀態篩選或搜尋內容。';

  @override
  String get networkHelp => '請用 HttpClient 或已連接的 Dio 用戶端傳送請求。';

  @override
  String get liveFps => '即時幀率';

  @override
  String get paused => '已暫停記錄';

  @override
  String samples(int count) {
    return '$count 筆樣本';
  }

  @override
  String get uiThread => 'UI 執行緒';

  @override
  String maxMs(String value) {
    return '最高 $value ms';
  }

  @override
  String get rasterThread => '光柵執行緒';

  @override
  String get memoryRss => '常駐記憶體';

  @override
  String jankCount(int count) {
    return '卡頓 $count 幀';
  }

  @override
  String get frameTimes => '影格耗時趨勢';

  @override
  String get raster => '光柵化';

  @override
  String get jank => '卡頓';

  @override
  String get resume => '繼續';

  @override
  String get pause => '暫停';

  @override
  String get framesPaused => '已暫停影格記錄';

  @override
  String get framesResumed => '已恢復影格記錄';

  @override
  String get memory => '記憶體取樣';

  @override
  String sampled(String value) {
    return '記憶體取樣為 $value MB';
  }

  @override
  String get reset => '重設';

  @override
  String get statsReset => '已重設效能統計';

  @override
  String get performanceOverlay => '效能浮層';

  @override
  String get showGraphs => '顯示 Flutter 原生 GPU 與 UI 影格耗時圖';

  @override
  String get waitingFrames => '正在等待影格耗時資料…';

  @override
  String get memoryStore => '記憶體儲存區';

  @override
  String get duplicateKey => '此鍵已存在，請直接編輯。';

  @override
  String get emptyKey => '鍵名不可為空。';

  @override
  String invalidValue(String type) {
    return '$type 值無效。';
  }

  @override
  String savedKey(String key) {
    return '已儲存「$key」';
  }

  @override
  String deletedKey(String key) {
    return '已刪除「$key」';
  }

  @override
  String deleteFailed(String error) {
    return '刪除失敗，$error';
  }

  @override
  String clearedStore(String name) {
    return '已清除$name';
  }

  @override
  String clearFailed(String error) {
    return '清除失敗，$error';
  }

  @override
  String get sandbox => '沙盒檔案';

  @override
  String get filterStorage => '篩選鍵名或值…';

  @override
  String get addKey => '新增鍵';

  @override
  String get refreshEntries => '重新整理項目';

  @override
  String confirmClear(String name) {
    return '要刪除$name中的所有項目嗎？目前篩選條件以外的項目也會被刪除。';
  }

  @override
  String get deleteAll => '全部刪除';

  @override
  String get clearAll => '全部清除';

  @override
  String get loadingEntries => '正在載入項目…';

  @override
  String emptyStore(String name) {
    return '$name中尚無資料。';
  }

  @override
  String noKeyMatches(String query) {
    return '找不到符合「$query」的鍵。';
  }

  @override
  String get addEntry => '新增項目';

  @override
  String editKey(String key) {
    return '編輯「$key」';
  }

  @override
  String get keyName => '鍵名';

  @override
  String get stringValue => '字串值';

  @override
  String get integerValue => '整數（如 42）';

  @override
  String get decimalValue => '浮點數（如 3.14）';

  @override
  String get save => '儲存';

  @override
  String get copyValue => '複製值';

  @override
  String copiedKey(String key) {
    return '已複製「$key」';
  }

  @override
  String confirmDelete(String key, String name) {
    return '要從$name中刪除「$key」嗎？';
  }

  @override
  String get delete => '刪除';

  @override
  String get deleteKey => '刪除鍵';

  @override
  String get noWebSandbox => '網頁版不支援瀏覽沙盒檔案。';

  @override
  String sandboxCount(int count, int limit) {
    return '沙盒根目錄（$count/$limit）';
  }

  @override
  String get refreshFiles => '重新整理檔案';

  @override
  String get scanning => '正在掃描沙盒目錄…';

  @override
  String get emptySandbox => '找不到沙盒檔案。';

  @override
  String get directory => '目錄';

  @override
  String get visualSettings => '顯示與動畫';

  @override
  String get touchIndicators => '觸控指示器';

  @override
  String get touchHelp => '即時顯示觸控位置與座標';

  @override
  String get boundsHelp => '繪製 Flutter 元件的佈局邊框';

  @override
  String get repaint => '重繪彩虹';

  @override
  String get repaintHelp => '每次重繪圖層時切換邊框顏色';

  @override
  String get nativeOverlay => '原生效能浮層';

  @override
  String get overlayHelp => '疊加 GPU 與 UI 影格耗時圖表';

  @override
  String get slowAnimations => '動畫慢放';

  @override
  String get textScale => '應用程式文字縮放';

  @override
  String get hostDefault => '跟隨應用程式';

  @override
  String get hostBrightness => '應用程式明暗模式';

  @override
  String get light => '淺色';

  @override
  String get dark => '深色';

  @override
  String get dockTheme => 'Debug Dock 主題';

  @override
  String get resetFlags => '重設執行階段設定';

  @override
  String get flagsReset => '已重設所有執行階段設定';

  @override
  String get environments => '切換環境';

  @override
  String get deviceMetrics => '裝置與螢幕資訊';

  @override
  String get active => '使用中';

  @override
  String get run => '執行';

  @override
  String get browser => '瀏覽器';

  @override
  String get os => '作業系統';

  @override
  String get osVersion => '系統版本';

  @override
  String get dartVersion => 'Dart 版本';

  @override
  String get logicalSize => '邏輯尺寸';

  @override
  String get physicalSize => '實體尺寸';

  @override
  String get pixelRatio => '像素比 (DPR)';

  @override
  String get refreshRate => '更新率';

  @override
  String get unknown => '未知';

  @override
  String get viewPadding => '檢視安全邊距';

  @override
  String get viewInsets => '檢視遮擋邊距';

  @override
  String get leftAxis => '左';

  @override
  String get rightAxis => '右';

  @override
  String get topAxis => '上';

  @override
  String get bottomAxis => '下';

  @override
  String get gridOff => '格線關閉';

  @override
  String gridSize(int step) {
    return '格線 ${step}px';
  }

  @override
  String snapped(String name) {
    return '吸附至 $name';
  }

  @override
  String get moveDown => '將卡片移至底部';

  @override
  String get moveUp => '將卡片移至頂部';

  @override
  String get closeRuler => '關閉對齊尺規';

  @override
  String get snap => '吸附';

  @override
  String get safeArea => '安全區域';

  @override
  String topPadding(String value) {
    return '頂部 $value';
  }

  @override
  String bottomPadding(String value) {
    return '底部 $value';
  }

  @override
  String get hostNotReady => '應用程式畫面尚未就緒。';

  @override
  String get hostUnavailable => '無法取得應用程式畫面。';

  @override
  String get bufferUnavailable => '無法讀取像素緩衝區。';

  @override
  String frameCaptured(int width, int height) {
    return '已擷取 $width×$height 畫面';
  }

  @override
  String get captureFailed => '畫面擷取失敗，請點選「重新整理」重試。';

  @override
  String get capturing => '正在擷取…';

  @override
  String get pickColor => '點選或拖曳取色';

  @override
  String luminance(int percent, String tone) {
    return '亮度 $percent% · $tone';
  }

  @override
  String get closeLoupe => '關閉取色器';

  @override
  String get copyHex => '複製 HEX';

  @override
  String get copyColor => '複製 Color(...)';

  @override
  String get refresh => '重新整理';

  @override
  String get recent => '最近取色';

  @override
  String get refCleared => '已清除參考點 A';

  @override
  String pinnedRef(String name) {
    return '已將 $name 設為參考點 A';
  }

  @override
  String get tapWidget => '點選應用程式元件';

  @override
  String refName(String name) {
    return '參考 $name';
  }

  @override
  String get referenceA => '參考點 A';

  @override
  String get closeInspector => '關閉元件檢查器';

  @override
  String get inspectHelp => '在應用程式中點選或拖曳，查看元件邊界與間距。';

  @override
  String get size => '尺寸';

  @override
  String get origin => '原點';

  @override
  String get render => '算繪物件';

  @override
  String get clearRef => '清除參考點';

  @override
  String get pinRef => '固定參考點';

  @override
  String get copyType => '複製類型';

  @override
  String get chainProps => '元件鏈與屬性';

  @override
  String filterAncestors(int count) {
    return '篩選上層元件（$count）…';
  }

  @override
  String get noAncestors => '找不到符合的上層元件。';

  @override
  String get renderProps => '算繪屬性';

  @override
  String get noProps => '尚無可檢視的算繪診斷屬性。';

  @override
  String get property => '屬性';

  @override
  String get copySubtree => '複製元件子樹';

  @override
  String get stateInspector => '狀態檢查器';

  @override
  String get stateInspectorHint => '追蹤 Bloc、Cubit 和 Riverpod';

  @override
  String get stateSearch => '搜尋實例、事件或類型…';

  @override
  String get stateCreated => '已建立';

  @override
  String get stateChanged => '狀態變更';

  @override
  String get stateEvent => '事件';

  @override
  String get stateDisposed => '已釋放';

  @override
  String get stateEmpty => '尚無狀態變更';

  @override
  String get stateConnect => '接上 Bloc 或 Riverpod 觀察者後，在應用程式中觸發狀態變更。';

  @override
  String get stateNoResults => '沒有符合的記錄';

  @override
  String get stateTimeline => '返回時間軸';

  @override
  String get stateInstance => '僅顯示此實例';

  @override
  String get stateBefore => '變更前';

  @override
  String get stateAfter => '變更後';

  @override
  String get stateDiff => '欄位變更';

  @override
  String get stateChangedOnly => '僅顯示變更';

  @override
  String get stateNoChanges => '已擷取的欄位沒有變更。';

  @override
  String get stateMetadata =>
      '僅記錄類型。若要比較欄位，請透過 StateCollector(snapshot: …) 選擇要記錄的值。';

  @override
  String get statePartial => '預覽受限，部分欄位或值已省略。';

  @override
  String get stateFailed => '無法擷取所選欄位。';

  @override
  String get stateNoBefore => '沒有可用的先前快照。';

  @override
  String get stateCleared => '已清除狀態記錄';

  @override
  String get stateCopy => '複製記錄';

  @override
  String get stateCopied => '已複製記錄';
}
