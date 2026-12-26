// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class DockLocalizationsKo extends DockLocalizations {
  DockLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get language => '언어';

  @override
  String get backToTools => '도구로 돌아가기';

  @override
  String get unpinTool => '도구 고정 해제';

  @override
  String get pinTool => '도구 고정';

  @override
  String unpinNamed(String name) {
    return '$name 고정 해제';
  }

  @override
  String pinNamed(String name) {
    return '$name 고정';
  }

  @override
  String get closeDock => 'Debug Dock 닫기';

  @override
  String get openDock => 'Debug Dock 열기';

  @override
  String get expandDock => 'Debug Dock 펼치기';

  @override
  String get collapseDock => 'Debug Dock 접기';

  @override
  String get toggleTheme => 'Debug Dock 테마 전환';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS, 읽지 않은 오류 $count개';
  }

  @override
  String get search => '검색…';

  @override
  String get searchTools => '도구, 키워드, 빠른 작업 검색…';

  @override
  String get all => '전체';

  @override
  String get inspect => '검사';

  @override
  String get network => '네트워크';

  @override
  String get logs => '로그';

  @override
  String get perf => '성능';

  @override
  String get system => '시스템';

  @override
  String get quickActions => '빠른 작업';

  @override
  String get emptyCategory => '이 카테고리에 등록된 도구가 없습니다.';

  @override
  String noTools(String query) {
    return '“$query”와 일치하는 도구나 작업이 없습니다.';
  }

  @override
  String actionFailed(String name, String error) {
    return '“$name” 작업 실패 ($error)';
  }

  @override
  String get layoutBounds => '레이아웃 경계';

  @override
  String get slowTwice => '0.5배속';

  @override
  String get touchDots => '터치 지점';

  @override
  String get action => '작업';

  @override
  String get dock => '패널';

  @override
  String get exit => '종료';

  @override
  String switchedEnvironment(String name) {
    return '$name 환경으로 전환했습니다';
  }

  @override
  String get console => '콘솔';

  @override
  String get consoleHint => '로그 및 예외';

  @override
  String get networkHint => 'HTTP, JSON 및 cURL';

  @override
  String get performance => '성능';

  @override
  String get performanceHint => '프레임 시간 및 메모리';

  @override
  String get inspector => '위젯 검사기';

  @override
  String get inspectorHint => '경계 및 간격';

  @override
  String get loupe => '색상 추출기';

  @override
  String get loupeHint => '화면에서 색상 선택';

  @override
  String get ruler => '정렬 눈금자';

  @override
  String get rulerHint => '안내선 및 격자';

  @override
  String get channels => '채널';

  @override
  String get channelsHint => '플랫폼 호출';

  @override
  String get systemEnv => '시스템 및 환경';

  @override
  String get systemEnvHint => '기기 및 디스플레이';

  @override
  String get storage => '저장소';

  @override
  String get storageHint => '키, 값 및 파일';

  @override
  String get cancel => '취소';

  @override
  String get copy => '복사';

  @override
  String get clear => '지우기';

  @override
  String get resetFilters => '필터 초기화';

  @override
  String copied(String name) {
    return '$name 복사됨';
  }

  @override
  String get valueCopied => '클립보드에 값 복사됨';

  @override
  String get none => '없음';

  @override
  String get dartToNative => 'Dart → 네이티브';

  @override
  String get nativeToDart => '네이티브 → Dart';

  @override
  String get errors => '오류';

  @override
  String get channelCleared => '채널 로그를 지웠습니다';

  @override
  String get filterChannels => '채널 또는 메서드로 필터링…';

  @override
  String get channelFailed => '채널 호출 실패';

  @override
  String get copiedError => '오류 메시지 복사됨';

  @override
  String get arguments => '인수';

  @override
  String get noArguments => '인수 없음';

  @override
  String get argumentsCopied => '인수 복사됨';

  @override
  String get result => '결과';

  @override
  String get resultCopied => '결과 복사됨';

  @override
  String get noChannelMatches => '일치하는 채널 호출이 없습니다';

  @override
  String get adjustChannels => '호출 방향이나 검색어를 변경해 보세요.';

  @override
  String get emptyChannels => '아직 플랫폼 채널 메시지가 없습니다';

  @override
  String get captureChannels =>
      '아래 방법 중 하나로 MethodChannel 및 BinaryMessenger 호출을 기록하세요.';

  @override
  String get traceChannel => '1. 개별 MethodChannel 호출 추적';

  @override
  String get traceCopied => 'traceInvoke 코드 복사됨';

  @override
  String get traceAll => '2. 시작 시 모든 BinaryMessenger 메시지 자동 기록';

  @override
  String get bindingCopied => 'DebugKitWidgetsBinding 코드 복사됨';

  @override
  String get debugLevel => '디버그';

  @override
  String get infoLevel => '정보';

  @override
  String get warnLevel => '경고';

  @override
  String get errorLevel => '오류';

  @override
  String get fatalLevel => '치명적';

  @override
  String get logCopied => '로그 복사됨';

  @override
  String logsCopied(int count) {
    return '로그 $count개 복사됨';
  }

  @override
  String get consoleCleared => '콘솔 로그를 지웠습니다';

  @override
  String get regexFilter => '정규식으로 로그 필터링…';

  @override
  String get filterLogs => '로그, 태그, 스택 추적 필터링…';

  @override
  String logCount(int count, int total) {
    return '로그 $count/$total개';
  }

  @override
  String get autoScroll => '자동 스크롤';

  @override
  String get toggleRegex => '정규식 검색 전환';

  @override
  String invalidRegex(String message) {
    return '잘못된 정규식 ($message)';
  }

  @override
  String get hideStack => '스택 추적 숨기기';

  @override
  String get stack => '스택 추적';

  @override
  String get regexError => '잘못된 정규식';

  @override
  String get fixRegex => '정규식을 수정하거나 .* 모드를 꺼서 로그를 확인하세요.';

  @override
  String get noLogMatches => '일치하는 로그가 없습니다';

  @override
  String get adjustLogs => '로그 수준이나 검색어를 변경해 보세요.';

  @override
  String get emptyConsole => '콘솔이 비어 있습니다';

  @override
  String get consoleHelp =>
      'debugPrint(), FlutterError.onError 및 처리되지 않은 플랫폼 오류가 자동으로 표시됩니다.';

  @override
  String replayed(String method, String path) {
    return '$method $path 재전송 완료';
  }

  @override
  String get replayFailed => '재전송에 실패했습니다. 새 네트워크 기록을 확인하세요.';

  @override
  String get networkCleared => '네트워크 기록을 지웠습니다';

  @override
  String get curlCopied => 'cURL 명령 복사됨';

  @override
  String get pending => '대기 중';

  @override
  String get failed => '실패';

  @override
  String get filterNetwork => 'URL, 메서드 또는 상태 필터링…';

  @override
  String get requests => '요청';

  @override
  String get failures => '실패';

  @override
  String get averageLatency => '평균 지연';

  @override
  String get backToList => '요청 목록으로 돌아가기';

  @override
  String get overview => '개요';

  @override
  String get headers => '헤더';

  @override
  String get request => '요청';

  @override
  String get response => '응답';

  @override
  String get copyCurl => 'cURL 복사';

  @override
  String confirmReplay(String method, String path) {
    return '$method $path을(를) 다시 보낼까요? 실제 요청이 전송되어 서버에서 같은 변경이 반복될 수 있습니다.';
  }

  @override
  String get sendAgain => '다시 보내기';

  @override
  String get replaying => '재전송 중…';

  @override
  String get replay => '재전송';

  @override
  String get requestBody => '요청 본문';

  @override
  String get noRequestBody => '요청 본문 없음';

  @override
  String get responseBody => '응답 본문';

  @override
  String get noResponseBody => '응답 본문 없음';

  @override
  String get timing => '시간 및 크기';

  @override
  String get inFlight => '전송 중';

  @override
  String get started => '시작';

  @override
  String get finishedAt => '완료 시각';

  @override
  String get completed => '완료';

  @override
  String get statusDetails => '상태 및 세부 정보';

  @override
  String get copyUrl => 'URL 복사';

  @override
  String get urlCopied => 'URL 복사됨';

  @override
  String get state => '상태';

  @override
  String get statusCode => '상태 코드';

  @override
  String get host => '호스트';

  @override
  String get path => '경로';

  @override
  String queryParameters(int count) {
    return '쿼리 매개변수 ($count)';
  }

  @override
  String get noQuery => '쿼리 매개변수 없음';

  @override
  String get requestHeaders => '요청 헤더';

  @override
  String get requestHeadersCopied => '요청 헤더 복사됨';

  @override
  String headerCopied(String name) {
    return '$name 헤더 복사됨';
  }

  @override
  String get responseHeaders => '응답 헤더';

  @override
  String get responseHeadersCopied => '응답 헤더 복사됨';

  @override
  String get textFormat => '텍스트';

  @override
  String get copyRaw => '원문 복사';

  @override
  String get rawCopied => '원본 데이터 복사됨';

  @override
  String get searchJson => '키 또는 값 검색…';

  @override
  String get previousJsonMatch => '이전 검색 결과';

  @override
  String get nextJsonMatch => '다음 검색 결과';

  @override
  String get noJsonMatches => '검색 결과 없음';

  @override
  String get expandAllJson => '모두 펼치기';

  @override
  String get collapseAllJson => '모두 접기';

  @override
  String get copyJsonKey => '키 복사';

  @override
  String get copyJsonPath => '경로 복사';

  @override
  String get jsonKeyCopied => '키 복사됨';

  @override
  String get jsonPathCopied => '경로 복사됨';

  @override
  String get jsonCopyUnavailable => '이 값을 JSON으로 복사할 수 없습니다. ‘원문 복사’를 사용하세요.';

  @override
  String get noNetworkMatches => '일치하는 요청이 없습니다';

  @override
  String get emptyNetwork => '아직 HTTP 요청이 없습니다';

  @override
  String get adjustNetwork => '상태 필터나 검색어를 변경하세요.';

  @override
  String get networkHelp => 'HttpClient 또는 연결된 Dio 클라이언트로 요청을 보내세요.';

  @override
  String get liveFps => '실시간 FPS';

  @override
  String get paused => '기록 일시 정지';

  @override
  String samples(int count) {
    return '샘플 $count개';
  }

  @override
  String get uiThread => 'UI 스레드';

  @override
  String maxMs(String value) {
    return '최대 $value ms';
  }

  @override
  String get rasterThread => '래스터 스레드';

  @override
  String get memoryRss => 'RSS 메모리';

  @override
  String jankCount(int count) {
    return '느린 프레임 $count개';
  }

  @override
  String get frameTimes => '프레임 시간 추이';

  @override
  String get raster => '래스터';

  @override
  String get jank => '지연';

  @override
  String get resume => '재개';

  @override
  String get pause => '일시 정지';

  @override
  String get framesPaused => '프레임 기록을 일시 정지했습니다';

  @override
  String get framesResumed => '프레임 기록을 재개했습니다';

  @override
  String get memory => '메모리';

  @override
  String sampled(String value) {
    return '측정된 메모리 $value MB';
  }

  @override
  String get reset => '초기화';

  @override
  String get statsReset => '성능 통계를 초기화했습니다';

  @override
  String get performanceOverlay => '성능 오버레이';

  @override
  String get showGraphs => 'Flutter 기본 GPU 및 UI 프레임 그래프 표시';

  @override
  String get waitingFrames => '프레임 시간 데이터 대기 중…';

  @override
  String get memoryStore => '메모리 저장소';

  @override
  String get duplicateKey => '이미 존재하는 키입니다. 직접 편집하세요.';

  @override
  String get emptyKey => '키를 입력하세요.';

  @override
  String invalidValue(String type) {
    return '잘못된 $type 값입니다.';
  }

  @override
  String savedKey(String key) {
    return '“$key” 저장됨';
  }

  @override
  String deletedKey(String key) {
    return '“$key” 삭제됨';
  }

  @override
  String deleteFailed(String error) {
    return '삭제 실패 ($error)';
  }

  @override
  String clearedStore(String name) {
    return '$name 비움';
  }

  @override
  String clearFailed(String error) {
    return '비우기 실패 ($error)';
  }

  @override
  String get sandbox => '샌드박스 파일';

  @override
  String get filterStorage => '키 또는 값으로 필터링…';

  @override
  String get addKey => '키 추가';

  @override
  String get refreshEntries => '항목 새로고침';

  @override
  String confirmClear(String name) {
    return '$name의 모든 항목을 삭제할까요? 현재 필터에서 제외된 항목도 삭제됩니다.';
  }

  @override
  String get deleteAll => '모두 삭제';

  @override
  String get clearAll => '모두 비우기';

  @override
  String get loadingEntries => '항목 로드 중…';

  @override
  String emptyStore(String name) {
    return '$name에 저장된 키가 없습니다.';
  }

  @override
  String noKeyMatches(String query) {
    return '“$query”와 일치하는 키가 없습니다.';
  }

  @override
  String get addEntry => '항목 추가';

  @override
  String editKey(String key) {
    return '“$key” 편집';
  }

  @override
  String get keyName => '키 이름';

  @override
  String get stringValue => '문자열 값';

  @override
  String get integerValue => '정수 (예 42)';

  @override
  String get decimalValue => '실수 (예 3.14)';

  @override
  String get save => '저장';

  @override
  String get copyValue => '값 복사';

  @override
  String copiedKey(String key) {
    return '“$key” 복사됨';
  }

  @override
  String confirmDelete(String key, String name) {
    return '$name에서 “$key”을(를) 삭제할까요?';
  }

  @override
  String get delete => '삭제';

  @override
  String get deleteKey => '키 삭제';

  @override
  String get noWebSandbox => '웹에서는 샌드박스 파일을 볼 수 없습니다.';

  @override
  String sandboxCount(int count, int limit) {
    return '샌드박스 최상위 항목 ($count/$limit)';
  }

  @override
  String get refreshFiles => '파일 새로고침';

  @override
  String get scanning => '샌드박스 폴더 검색 중…';

  @override
  String get emptySandbox => '샌드박스 파일이 없습니다.';

  @override
  String get directory => '폴더';

  @override
  String get visualSettings => '화면 및 애니메이션';

  @override
  String get touchIndicators => '터치 표시';

  @override
  String get touchHelp => '실시간 터치 위치와 좌표 표시';

  @override
  String get boundsHelp => 'Flutter 위젯 레이아웃 경계 표시';

  @override
  String get repaint => '다시 그리기 색상 표시';

  @override
  String get repaintHelp => '레이어를 다시 그릴 때마다 테두리 색상 변경';

  @override
  String get nativeOverlay => '기본 성능 오버레이';

  @override
  String get overlayHelp => 'GPU 및 UI 막대그래프 표시';

  @override
  String get slowAnimations => '애니메이션 느리게';

  @override
  String get textScale => '앱 글자 크기';

  @override
  String get hostDefault => '앱 기본값';

  @override
  String get hostBrightness => '앱 화면 모드';

  @override
  String get light => '라이트';

  @override
  String get dark => '다크';

  @override
  String get dockTheme => 'Debug Dock 테마';

  @override
  String get resetFlags => '모든 설정 초기화';

  @override
  String get flagsReset => '모든 런타임 설정을 초기화했습니다';

  @override
  String get environments => '환경 전환';

  @override
  String get deviceMetrics => '기기 및 화면 정보';

  @override
  String get active => '사용 중';

  @override
  String get run => '실행';

  @override
  String get browser => '브라우저';

  @override
  String get os => '운영체제';

  @override
  String get osVersion => 'OS 버전';

  @override
  String get dartVersion => 'Dart 버전';

  @override
  String get logicalSize => '논리적 크기';

  @override
  String get physicalSize => '물리적 크기';

  @override
  String get pixelRatio => '픽셀 비율 (DPR)';

  @override
  String get refreshRate => '주사율';

  @override
  String get unknown => '알 수 없음';

  @override
  String get viewPadding => '화면 여백';

  @override
  String get viewInsets => '가려진 영역';

  @override
  String get leftAxis => '좌';

  @override
  String get rightAxis => '우';

  @override
  String get topAxis => '상';

  @override
  String get bottomAxis => '하';

  @override
  String get gridOff => '격자 끔';

  @override
  String gridSize(int step) {
    return '격자 ${step}px';
  }

  @override
  String snapped(String name) {
    return '$name에 맞춤';
  }

  @override
  String get moveDown => '카드를 아래로 이동';

  @override
  String get moveUp => '카드를 위로 이동';

  @override
  String get closeRuler => '정렬 눈금자 닫기';

  @override
  String get snap => '맞춤';

  @override
  String get safeArea => '안전 영역';

  @override
  String topPadding(String value) {
    return '위 $value';
  }

  @override
  String bottomPadding(String value) {
    return '아래 $value';
  }

  @override
  String get hostNotReady => '앱 화면이 아직 준비되지 않았습니다.';

  @override
  String get hostUnavailable => '앱 화면을 가져올 수 없습니다.';

  @override
  String get bufferUnavailable => '픽셀 버퍼를 읽을 수 없습니다.';

  @override
  String frameCaptured(int width, int height) {
    return '$width×$height 프레임 캡처 완료';
  }

  @override
  String get captureFailed => '캡처하지 못했습니다. 새로고침을 눌러 다시 시도하세요.';

  @override
  String get capturing => '캡처 중…';

  @override
  String get pickColor => '탭하거나 드래그하여 색상 추출';

  @override
  String luminance(int percent, String tone) {
    return '휘도 $percent% · $tone';
  }

  @override
  String get closeLoupe => '색상 추출기 닫기';

  @override
  String get copyHex => 'HEX 복사';

  @override
  String get copyColor => 'Color(...) 복사';

  @override
  String get refresh => '새로고침';

  @override
  String get recent => '최근 색상';

  @override
  String get refCleared => '기준 A 해제됨';

  @override
  String pinnedRef(String name) {
    return '$name을(를) 기준 A로 고정했습니다';
  }

  @override
  String get tapWidget => '앱 위젯 탭';

  @override
  String refName(String name) {
    return '기준 $name';
  }

  @override
  String get referenceA => '기준 A';

  @override
  String get closeInspector => '위젯 검사기 닫기';

  @override
  String get inspectHelp => '앱을 탭하거나 드래그해 레이아웃 경계와 간격을 확인하세요.';

  @override
  String get size => '크기';

  @override
  String get origin => '원점';

  @override
  String get render => '렌더링';

  @override
  String get clearRef => '기준 해제';

  @override
  String get pinRef => '기준 고정';

  @override
  String get copyType => '유형 복사';

  @override
  String get chainProps => '위젯 계층 및 속성';

  @override
  String filterAncestors(int count) {
    return '상위 위젯 필터링 ($count)…';
  }

  @override
  String get noAncestors => '일치하는 상위 요소가 없습니다.';

  @override
  String get renderProps => '렌더링 속성';

  @override
  String get noProps => '표시할 렌더링 진단 속성이 없습니다.';

  @override
  String get property => '속성';

  @override
  String get copySubtree => '위젯 하위 트리 복사';

  @override
  String get stateInspector => '상태 검사기';

  @override
  String get stateInspectorHint => 'Bloc, Cubit 및 Riverpod';

  @override
  String get stateSearch => '인스턴스, 이벤트 또는 타입 검색…';

  @override
  String get stateCreated => '생성됨';

  @override
  String get stateChanged => '변경됨';

  @override
  String get stateEvent => '이벤트';

  @override
  String get stateDisposed => '해제됨';

  @override
  String get stateEmpty => '아직 상태 변경이 없습니다';

  @override
  String get stateConnect => 'Bloc 또는 Riverpod 옵저버를 추가한 후 앱을 사용해 보세요.';

  @override
  String get stateNoResults => '일치하는 기록이 없습니다';

  @override
  String get stateTimeline => '타임라인으로 돌아가기';

  @override
  String get stateInstance => '이 인스턴스만 보기';

  @override
  String get stateBefore => '이전';

  @override
  String get stateAfter => '이후';

  @override
  String get stateDiff => '필드 변경 사항';

  @override
  String get stateChangedOnly => '변경 사항만';

  @override
  String get stateNoChanges => '기록한 필드에 변경 사항이 없습니다.';

  @override
  String get stateMetadata =>
      '타입만 기록했습니다. 값을 비교하려면 StateCollector(snapshot: …)에서 필드를 선택하세요.';

  @override
  String get statePartial => '미리보기에서 일부 필드 또는 값을 생략했습니다.';

  @override
  String get stateFailed => '선택한 필드를 기록할 수 없습니다.';

  @override
  String get stateNoBefore => '신뢰할 수 있는 이전 스냅샷이 없습니다.';

  @override
  String get stateCleared => '상태 기록을 지웠습니다';

  @override
  String get stateCopy => '기록 복사';

  @override
  String get stateCopied => '기록을 복사했습니다';
}
