# Android 인증 계약 연결 현황

2026-12-18: 아래는 이전 보존 이력이다. 현재 Google 계약과 검증 제한은
[OAuth 재개 현황](oauth-android-integration.md)의 최신 절을 기준으로 확인한다.

## 2026-12-11 OAuth 복구

자체 로그인 전환은 취소되고 Google/Kakao OAuth가 확정되었다. 보존 커밋과 ZIP을
유지하며 최신 develop에서 복구했다. 현재 구현·일반 앱 연결·Google redirectUri 계약
불일치·Kakao 미확정 사항은 oauth-android-integration.md에 기록한다.
아래는 **2026-12-09 보류 당시 이력**이며 현재 상태로 해석하지 않는다.

## 2026-12-09 작업 보류 및 보존

팀이 자체 아이디 로그인 전환을 논의 중이고 자체 로그인 서버 API는 미구현이다.
사용자 지시에 따라 인증 구현과 추가 빌드를 중단했다. 기존 코드는 삭제하지 않는다.
현재 브랜치: `feat/android-auth-api-integration`, 기준 HEAD는 아래 APP SHA와 같다.
이 작업의 미커밋 파일은 변경 7개/신규 11개이며 staged 파일 및 미푸시 신규 커밋은 없다.
브랜치 이름만으로 미커밋 파일이 Git 이력에 보관되는 것은 아니다.

일반 인증 기반으로 재사용할 파일은 core/auth/token_store.dart, auth_session.dart,
auth_interceptor.dart, 네트워크 Client 확장, 보안 저장소 의존성/Android 백업 설정이다.
AuthRuntime, AppApiScope와 main 연결은 재사용 가능하나 새 로그인 계약과 동의 정책에
맞춰 재검토한다. auth_dto.dart의 OAuthProvider/OAuthLoginRequest/LoginResult 및
AuthRepository.login의 oauth/callback 호출은 OAuth 전용으로 보류한다.
TokenPair·me·consents·reissue의 현재 DTO/경로도 자체 로그인 서버가 유지한다고
확정하기 전에는 신규 계약으로 간주하지 않는다.

기반/계약 코드 및 테스트 준비는 완료했다. 관련 회귀 106개와 최종 계약 테스트
6개(기존 4개 중복/추가 2개), 변경 범위 분석과 포맷이 통과했다. Debug APK는
네이티브 보안 저장소/Manifest 호환 확인을 위해 1회(45초) 빌드 성공했다.
실제 로그인·토큰 발급/재발급·Keystore 실기기·사용자 동선 검증은 미완료다.
이번 보류 확인에서는 테스트·빌드를 추가 실행하지 않는다.

작업 시작 대비 용량(GiB): build 11.250 → 11.317(+0.067), .dart_tool
0.465 → 0.466(+0.001), 디스크 여유 131.135 → 131.026(-0.109).
동시 시스템 작업의 변화가 포함될 수 있으며 비정상 대량 증가는 관찰되지 않았다.
Hot Reload/Restart는 사용하지 않았다. 산출물/캐시/worktree는 삭제하지 않는다.

보존 절차는 현재 작업 트리를 그대로 두고, ignored maintenance-reports 안에
18개 변경 파일의 ZIP·SHA-256 목록·tracked binary diff를 별도로 보관·검증한다.
이는 로컬 보존이며 Git 커밋이나 원격 백업을 대신하지 않는다. 원본 stash도 유지한다.
사용자 승인 후 현재 브랜치에서 아래 커밋을 나누는 방법을 권장한다.

1. `🔐 인증 토큰 보안 저장과 세션 경계 기반 복구`
2. `🌐 인증 API 계약과 재발급 Interceptor 연결 준비`
3. `✅ 인증 계약 및 세션 경계 회귀 테스트 추가`
4. `📝 자체 로그인 전환에 따른 인증 작업 보류와 재사용 범위 기록`

커밋 경계: 1은 core 기반/네트워크 확장/보안 의존성·Manifest, 2는 DTO/Repository/
runtime/앱 DI, 3은 두 테스트 파일, 4는 세 문서다. 커밋·Push·Stash·전환은 승인 전 금지다.

다음 후보는 공개 GET /api/v1/species/{speciesId}/guide,
API-SPECIES-GUIDE-GET-GUIDE, Figma 15다. 현재 카탈로그에 등록돼 있으며 인증
완료를 기다리지 않고 조사 가능하다. 원격 develop SHA는 2026-12-09 읽기 전용
확인 시 아래 APP SHA와 같았다. 로그인/가이드 관련 열린 PR/Issue 중복 검색은
확인한 키워드에서 결과가 없었으며 실제 시작 시 다시 확인한다.
제안 브랜치: `feat/species-guide-api-integration`(Issue 번호 승인 후 명명 규칙 반영).
현재는 생성·전환·가이드 구현을 하지 않았다. 승인된 보존을 마친 뒤 최신 develop에서
별도 브랜치를 만들고 Controller/DTO·기존 Figma 15 UI를 확인한다.

확인일: 2026-12-09. APP 기준 develop `0b1a7a1c2754322f227c88fdf0ba5615b14747da`.
SERVER develop 기준 `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`.
근거: AuthController, OAuthLoginRequest/Response, TokenResponse, TokenService,
OAuthService, UserController/MeResponse, ConsentController/ConsentService,
SecurityConfig 및 Kakao/Google/AppleOAuthClient. 배포 서버 SHA는 미확인이다.

## 구현된 범위

