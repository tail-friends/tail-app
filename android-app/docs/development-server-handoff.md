# 개발 서버 전달 후 연결 절차

2026-12-18: 현재 Google Android 콘솔 등록 정보는 전달받았으나 서버 수정 배포와
실제 계정 검증이 남아 있다. [OAuth 재개 현황](oauth-android-integration.md)을 참고한다.

2026-12-11: 아래 표에는 이전 보존 시점의 이력이 포함되어 있다. 현재 OAuth 복구,
공개 개발 서버 확인 및 일반 앱 인증 경로 상태는 oauth-android-integration.md와
api-verification-backlog.md를 기준으로 확인한다. 실제 OAuth 서버 검증은 대기 중이다.

## 현재 결정

Docker 설치와 로컬 백엔드 구축은 진행하지 않는다.
승인된 개발 Origin은 `https://tail-api.https.gsmsv.site`다.
Swagger는 미접속 상태이므로 backend develop의 Controller/DTO를 기준으로 한다.
OAuth Android 설정은 미수신으로 실제 로그인·토큰 발급·재발급 검증을 보류한다.
기존 공통 네트워크, 인증 기반 및 종 목록 API 코드는 유지한다.

## 환경 설정

기존 ApiConfiguration은 다음 Dart 빌드 환경값을 읽는다.

| 설정 | 의미 |
|---|---|
| TAIL_API_ENV | development 또는 production |
| TAIL_API_DEV_URL | 백엔드 팀이 제공한 개발 서버 origin |
| TAIL_API_PROD_URL | 승인된 운영 서버 origin. HTTPS 필수 |

URL은 scheme/host/port만 포함한다. `/api/v1`은 넣지 않는다.
종 목록 경로 `/api/v1/species`는 Repository가 붙인다.
주소 미설정 시 localhost나 가짜 서버로 자동 연결하지 않는다.

PowerShell 환경 변수만 설정하는 것으로 Dart 빌드값이 자동 전달되지는 않는다.
백엔드 팀이 전달한 주소를 TAIL_API_DEV_URL에 설정한 뒤 다음처럼 명시적으로
--dart-define에 전달한다. 주소를 코드에 하드코딩하지 않는다.

```powershell
cd android-app
if ([string]::IsNullOrWhiteSpace($env:TAIL_API_DEV_URL)) {
  throw '백엔드 팀이 제공한 개발 서버 주소를 먼저 설정하세요.'
}
fvm flutter run --target lib/species_api_preview.dart `
  --dart-define=TAIL_API_ENV=development `
  "--dart-define=TAIL_API_DEV_URL=$env:TAIL_API_DEV_URL"
```

FVM 명령이 설치되지 않은 환경에서는 프로젝트 .fvmrc와 동일한 Flutter SDK로
flutter run을 실행한다. 환경값을 바꾸면 다시 실행해야 하며 Hot Reload만으로는
새 Dart 환경값을 적용할 수 없다.

Swagger URL은 문서 조회용이며 API Base URL로 사용하지 않는다.
실제 OpenAPI JSON 경로를 별도로 확인한다. A의 계약 캡처 도구는
--approved-origin, --openapi-path, --server-sha, --output을 명시적으로 받는다.
OpenAPI가 API와 다른 origin에 있으면 현재 캡처 도구의 동일 origin 제한을
우회하지 말고 제공된 배포 구성을 확인한 뒤 별도로 대응한다.

원격 개발 서버는 HTTPS를 사용한다. HTTP 전용 주소, 사설 인증서, VPN 등은
Android 접근 조건을 확인해야 하며 환경값만으로 보안 정책이 우회되지는 않는다.
운영 HTTPS 및 인증서 검증은 유지한다. 토큰이나 비밀번호를 dart-define,
문서, 채팅, Git에 넣지 않는다.

## 구현 및 검증 상태

| 영역 | 구현 | 검증된 범위 | 보류 |
|---|---|---|---|
| 네트워크 | Dio, 환경 분리, 응답·오류·timeout·취소 | 단위 테스트 | 실제 개발 서버 통신 |
| 계약 | 읽기 전용 캡처 도구, 응답 검사 | 합성 계약/정책 테스트 6개 | 실제 OpenAPI/응답 Fixture |
| 종 목록 | DTO·Repository·기존 선택 화면 연결 | 관련 테스트 54개 | 실제 응답 및 에뮬레이터 |
| 인증 기반 | 보안 저장소·Interceptor·단일 갱신 콜백 | 인증/네트워크 64개, 전체 회귀 2650개, Debug APK 1회 | 실제 OAuth·재발급·기기 Keystore |

위 표는 이전 로컬 구현 보존 당시의 검증 이력이다. 최신 종 목록 실서버 검증은
PR #317과 #318 및 species-api-integration.md를 참고한다. 인증 Repository의
현재 구현 범위는 auth-api-integration.md에 기록한다. A/C 기반 작업은 API 분모에 포함하지 않으며,
종 목록도 실제 서버 및 화면 검증 전에는 완료 처리하지 않는다.

## 주소 수신 후 확인할 내용

1. Base URL, Swagger/OpenAPI JSON 주소, 배포 버전과 에뮬레이터 접근 조건.
2. 공개 GET /api/v1/species의 응답 구조와 서버 ID.
3. 실제 성공·오류·null 응답을 기존 decoder/DTO와 대조.
4. 종 검색·필터·직접 입력·재시도·화면 이탈 취소를 실제 기기에서 검증.
5. 완료 근거와 검증 HEAD를 남긴 후 사용자 승인 기준으로 API 완료 여부 판단.

현재 작업은 독립 브랜치와 미커밋 코드/보존 패치 상태다.
species_api_preview.dart는 B 작업 보존본에 있으며 현재 인증 C 브랜치에는 없다.
B 브랜치의 보존본을 안전하게 복원한 뒤 실행한다. 기존 사용자 변경을 덮어쓰지 않는다.
