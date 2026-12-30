# OAuth 대기 중 다중 API 후속 상태 — 2026-12-11

## OAuth 보존

기존 인증 브랜치 feat/android-auth-api-integration의 f13f67b를 유지한다.
새 OAuth 미커밋 28개 파일은 별도 ZIP/패치/검증 로그로 백업한 뒤 사용자 승인으로
feat/android-oauth-login-integration에 로컬 보존 커밋만 생성했다.

- 62836b69300e9e72c1dbf058a6d6e31bb213f2d0: 보안 저장/Interceptor
- 36d517ad5d2bd783cc55385b674f248185e322f5: SDK·일반 앱 인증
- 56eb5b90569611f1bbdf64b05185907d2e6fb44f: 테스트
- 4dbd1f971bebb68465bcf9dcf057dbfa2ce3c58d: 계약 차단·재개 기록

백업: maintenance-reports/server-api-implementation/oauth-paused-20261211-091849.
sources.zip SHA-256:
a2b0d1eae90e753bca984ed1644f3dbfb771342f63f2af70c64555410c90b254.
28개 파일별 SHA와 ZIP 내용이 일치한다. 옛 백업은 덮어쓰지 않았다.
실제 로그인/토큰은 획득하지 않았으며 보존 파일에는 실제 토큰/인가 코드/Secret이 없다.
Google 빈 redirectUri 계약·서버 Web client ID 확인/배포·Kakao 계약 대기를 유지한다.
수정 완료를 사용자가 알리면 진행 중 API를 먼저 보존하고 최신 서버 계약 확인 후 재개한다.

## 최신 상태와 독립 작업 경계

앱 develop 93813e086a1382a61595322d7c9cd6e9c62a9261,
서버 develop eb45bc08670e21b7d407341b40e11b8607353d21 기준으로 조사했다.
PR #345는 Merge, #346은 아직 OPEN이다. 이번에 Merge/Push/PR을 수행하지 않았다.

| 작업 | 현재 결과 | 다음 조건 |
| --- | --- | --- |
| API-ENCLOSURE-GET-ENCLOSURES | 기존 #346 구현/테스트 이력 유지, 중복 구현 안 함 | 사용자 리뷰·Merge 후 최신 develop 사용 |
| API-ANIMAL-CHANGE-HOME 사진 선택 | #346에 함께 구현됨. 기존 기본 테마는 #345 | #346 Merge와 실제 인증 검증 |
| API-ANIMAL-CHANGE-COOLING | 독립 브랜치 실제 구현·계약/Widget 검증 | 사용자 Commit/PR 승인, 실제 OAuth 후 서버 검증 |
| API-ENCLOSURE-CREATE | 실제 계약/선행 의존성 분석, 미구현 | #346 Merge, 별도 사진 업로드/분석 구현 |
| 사육장 이름/사진 수정 | 대응 Endpoint/API ID 없음 | 백엔드 기능 계약 확정 필요 |
| API-ENCLOSURE-DELETE | 실제 정책/테스트 설계 확인, 미구현 | #346 Merge 후 기존 Repository/공유 목록 확장 |

사용자 지시대로 선행 PR의 미머지 코드를 다른 독립 API에 복사하거나 이미 Merge된
것으로 간주하지 않는다. 쿨링 변경은 미커밋으로 보존하며 추가 Commit은 승인 대기다.

## 생성 계약과 선행 작업

POST /api/v1/enclosures, 정상 201 / data.id.
JSON photoId/floorColor/wallColor 필수, objects 최대10개, setAsHomeFor 선택이다.
이름 필드나 임의 유형 선택, 사진 multipart 전송을 이 Endpoint에 추가하지 않는다.
객체 종류는 ROCK/HIDE/PLANT/BRANCH/WATER_DISH/LAMP이며 x/y는 0~1이다.
현재 사용자 소유 ENCLOSURE 사진만 허용하고 사진 테마는 최대10개다.
setAsHomeFor는 소유한 실제 animalId여야 한다. POST 결과 불명은 자동 재전송 금지다.

별도 POST /api/v1/photos는 multipart file/animalId/purpose/keepOriginal을 받는다.
JPG/PNG 최대20MB이며 원본 보존 동의 정책이 있다. 분석은 별도
POST /api/v1/photos/{photoId}/enclosure-analysis다. 현재 Android 업로드/분석 API는
구현되지 않았고 Preview의 사진/분석 값을 서버 데이터로 사용할 수 없다.
임의 photoId/animalId, 파일 경로, 색/분석 결과를 만들어 생성하지 않는다.

후속 테스트: 업로드 크기/형식·동의·취소 → 분석 DTO/오류 → 사용자 검토 →
실제 photoId 생성 JSON → 201 ID/목록 갱신 → setAsHomeFor 동기화 → 응답 유실·계정 전환.
현재는 이 생성/업로드 테스트를 실행한 것으로 보고하지 않는다.

## 수정 API 부재

Swagger와 EnclosureController 모두 /enclosures/{id}에는 GET/DELETE만 있고
PATCH/PUT 이름·사진 수정이 없다. 카탈로그에도 일반 UPDATE ID는 없다.
있는 수정 API는 API-ENCLOSURE-UPDATE-DECORATIONS와 API-ENCLOSURE-UPDATE-ANIMALS다.
장식 배치/합사 개체 설정은 다른 기능이므로 이름·사진 수정으로 대체하지 않는다.

## 삭제 정책과 후속 검증

DELETE /api/v1/enclosures/{id}, 정상 204 무본문.
소유권은 서버에서 검사하며 없거나 남의 사육장은 404 ENCLOSURE_NOT_FOUND.
기본 테마는 400 BUILT_IN_THEME로 삭제 불가다. 사진 테마 삭제 시 장식 배치·분석
객체는 cascade, 연결된 개체 enclosure_id는 null이 되어 종 기본 테마를 사용한다.
사진 파일과 구입 아이템은 남는다. 종/이름에서 기본 테마를 추정하지 말고 재조회한다.

후속 테스트: 실제 사진 ID·확인/취소 → 204 → 목록/선택/캐시 정리·연결 개체 재조회,
기본 테마 거부·다른 사육장 보존·세션/늦은 응답, Timeout 자동 DELETE 금지와
명시적 목록 재조회(목록 부재를 해당 DELETE 성공으로 단정하지 않음).
실제 데이터 삭제는 로그인과 별도 승인된 테스트 데이터 확보 이후만 수행한다.
