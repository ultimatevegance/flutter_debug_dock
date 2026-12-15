// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class DemoLocalizationsKo extends DemoLocalizations {
  DemoLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get language => '언어';

  @override
  String get development => '개발';

  @override
  String get developmentHint => '로컬 모의 API 및 상세 로그';

  @override
  String get staging => '스테이징';

  @override
  String get stagingHint => '출시 전 테스트 환경';

  @override
  String get production => '프로덕션';

  @override
  String get productionHint => '읽기 전용 프로덕션 카나리';

  @override
  String get prefs => '앱 설정';

  @override
  String get intro => '예제를 실행한 다음 패널 열기를 눌러 결과를 확인하세요.';

  @override
  String requestError(String method, String error) {
    return '$method 오류 ($error)';
  }

  @override
  String captured(String request) {
    return '$request (기록됨)';
  }

  @override
  String get logsEmitted => '스택 추적을 포함해 로그 4개를 출력했습니다';

  @override
  String get channelsRecorded => '플랫폼 채널 이벤트 2개를 기록했습니다';

  @override
  String get jankSimulated => '약 48ms의 프레임 지연을 재현했습니다';

  @override
  String switched(String name) {
    return '$name 환경으로 전환했습니다';
  }

  @override
  String get sendExamples => '예제 요청 전송';

  @override
  String get sendExamplesHint => 'Dio로 GET 200 및 500 오류 재현';

  @override
  String get sendLog => '예제 오류 로그 출력';

  @override
  String get sendLogHint => '경고 및 오류 스택 추적 기록';

  @override
  String get lab => 'Debug Dock 실험실';

  @override
  String get open => '패널 열기';

  @override
  String environment(String name) {
    return '환경 · $name';
  }

  @override
  String get requests => '네트워크 요청';

  @override
  String get requestsHint => '주문 성공, 느린 요청, 결제 실패를 오프라인으로 테스트해 보세요.';

  @override
  String get order => 'POST 201 주문';

  @override
  String get slow => '지연 320ms';

  @override
  String get postError => 'POST 500 오류';

  @override
  String get diagnostics => '로그, 채널 및 느린 프레임';

  @override
  String get diagnosticsHint =>
      '다양한 수준의 로그와 MethodChannel 호출, UI 프레임 지연을 생성합니다.';

  @override
  String get emitLogs => '콘솔 로그 출력';

  @override
  String get recordCalls => '채널 호출 기록';

  @override
  String get triggerJank => '48ms 지연 재현';

  @override
  String get inspect => '색상 및 간격 검사';

  @override
  String get inspectHint => '아래 색상에서 색상 추출기, 위젯 검사기, 정렬 눈금자를 사용해 보세요.';

  @override
  String get blue => '파랑';

  @override
  String get violet => '보라';

  @override
  String get emerald => '초록';

  @override
  String get amber => '호박색';

  @override
  String get crimson => '진홍';

  @override
  String get boxA => '대상 A\n고정 후 측정';

  @override
  String get boxB => '대상 B\n간격 24px';

  @override
  String get stateTitle => '상태 변경';

  @override
  String get stateHint => '상품 추가, 쿠폰 전환 또는 결제 실패를 시도한 후 패널에서 변경 사항을 확인하세요.';

  @override
  String get stateCart => '상품 추가';

  @override
  String get stateCoupon => '쿠폰 전환';

  @override
  String get stateCheckout => '결제';

  @override
  String get stateOpen => '상태 검사기';
}