- FOUNDATION-AUTH 로컬 stash를 삭제하지 않고 재사용했다. SecureTokenStore의
  단일 키 보관, 세션별 동시 재발급 공유, 최대 1회 재시도, 로그아웃/계정 전환
  경계는 기존 단위 테스트로 유지한다. 민감한 모델 문자열은 redacted 처리한다.
- AuthRepository.login은 POST /api/v1/auth/oauth/callback에 provider/code/redirectUri를
  전송하고 accessToken/refreshToken/isNewUser/user.id/user.nickname을 파싱한다.
  SDK가 발급한 Access/ID Token을 인가 코드 대신 보내지 않는다.
- reissue는 공개 Client로 PUT /api/v1/auth/reissue에 refreshToken을 보내고 새 토큰
  쌍을 받는다. WEB 헤더·쿠키 모드를 사용하지 않는다. 응답 refreshToken:null은
  Android 계약 오류다. 서버의 사용한 refresh token 재사용은 INVALID_REFRESH_TOKEN
  (401)이며, 동시 요청은 앱에서 단일 갱신으로 묶는다. 503은 토큰을 삭제하지 않는다.
- me/consents는 인증 Client를 사용한다. MeResponse의 email:null을 허용한다.
  AuthRuntime.restore는 실제 저장된 토큰이 있을 때만 사용자와 동의를 조회한다.
  privacy/photoAnalysis가 모두 true인지 별도로 반환하며 홈 진입을 자동 허용하지 않는다.
- AppApiDependencies가 AuthRuntime을 소유하고 AppApiScope.authOf로 제공한다.
  공개 species Client와 인증 Client를 분리한다. 구성 시 토큰 조회나 통신은 없다.

## 미연결 및 승인 필요

실제 Android OAuth 설정이 없으므로 SDK 설치, 로그인 버튼 연결, 토큰 설치,
앱 재시작 자동 복구 호출, 사용자 정보 화면 표시, 약관 저장/일반 홈 진입은 보류한다.
LoginScreen의 기존 안내 동작과 UI를 유지한다. Repository 호출 성공만으로 세션을
설치하지 않으며 향후 로그인 coordinator에서 취소·중복·계정 전환을 처리해야 한다.

KAKAO/GOOGLE은 서버 구현이 존재한다. Android 지원 SDK/웹 인가 코드 방식,
client ID 종류, 정확한 redirect URI, 등록된 package ID 및 서명 지문/키 해시,
취소 처리, 서버 client ID와의 일치를 Backend와 확인해야 한다. Client Secret은 앱에 넣지 않는다.

APPLE: 일반 앱 분기는 iOS bundle ID로 redirectUri 없이 교환하고 WEB 분기는
관리자 웹 Services ID를 사용한다. Android 브라우저 로그인 지원은 확인되지 않았다.
Android에서 WEB 헤더로 우회하지 않으며 현재 Repository는 APPLE 호출을 차단한다.
OAuthLoginRequest의 @NotBlank redirectUri와 iOS 설명의 차이도 Backend 확인 대상이다.

동의 API는 privacy/photoAnalysis가 필수라고 서버에 구현돼 있다. 신규 사용자는
개인정보 동의 화면으로 보내라는 로그인 응답 계약이 있다. 정책 문구/버전 확정과
기존 Preview 바텀시트의 실제 저장 연결을 별도 선행 작업으로 준비해야 한다.

## 검증과 진행률

합성 HTTP 어댑터로 로그인 요청 필드/모바일 헤더, 토큰 파싱, null 응답 거부,
재발급 후 새 토큰 저장과 원 요청 재시도, 사용자 및 동의 조회를 검증한다.
실서버 무토큰 GET /api/v1/auth/me는 HTTP 401 / UNAUTHORIZED / data:null이었다.
이 결과는 로그인 성공이나 사용자 조회 성공을 뜻하지 않는다.

실제 OAuth/발급·재발급/사용자 조회/Keystore 및 종 목록 일반 앱 동선은 미검증이다.
API-AUTH-LOGIN, API-AUTH-REISSUE, API-USER-GET-ME,
API-SPECIES-GET-SPECIES-LIST는 completed:false 유지. 진행률 JSON은 수정하지 않는다.
FOUNDATION-AUTH는 69개 Endpoint 분모에서 제외한다.

메타데이터 실행 48219433784는 pull_request_target / startup_failure, Job 0개,
check-run 진단도 없는 것을 읽기 전용 확인했다. 스크립트 실행 전 실패는 확인되지만
정확한 정책/권한 원인은 현재 API 결과만으로 단정할 수 없다. 인증과 분리해
Actions UI의 오류 주석·조직 이벤트 정책을 확인하는 별도 자동화 작업이 필요하다.
정책 일괄 허용이나 workflow 변경은 하지 않았다.

## Issue/PR 준비 단위

1. FOUNDATION-AUTH: 기존 보안 저장/세션/Interceptor 복구와 단위 테스트.
2. 인증 API 계약: 로그인·재발급·me·동의 조회 DTO/Repository 및 runtime 연결.
3. Android OAuth 연결: 승인된 설정 이후 실제 SDK·로그인 화면·동의 선행·세션 복구.
4. 별도 자동화 진단: 메타데이터 startup_failure.

현재는 1~2의 코드와 테스트만 준비했으며 Issue/Commit/Push/PR/Merge는 하지 않는다.
추천 PR 제목: `🔐 Android 인증 기반과 로그인·재발급 API 계약 연결`.
본문에는 기반과 Endpoint 준비 범위, 합성 검증 결과, 실제 OAuth 미검증,
completed:false 및 검증 당시 변경 범위를 적는다. 미커밋 코드를 HEAD 검증으로 쓰지 않는다.
