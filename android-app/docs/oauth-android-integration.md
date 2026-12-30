# Android Google OAuth 재개 — 2026-12-18

## 현재 구현 기준

- 작업 브랜치: `codex/android-google-oauth-resume`
- 앱 develop: `892af1f44f82870b49620d34d1a3214763d801fe`
- 제출 준비 중 최신 develop `bb3d7c7`을 fast-forward로 반영했다.
  추가 변경은 iOS 및 iOS CI뿐이며 Android 검증 대상 코드와 겹치지 않는다.
- 서버 develop: `7a675c7af0631db0e8141b9a90b8ad749244decd` (PR #217 Merge).
- 보존 브랜치 `feat/android-oauth-login-integration`의
  `4dbd1f971bebb68465bcf9dcf057dbfa2ce3c58d` 및 기존 인증 브랜치를 변경하지 않았다.
- 보존된 토큰 저장·단일 refresh·세션 경계·Google SDK·로그인/동의/로그아웃 코드를
  최신 develop에 통합했다. 이후 추가된 사육장 목록 및 쿨링 API는 유지한다.
- 이번 실제 로그인 버튼 연결은 Google만 대상이다. Kakao 버튼은 기존 안내 동작을
  유지하며 Kakao SDK/키/딥링크는 변경하지 않는다. iOS와 Figma도 변경하지 않는다.

## Google 인가 코드와 서버 계약

`TAIL_GOOGLE_SERVER_CLIENT_ID`를 `GoogleSignIn.initialize(serverClientId: ...)`에
전달하고 `authenticate` → `authorizationClient.authorizeServer`에서 받은
`serverAuthCode`만 `POST /api/v1/auth/oauth/callback`의 `code`로 보낸다.
네이티브 Google의 빈 URI는 JSON에서 `redirectUri`를 생략한다. DTO는 Google에 한해
생략/빈 값을 허용하며 다른 제공자의 기존 필수 URI 검증은 유지한다. WEB 헤더나
쿠키 모드를 사용하지 않는다. Client Secret은 앱 설정/코드에 넣지 않는다.

로그인 성공 HTTP 200의 서버 토큰을 보안 저장소에 함께 저장한 뒤 me와
동의 상태를 조회한다. 필수 동의 확인 후 홈 및 Animal/Enclosure Repository를
활성화한다. 앱 재실행은 저장 토큰으로 복구하고, 401 시 refresh 요청을 하나로
합쳐 회전한 두 토큰을 저장한다. 재시도 실패/세션 만료 및 로그아웃 시 이전 사용자
화면과 개체·사육장 상태를 제거한다. 공개 종/가이드 Client는 별도로 유지한다.

## 실제 배포·기기 확인

2026-12-18 읽기 전용 확인:

- 서버 PR #217: develop Merge 완료.
- 운영 릴리스 PR #215: open/미머지. 별도 배포 여부는 이것만으로 단정하지 않는다.
- 승인된 Origin `/v3/api-docs`: HTTP 200. 배포된 OAuthLoginRequest의 required는
  `code`, `provider`, `redirectUri`이며 redirectUri에 minLength 1이 남아 있다.
  최신 서버 develop 계약과 공개 명세가 다르므로 수정 배포 확인이 필요하다.
- `adb devices -l`: 연결 기기 0개. `emulator -list-avds`: AVD 0개.
- 실제 Google 계정 선택, serverAuthCode 발급, callback POST, 로그인 HTTP 200,
  실기기 보안 저장/앱 재실행/보호된 API/로그아웃은 미검증이다.
- 가짜 코드·토큰, 인증 우회 요청, 보호된 API 실제 요청은 보내지 않았다.

## 실행 설정과 후속 검증

기존 ignored 로컬 `maintenance-reports/server-api-implementation/oauth-runtime.defines.json`
설정이 승인된 공개 serverClientId와 일치함을 확인했다. 다음 실행 방법을 유지한다.

```powershell
cd android-app
flutter run --dart-define-from-file=../maintenance-reports/server-api-implementation/oauth-runtime.defines.json
```

필요 키는 `TAIL_API_ENV=development`, `TAIL_API_DEV_URL`(승인된 HTTPS Origin),
`TAIL_GOOGLE_SERVER_CLIENT_ID`(담당자가 등록한 Web Client ID)다. 서버 Secret은
포함하지 않는다. 배포 후 서버 GOOGLE_CLIENT_ID와 앱 ID가 같고 같은 Client의
Secret이 서버에 설정됐는지 백엔드 담당자가 확인해야 한다.

최종 검증은 실제 계정으로 Google 버튼→코드 교환→동의→홈, 재실행 복구,
토큰 만료/재발급, 취소/중복 클릭, 로그아웃과 이전 사용자 데이터 제거를 확인한다.
실서버/일반 사용자 동선 검증 전 모든 관련 API는 `completed:false`다.

## 이번 실행의 로컬 검증 결과

- `flutter pub get`: 성공. 기존 Google/보안 저장소 잠금 버전을 재사용했다.
- 변경 Dart 파일 format: 통과. `flutter analyze lib test`: 문제 없음.
- 인증 회귀 52개 통과. Android 전체 회귀 3,143개 통과.
- 마지막 서버 callback 거절/재시도 사례를 포함한 재개 테스트 5개도 별도 통과했다.
  앞선 실행과 중복이 있으므로 테스트 수를 단순 합산하지 않는다.
- Debug APK 1회 빌드 성공(assembleDebug 52.1초). 일반 앱 target과 기존 로컬
  환경 설정을 사용했으며 별도 Preview APK나 APK 복사본은 만들지 않았다.
- `git diff --check`: 통과. 실제 기기/에뮬레이터 로그인은 미검증이다.
- build 약 11.333 → 11.334 GiB, .dart_tool 약 0.536 → 0.536 GiB.
  C 여유 약 85.306 → 85.172 GiB. C 전체 변화에는 다른 프로세스도 포함될 수 있다.
- Hot Reload/Restart, clean, 캐시 삭제, 신규 worktree 생성은 하지 않았다.
- 로컬 PR 본문을 기존 pr_metadata.py로 생성하여 API/Android 및
  `completed:false`를 확인했다. 원격 PR/진행률/알림 데이터는 변경하지 않았다.
- 사용자 승인 전 Commit/Push/PR/Merge는 수행하지 않는다.

## 과거 보존 기록 (이번 실행 결과가 아님)

### Android OAuth 인증 복구 — 2026-12-11

## 기준 및 보존

- 작업 브랜치: feat/android-oauth-login-integration
- 앱 develop: bd787262ef53dffc7b872589b8df16f6c71127dc
- 서버 develop: b51cec7718f4aba71a6debeceea937d5fc3b8aac
- 사육장 목록 PR #346은 아직 develop에 없어 코드를 복사/혼합하지 않았다.
- 인증 보존 브랜치 feat/android-auth-api-integration의 HEAD
  f13f67b0375861dfd9328a800c10b159ea59608d와 4개 커밋 이력은 변경하지 않았다.
- 보존 신규 파일 11개를 재사용하고 공유 Client/DI/main/Manifest/의존성은 최신 코드에
  맞춰 통합했다. 최신 개체 관리 API를 옛 스냅샷으로 덮어쓰지 않았다.
- sources.zip SHA-256은
  8fcaf0db707ab052210902fc12381b6720730264165c1c7891ca5cb23e313d85로 재확인했다.

## 실제 서버 계약과 상태

공개 HTTPS /v3/api-docs HTTP 200과 AuthController, OAuthLoginRequest/Response,
GoogleOAuthClient/KakaoOAuthClient, OAuthService, SecurityConfig,
UserController/MeResponse, ConsentController/Request/Response/Service를 비교했다.

| API ID | 계약 | 이번 실제 서버 요청 |
| --- | --- | --- |
| API-AUTH-LOGIN | POST /api/v1/auth/oauth/callback, provider/code/redirectUri, 200 | 없음 |
| API-AUTH-REISSUE | PUT /api/v1/auth/reissue, refreshToken, 200 | 없음 |
| API-USER-GET-ME | GET /api/v1/auth/me, 200 | 없음 |
| API-CONSENT-GET-CONSENTS | GET /api/v1/auth/consents, 200 | 없음 |
| API-CONSENT-SAVE-CONSENTS | PUT /api/v1/auth/consents, 네 bool, 200 | 없음 |
| API-AUTH-LOGOUT | POST /api/v1/auth/logout, refreshToken, 204 | 없음 |

WEB 헤더/쿠키 모드를 사용하지 않는다. Android refreshToken=null은 계약 오류다.
동의 privacy/photoAnalysis는 필수이며 keepOriginal/notification은 선택이다.
모든 completed는 false다. 기반 작업은 69개 API 분모와 구분한다.

## Google 구현과 차단 원인

공식 google_sign_in 7.2.0을 기존 Google 버튼에 연결했다.
실행 설정 TAIL_GOOGLE_SERVER_CLIENT_ID → initialize → authenticate →
authorizationClient.authorizeServer의 serverAuthCode를 사용한다.
ID Token/Access Token을 code로 대신 보내지 않는다.

Google Android 서버 코드 교환은 redirect URI가 없을 때 빈 문자열을 사용하도록
공식 문서에 안내되어 있다. 현재 서버 DTO는 redirectUri에 @NotBlank를 적용하고
GoogleOAuthClient는 값을 그대로 Google 토큰 교환에 전달한다. SDK authorizeServer에
관리자 웹 URI를 지정하는 API도 없다. 앱은 이 불일치를 안내하고 callback을 보내지
않는다. 가짜 URI, 웹 관리자 URI, 가짜 로그인 또는 미래 계약 활성화 토글은 없다.

근거:
- https://pub.dev/packages/google_sign_in/versions/7.2.0
- https://pub.dev/packages/google_sign_in_android
- https://developer.android.com/identity/legacy/gsi/offline-access

백엔드 요청안(아직 승인/구현된 API 계약이 아님): Android Google server-code 흐름을
명시적으로 구분하고 빈 redirectUri를 조건부 허용한다. KAKAO/웹의 검증은 유지한다.
서버 GOOGLE_CLIENT_ID가 전달된 serverClientId와 같은 Web 클라이언트인지 담당자가
확인하고 Client Secret은 서버에서만 관리한다. 빈 URI/코드 재사용/잘못된 코드 및
웹 빈 URI 거부를 서버에서 테스트한 후 앱 DTO/교환 정책을 갱신해야 한다.

실제 기기/AVD가 없어 계정 인증·인가 코드 획득·실제 로그인 성공은 미검증이다.
Mock의 성공은 실제 서버 성공이 아니다.

## Kakao 보류

공식 Flutter 네이티브 로그인은 코드 교환까지 수행해 토큰을 반환한다.
이 토큰을 현재 callback의 인가 코드로 보내지 않는다.
https://developers.kakao.com/docs/en/kakaologin/flutter

Native/REST Key 제공 사실은 확인했으나 코드/문서/로그로 복사하지 않았다.
Android Redirect URI, 키 해시 등록, 서버와 동일 앱/REST 키 사용 여부 확인이 필요하다.
기존 버튼은 설정 필요 안내를 표시하며 Kakao SDK/브라우저 실제 로그인은 미구현이다.
승인된 redirect 기반 code 흐름을 합의한 뒤 앱 복귀·state 및 PKCE 지원 계약을 확인하거나,
서버가 네이티브 SDK credential 검증 계약을 별도로 제공해야 한다. 임의로 변경하지 않는다.
불필요한 Kakao 패키지/딥링크/authorize URL을 추가하지 않았다.

## 일반 앱 및 공통 인증

- main → AuthGate → 기존 LoginScreen. 실제 저장 토큰으로 me/consents 복구.
- 동의 미충족 → 기존 PrivacyConsentSheet.service → 명시적 PUT → 홈.
  Preview 생성자는 계속 저장하지 않는다. Figma 문구는 법적 정책 승인을 뜻하지 않는다.
- 인증과 필수 동의 확인 후 AnimalRepository capability를 열고 opaque session
  identity를 공유 목록에 전달한다. 공개 종/가이드 Client는 분리한다.
- 홈 마이 → 기존 계정 관리 service → 기존 확인 다이얼로그 → 실제 logout 계약.
  실제 nickname만 표시하고 가짜 provider/가입일은 표시하지 않는다. 회원 탈퇴는 미연결.
- 세션 전환 시 내부 Navigator를 교체해 이전 계정의 화면/모달로 돌아갈 수 없게 한다.
- SecureTokenStore 단일 암호화 값, 동시 refresh 단일 실행, 최대 1회 replay,
  네트워크 오류/만료 구분, 늦은 응답·토큰 재설치 차단을 재사용한다.
- logout 401 이후 회전한 새 refreshToken을 폐기한다. 서버 실패와 기기 정리 실패를
  구분하고 보안 저장소 삭제 실패 시 재로그인을 막고 정리 재시도를 제공한다.

## 환경 및 검증 대기

applicationId com.tailfriends.tail_friends, 기존 Debug SHA-1/SHA-256/카카오 키 해시는
이전 확인값과 동일하다. 공개 인증서만 읽었고 서명 키/Release 설정은 변경하지 않았다.
콘솔 등록 자체는 사용자 전달 정보이며 콘솔에서 직접 확인하지 못했다.
Flutter/FVM 3.41.7 유지. 필요한 보안 저장소와 Google SDK만 추가했다.

로컬 ignored maintenance-reports/server-api-implementation/oauth-runtime.defines.json에
승인된 개발 Origin과 제공된 공개 Google client ID를 준비했다. 토큰이나 Secret은 없다.

```powershell
cd android-app
flutter run --dart-define-from-file=../maintenance-reports/server-api-implementation/oauth-runtime.defines.json
```

연결 기기/AVD가 없어 실제 계정 인증·TalkBack·시각 비교는 미실행이다.
SDK 호환성 확인용 일반 Debug APK 한 번만 빌드하고 Preview APK를 중복 생성하지 않는다.
테스트 개수·빌드 결과·디스크 변화는 최종 결과로 별도 기록한다.

공개 종 목록 HTTP 200/10개와 첫 실제 종 ID=1 가이드 HTTP 200/success:true를 재확인했다.
이는 일반 앱 인증 동선 검증이 아니다. 개체 등록/목록/상세/수정/삭제·사육장 변경 및
PR #346 목록의 실제 검증은 서버 계약 수정·실제 로그인·승인된 테스트 계정 이후다.
진행률 JSON, iOS, 백엔드, GitHub Actions는 수정하지 않는다.

## 이번 실행 결과

- 관련 회귀 463개 통과. 최종 로그아웃/내부 Navigator 뒤로가기 보강 후 인증 48개
  재검증 통과(앞 회귀와 중복 포함, 합계로 더하지 않음).
- flutter analyze lib test: No issues found. 변경 Dart 포맷과 git diff --check 통과.
- Google SDK/보안 저장소 네이티브 호환 Debug APK 1회 성공, assembleDebug 128.4초.
  이후 Dart 세션/내비게이션 보강은 테스트로 확인했고 APK를 재빌드하지 않았다.
- build 11.320296 → 11.333215 GiB, .dart_tool 0.466465 → 0.536108 GiB.
  C 여유 129.924149 → 약 129.479 GiB. 두 폴더 증가는 약 84.5 MiB이며,
  나머지 C 사용량 변화의 정확한 귀속은 미확인이다. 전역 캐시는 수정/삭제하지 않았다.
- Hot Reload/Restart 없음(기기/AVD 없음), APK 수동 중복 복사/clean/캐시 삭제 없음.
- 실제 인증 코드/토큰 발급 0건, 실제 보호된 API 검증 0건. 완료로 집계하지 않는다.
- 변경 12개/신규 16개, Android 경로만 변경. Commit/Push/Issue/PR/Merge 없음.
