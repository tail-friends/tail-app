# FOUNDATION-NETWORK

이 작업은 Dio 기반 공통 전송 계층이다. 종 목록 등 69개 Endpoint, OAuth 로그인,
토큰 저장/재발급, 실제 사용자 데이터와 UI/Preview 연결은 구현하지 않는다.
진행률 카탈로그를 변경하거나 API 완료 개수를 올리지 않는다.

## 환경 설정

`ApiConfiguration.fromEnvironment()`는 다음 Dart define을 읽는다.

- `TAIL_API_ENV`: `development` 또는 `production`을 명시한다.
- `TAIL_API_DEV_URL`: 팀이 승인한 개발 서버 origin.
- `TAIL_API_PROD_URL`: 팀이 승인한 운영 서버 origin(HTTPS 필수).

URL은 호스트/포트까지의 origin이며 `/api/v1` 같은 path, userInfo, query,
fragment를 넣지 않는다. Endpoint 경로는 클라이언트 호출 때 `/api/v1/...`로
전달한다. 서버 주소를 임의로 정하지 않으며 값이 없으면 구성 오류를 낸다.
현재 앱 시작점에서 이 팩토리를 호출하지 않으므로 define 없이도 기존 로그인과
Debug Preview가 유지된다.

개발용 HTTP는 Dart 설정에서만 허용한다. Android의 전역 cleartext/TLS 정책이나
인증서 검증을 완화하지 않는다. 팀이 승인한 HTTPS 개발 서버를 우선 사용하고,
로컬 HTTP가 필요하면 실제 호스트가 확정된 뒤 Debug 전용 정책을 별도 검토한다.
main AndroidManifest에 INTERNET 일반 권한을 추가했으며 런타임 권한 요청은 없다.

## 전송·응답

- Dio 5.11.1을 고정하고 잠금 파일을 저장한다. 다른 기존 패키지는 업그레이드하지 않았다.
- `ApiClient.request<T>`는 method/data/query와 호출자가 제공한 DTO decoder를 받는다.
- 서버 `ApiResponse`의 success/data/error를 검증한다. 204는 JSON을 디코딩하지 않는다.
- 실패 시 `ServerApiError.code/message` 및 top-level data를 보존한다.
  `DUPLICATE_CLIENT_ID`에 포함된 기존 기록 ID도 버리지 않는다.
- ErrorCode는 문자열로 전달하므로 새 서버 코드도 유실하지 않는다. HTTP 상태와
  네트워크 오류는 별도로 유지하며 401은 `isUnauthorized`로 확인할 수 있다.
- connection/send/receive/transform timeout, 취소, 접속 실패, TLS 인증서 오류,
  HTTP 비정상 응답, JSON/DTO 형식 오류를 구분한다.
- `requestBytes`는 지정한 MIME의 CSV/PDF byte 응답을 받는 기반 함수다. JSON 오류는
  공통 오류로 처리한다. 파일 생성·보관·공유와 실제 내보내기 API는 구현하지 않는다.

서버 근거:

- [ApiResponse](https://github.com/tail-friends/tail-server/blob/bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a/src/main/java/com/tailfriends/global/response/ApiResponse.java)
- [ErrorCode](https://github.com/tail-friends/tail-server/blob/bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a/src/main/java/com/tailfriends/global/exception/ErrorCode.java)
- [Dio 공식 문서](https://pub.dev/packages/dio/versions/5.11.1)

## 인증 확장 경계

생성자의 `interceptors`로 신뢰된 앱의 Interceptor를 주입할 수 있다. 기본
클라이언트는 Authorization을 붙이거나 401을 자동 재시도하지 않는다. 보안 저장소,
단일 refresh, 재시도 횟수/동시성/로그아웃 처리는 FOUNDATION-AUTH에서 구현한다.
최종 요청 origin 검사와 자동 redirect 금지로 다른 origin으로 전달되는 요청을 막는다.
호출 경로에는 URL을 받지 않고 query는 별도 인자로 전달한다.

요청/응답/헤더를 기록하는 LogInterceptor는 등록하지 않는다. 예외의 toString에도
본문·서버 메시지·URL·인증 헤더를 넣지 않는다. 호출자가 보유하는 error/details는
UI 처리용이며 통째로 로그나 분석 서비스에 전달하지 않는다.

## 검증

`flutter test test/core/network`는 Dio의 실제 전송/변환/Interceptor 파이프라인에
메모리 HttpClientAdapter를 주입한다. 소켓·실제 서버·토큰·DB를 사용하지 않는다.
환경 선택, 응답/오류, in-flight 취소, 미래 코드, 확장 Interceptor, origin 검증,
CSV/PDF 기반 동작 및 close를 확인한다.

실제 서버 URL, 운영 OAuth 설정, Android 기기 HTTPS 연결, 토큰 재발급 및 실제 API
연동은 아직 검증하지 않았다. FOUNDATION-NETWORK 자체와 API 69개 완료율은 별개다.
