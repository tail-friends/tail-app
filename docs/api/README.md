# API 연동 준비와 진행률 운영

## 확인한 기준

- APP: `develop`, `224ea3385ee246e5ffae7cbb7cbc6b6009371241`
- SERVER: `develop`, `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 확인일: 2026-12-08. 백엔드 Controller, DTO 119개, Swagger 어노테이션/설정, SecurityConfig 및 참조 enum/record를 읽었다.
- 서버 실행 및 실제 `/v3/api-docs` JSON, Notion 명세, 운영 OAuth/AI/파일 저장 설정은 미검증이다. 아래 항목은 현재 코드에 존재하는 계약을 기록하며 API를 새로 확정하는 문서가 아니다.
- 백엔드·iOS·Android 기능 코드는 변경하지 않았다. 승인 전 Commit/Push/Issue/PR 생성 및 Merge는 하지 않는다.

## 목록과 분모

| 분류 | HTTP Method + Path 개수 | 앱 API 분모 |
|---|---:|---|
| 사용자 앱 | 69 | 포함 |
| 관리자 | 10 | 제외 |
| 개발 전용 | 2 | 제외 |
| 운영 상태 점검 | 1 | 제외 |
| 합계 | 82 | 69 |

Controller 클래스 수와 Endpoint 수는 다르다. 위 숫자는 명시적 사용자 정의 Controller operation 기준이다. Swagger UI, Actuator, 정적 `/files/**`, Spring 기본 오류 경로 등 프레임워크/리소스 핸들러는 별도이며 이 82개나 앱 분모에 추가하지 않는다.

- [전체 Method·Path·인증과 서버 원문 링크](backend-api-inventory.md)
- [Request·Response·HTTP 상태·DTO 필드/검증 어노테이션 JSON](backend-api-inventory.json)
- [Figma 89개 화면별 매핑 초안](screen-api-mapping.md), [기계 판독 JSON](screen-api-mapping.json)
- [69개 Endpoint와 3개 기반 작업의 이슈 백로그·우선순위·선행 의존성](api-integration-backlog.md)
- [Android Preview/Mock 사용 위치](preview-data-audit.md)
- [첫 실제 API 구현 Issue 초안](first-api-issue-draft.md)

ID는 최초 등록한 `API-<Controller 구분>-<operation 구분>`을 안정적인 추적 키로 사용한다. 이후 메서드 이름이나 구현 파일이 바뀌어도 기존 ID를 다시 만들거나 재사용하지 않는다. Endpoint 하나를 여러 화면에서 사용해도 작업은 하나다. 기존 `schema_version: 1`, `tasks`, `integration.android/ios` 구조는 유지했다.

기반 작업 `FOUNDATION-NETWORK`, `FOUNDATION-AUTH`, `FOUNDATION-CONTRACT-TESTS`는 `api-tasks.json`의 별도 `foundation_tasks`에 기록한다. method/path를 꾸며 Endpoint처럼 등록하지 않으며 API 분모에서는 제외한다. 구현용 기반 Issue는 OTHER 작업으로 관리하고 Endpoint 완료를 자동 생성하지 않는다.

## 초기 상태와 기존 UI 보존

2026-12-08 실제 [Pages 현황표](https://tail-friends.github.io/tail-app/)의 공개 status.json에서 확인한 값:

- Android UI 머지: 89/89, 100%. 별도 명시적 검증 완료는 6/89다.
- iOS UI 머지: 30/89, 33.7%. 별도 명시적 검증 완료는 5/89다.
- API: 작업 목록이 비어 있어 양 플랫폼 모두 집계 준비 중.

이번 로컬 카탈로그 적용 후 API는 Android 0/69, iOS 0/69, 0%로 시작한다. 이는 **등록된 검증 완료 기록이 0개**라는 뜻이다. iOS 담당자가 실제 구현한 것이 전혀 없다는 판정이 아니다. 현재 Swift/Dart의 통신 클래스·라이브러리·API 경로 정적 검색에서는 앱 연동 구현을 확인하지 못했고, iOS 기기/서버 통합 테스트도 수행하지 않았다. 기존 검증 자료가 전달되면 해당 플랫폼의 실제 요청·응답/HEAD 확인 후 반영한다.

`designs.json`, `figma-state.json`, 기존 UI 수치·Issue/PR·Merge 날짜·Figma 버전·재검토 상태는 수정하지 않는다. 기존 공개 상태를 previous baseline으로 사용한 로컬 재계산에서도 UI progress가 동일한지 비교한다. API 목록 추가를 이유로 UI를 미완료 처리하지 않는다.

`not_started`는 카탈로그에서 아직 연동 검증을 시작/승인하지 않은 상태다. PR에서 일부 구현한 작업은 `partial`, 실제 연동을 검증한 작업만 `complete`다. 플랫폼별 상태는 독립적이다. 서버 기능이 존재한다는 사실만으로 어느 플랫폼도 완료로 바꾸지 않는다.

## 공통 네트워크·인증 준비 범위

- 환경별 서버 주소는 Backend가 승인한 값으로만 구성한다. 서버가 응답하지 않을 때 Preview 수치를 실데이터로 반환하지 않는다.
- 일반 성공/오류는 `success`, `data`, `error.code/message` envelope를 사용한다. 204는 JSON을 읽지 않고, CSV/PDF는 바이너리 성공 응답과 JSON 오류를 구분한다. `DUPLICATE_CLIENT_ID`는 오류에서도 data가 있을 수 있다.
- Access/Refresh Token은 기기 보안 저장소에서 취급하고 로그·Analytics·Preview에 남기지 않는다. 재발급은 단일 동시 실행으로 조정하고 재시도/401 루프를 막는다. 플랫폼 SDK 선택과 패키지 추가는 해당 구현 Issue에서 검토한다.
- 앱 OAuth와 WEB의 httpOnly 쿠키 처리는 다르다. 소셜 제공자 enum에 KAKAO/GOOGLE/APPLE이 있고 DEV는 로컬 전용이다. enum 존재는 각 플랫폼 SDK/운영 키/배포 승인 완료를 뜻하지 않는다.
- APPLE의 redirectUri 관련 Controller 설명과 OAuthLoginRequest의 `@NotBlank redirectUri`는 Backend와 확인해야 한다. 앱에서 임의로 검증을 우회하지 않는다.
- 날짜는 LocalDate와 Instant를 구분하고 KST 표시를 적용한다. 미래 날짜·수량·무게 검증, cursor/size는 DTO와 Controller 규칙을 따른다. 기존 기록 메모 UI와 서버 `LogCreateRequest.memo` 최대 200자 차이도 실제 연결 전에 확인한다.
- `GET /api/v1/logs`는 animalId가 필수다. 전체 친구 선택 UI를 전체 사용자 기록 Endpoint가 있는 것으로 오해하지 않는다. 여러 개체 조회 합성·페이지네이션 정책은 Backend/앱이 협의한다.
- 사진은 업로드와 AI 분석, 캐릭터 저장을 구분한다. 원본 보관 동의와 `keepOriginal`을 확인하고 임의로 보관하지 않는다. 건강 체크 결과를 수의학적 진단으로 확정하지 않는다.

## 매핑 초안에서 남은 계약 공백

화면별 매핑은 PROPOSED다. 다음 UI 값을 임의의 서버 필드로 만들어 연결하지 않는다.

- 알림 목록/읽음, 공지 목록/상세, 문의 등록, 닉네임/프로필 수정 Endpoint 미확인.
- 다섯 종류 알림 스위치·방해 금지 시간은 현재 Settings DTO에 없음. 확인된 필드는 notifyTime, tempUnit, keepOriginalDefault, alertRules, pushEnabled다.
- 계정 관리의 가입일/소셜 연결일, 원본 사진 개수/용량 조회 필드 미확인.
- `GET /api/v1/auth/me`는 조회이며 프로필 편집 API가 아니다.
- `09-16`, `09-17` 서버 파일 응답을 로컬 Preview에서 파일을 이미 생성하는 기능으로 착각하지 않는다.
- 약관/동의 문구·버전·필수 여부는 제품/법적 정책 확인이 필요하다.
- 위젯/잠금 화면 및 캐릭터 놀이는 Endpoint가 없는 별도 OS/로컬 작업이다.
- 쿨링 API의 코드 존재와 F-25 출시 정책 확정은 별개다.

## PR → 집계 → Discord/Pages

API 완료 전 일반 사용자 앱의 의존성 주입·화면 진입·실제 서버 요청과 결과를
검증한다. Debug 미리보기만 성공한 작업은 일부 구현이다. 로그인 등 선행 기능이
미구현이면 인증을 우회하지 않고 완료 여부를 확인 필요로 유지한다.
PR 생성 전 완료 여부·범위·근거·최종 HEAD 전체 SHA가 같은 검증 결과를 가리키는지
확인한다. 미커밋 작업에서는 검증 HEAD를 새로 만들거나 완료를 선언하지 않는다.

1. 실제 Endpoint 구현 PR에 일반 본문으로 `작업 종류: API`, `플랫폼`, 등록된 `API 작업 ID`를 적는다.
2. `.github/scripts/pr_metadata.py`가 현재 카탈로그를 읽어 tail-status를 만든다. 개발자가 블록을 직접 작성할 필요가 없다.
3. 실제 요청·응답 및 오류 테스트를 완료한 경우에만 API 연동 완료 여부/범위/근거와 검증한 현재 HEAD 전체 SHA를 일반 본문에 적는다. CI 성공·Merge만으로 완료로 추정하지 않는다.
4. develop에 실제 Merge된 PR을 재집계한다. Android PR은 Android 작업 상태만 바꾼다. main 릴리스 Merge는 중복 집계하지 않는다.
5. 이전 status의 UI/API 완료 이력과 알림 영수증을 보존한다. 같은 PR 재실행은 작업 개수/알림을 중복 증가시키지 않는다.
6. Pages 빌드·배포 성공 후 기존 Discord 웹훅으로 묶음 알림을 보낸다. 이번 PR에서 검증 완료된 API ID와 검증 대기 API를 구분한다. Android/iOS API 완료율, UI 진행률, 실제 Pages 링크를 함께 유지한다.

Discord 실제 발송·운영 서버 API 호출은 이번 작업에서 실행하지 않는다. 테스트 메시지는 curl을 차단한 DRY_RUN으로만 검증한다. 테스트 Fixture의 완료 표시는 실제 카탈로그/운영 PR 승인과 무관하다.

## 기본 브랜치 main 배포 주의

검토한 origin/main `bb0825f23772bc44fa254a0ab138104655220e44`에는 develop과 다른 구형 project-status 워크플로가 있으며 `pull_request_target`을 사용한다. main에는 project-status-metadata.yml 및 pr_metadata.py가 없다. 따라서 이번 코드를 develop에 반영하는 것만으로 PR 메타데이터 자동 입력과 기본 브랜치의 예약/수동/dispatch까지 배포됐다고 말할 수 없다.

기존 develop의 push 기반 집계와 신뢰된 develop checkout은 유지한다. PROJECT_STATUS_ENABLED, Secrets/Variables, Pages 설정 및 Figma 웹훅을 변경하지 않는다.

후속 승인을 받은 뒤 자동화 전용 main 릴리스 PR을 검토한다. develop 전체를 Merge하지 않고 호환되는 project_status/pr_metadata/Discord 스크립트·테스트·워크플로, api-tasks 카탈로그 및 정적 사이트를 함께 비교해야 한다. 기본 브랜치 metadata workflow가 읽는 카탈로그와 실행 스크립트의 버전을 맞춘다. UI designs.json 이력은 필요 없이 덮어쓰지 않는다. 새로운 고권한 이벤트나 PR head 실행을 추가하지 않는다.

main 반영 전후 수동 실행은 기본 `dry_run=true`가 실제로 지원되는 워크플로인지 먼저 확인한다. 구형 main 워크플로에는 이 입력이 없으므로 지금 그 수동 실행을 dry run으로 오인해 실행하지 않는다. 승인을 받은 자동화 배포 후 fixture 검증 → 실제 API PR Merge 집계 → Pages 데이터 비교 → 승인된 Discord 전송 순으로 검증한다.
