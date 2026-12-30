# FOUNDATION-AUTH

2026-12-18: 아래는 기반 보존 당시의 기록이다. 현재 로그아웃 연결 및 Google
계약은 [OAuth 재개 현황](oauth-android-integration.md)을 기준으로 확인한다.

기존 로컬 구현을 최신 develop에 재사용했다. AuthRuntime의 재발급 콜백은 별도
공개 Client를 사용하는 AuthRepository의 `PUT /api/v1/auth/reissue`에 연결했다.
실제 OAuth 설정과 토큰은 미수신이므로 실서버 재발급 성공은 미검증이다.
서버 로그아웃 Endpoint는 이번에 연결하지 않으며 API 완료율을 변경하지 않는다.

## 저장과 세션 경계

- flutter_secure_storage 11.2.0의 Android 보안 저장소를 사용한다. Access/Refresh
  두 값을 하나의 암호화 항목 `tail.auth.tokens.v1`로 저장해 절반만 갱신되지 않게 한다.
- 저장 실패/손상 시 plaintext나 SharedPreferences로 fallback하지 않는다.
  TokenPair·ApiException의 문자열에도 토큰·요청·서버 메시지를 출력하지 않는다.
- clear는 해당 토큰 키만 삭제한다. deleteAll, DB/사진 삭제, UI 강제 이동은 없다.
- 자동 백업으로 암호화 항목이 이동되는 문제를 피하기 위해 Android allowBackup을
  false로 설정했다. 향후 비인증 데이터 백업 정책은 별도 제품 검토 대상이다.
- AuthSession의 저장 I/O를 직렬화하고 로그인·로그아웃의 identity fence와 토큰
  rotation version을 분리한다. logout 중 늦은 refresh가 도착해도 세션이 복원되지 않는다.
  다른 계정으로 바뀐 뒤 이전 요청/응답이 새 계정으로 재시도되거나 전달되지 않게 한다.

## Interceptor

`createAuthenticatedApiClient`에 AuthSession을 명시적으로 주입한다. 기존 기본
ApiClient, LoginScreen과 모든 UI Preview는 이 인증 구성을 자동 사용하지 않는다.
인증이 필요한 요청만 토큰을 붙인다. 공개 요청은 skipAuthentication extra 또는
별도 기본 ApiClient를 사용한다. 공개 오류로 다른 세션을 만료시키지 않는다.

동시 401은 세션별 단일 refresh Future를 공유한다. 이미 갱신된 토큰 버전이면
늦은 401도 같은 결과를 재사용한다. 원래 요청은 최대 한 번만 재시도한다.
재시도도 401이거나 refresh가 401이면 토큰을 삭제하고 onExpired를 한 번 알린다.
네트워크/서버 일시 장애는 저장된 refresh token을 지우지 않는다.
FormData/Stream은 자동 재전송하지 않으며 Repository에서 새 본문을 만들어야 한다.

RefreshTokens 콜백은 AuthRepository.reissue를 사용한다. 같은 인증 Client를 다시
호출하지 않고 별도 비인증 ApiClient를 사용한다.
성공은 TokenPair, 실패는 기존 ApiException 계약으로 전달한다.
토큰 만료 시각/JWT 구조를 추측하거나 기기 시계로 임의 파싱하지 않는다.

## 검증 범위

합성 메모리 어댑터·mock 보안 저장소로 원자적 쌍 저장, 키 범위 삭제, single-flight,
늦은 401, 최대 재시도, 로그아웃/계정 전환 경쟁 상태, 익명 요청, 늦은 응답 차단을
확인한다. 테스트 값은 실제 계정/토큰이 아니다. 실제 OAuth, refresh Endpoint,
Android Keystore 기기 동작과 운영 통신은 별도 검증 전까지 미완료다.

참고: https://pub.dev/packages/flutter_secure_storage/versions/11.2.0
