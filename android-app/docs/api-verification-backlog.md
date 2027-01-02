# Android API 실서버·사용자 경로 검증 대기 목록

최종 확인: 2026-12-10. Google/Kakao OAuth로 확정되었고 Android 콘솔 등록을 기다리고
있다. 인증 작업은 보존 브랜치에 유지하며 실제 앱 세션은 아직 검증하지 못했다.
기존 이력의 자체 로그인 대기 문구는 당시 상황이다. 계약·코드·Mock/단위/Widget 검증과 실서버 검증을
별도로 기록한다. 이 문서는 진행률 JSON을 대체하거나 완료율을 직접 변경하지 않는다.

## 적용 규칙

1. tail-server의 실제 Controller/DTO/Service와 출처 SHA를 확인한다.
2. DTO/Repository/상태 및 기존 일반 앱 화면 연결까지 구현하고 계약 테스트를 작성한다.
3. 공개 API는 승인된 개발 서버에서 실제 응답을 확인한다.
4. 보호된 API는 인증 전 요청을 보내지 않는다. Mock용 HTTP adapter는 테스트에서만 쓴다.
5. 검증 결과를 아래에 누적하고 기존 실제 검증·PR 이력을 지우지 않는다.
6. 실제 로그인 후 일반 앱 경로와 실서버 검증 전에는 completed:false를 유지한다.
   CI 성공·Merge·Mock 성공만으로 API 완료를 판정하지 않는다.
7. 로그인 구현 후 보존한 인증 기반을 검토·재사용한다. 실제 세션의 인증 Client와
   capability/identity를 함께 연결하고 계정 변경·만료·로그아웃 이벤트를 전달한다.
8. 검증한 최종 HEAD 전체 SHA, 테스트 계정 권한 범위, 시각과 결과를 기록한다.
   토큰·비밀번호·사용자 개인정보는 문서/로그/Fixture/채팅에 기록하지 않는다.

승인된 개발 Origin: `https://tail-api.https.gsmsv.site`.
환경값은 기존 TAIL_API_ENV=development 및 TAIL_API_DEV_URL을 사용한다.
TLS 검증은 유지하며 Docker/로컬 서버/개발 로그인으로 우회하지 않는다.

## 누적 상태

아래 API ID는 기존 api-tasks.json에 등록된 값이다. 모든 행의 완료 메타데이터는
현재 false이며, 코드 구현과 HTTP 성공 여부는 별도 열로 구분한다.

| API 작업 ID | 경로 | 구현/이력 | 실서버 응답 | 아직 남은 검증 |
| --- | --- | --- | --- | --- |
| API-SPECIES-GET-SPECIES-LIST | GET /api/v1/species | PR #317, #318. DTO·Repository·일반 등록 폼 주입. 과거 Debug Android 실서버 검증 이력 보존 | 공개 GET: 2026-12-10 HTTP 200, success:true, 종 10개 재확인 | 로그인 후 일반 main→홈→등록→검색/필터/서버 종 ID 반환. 취소 시 폼 보존 |
| API-SPECIES-GUIDE-GET-GUIDE | GET /api/v1/species/{speciesId}/guide | PR #325. 일반 서비스 모드와 공개 라우트, 수동 종 선택 | 공개 GET: 2026-12-10 HTTP 200. 종1 전체 4개, FEED 1개, 종2 빈 sections | 일반 앱 접근·오류/재시도·뒤로가기·화면 출력. 개체 연계는 speciesId 계약 부재로 자동 연결 보류 |
| API-ANIMAL-CREATE | POST /api/v1/animals | PR #327. 등록 폼, 입력 검증, 요청/응답, 중복 및 결과 불명 처리 | 인증 대기, 미호출. 실제 생성 ID 미검증 | 승인된 테스트 데이터 등록, HTTP 201/반환 ID, 목록/상세 확인, 입력 유지, 중복/응답 유실 복구. 서버 idempotency 계약 확인 |
| API-ANIMAL-GET-ANIMALS | GET /api/v1/animals | PR #328. 공유 목록/선택 ID, 홈·목록, 빈/로딩/오류, 세션 전환, 등록 후 갱신 | 인증 대기, 미호출. Mock 응답만 검증 | 실제 빈/복수 목록 HTTP 200, ID 기반 전환, 일반 홈/목록 이동, 권한·계정 전환·오류/취소, 등록 후 갱신 |
| API-ANIMAL-GET-ANIMAL | GET /api/v1/animals/{animalId} | feat/android-animal-detail-api 구현. 계약·상태·홈/목록·수동 가이드 연결 | 인증 대기, 미호출. Mock 응답만 검증 | 실제 상세 HTTP 200, nullable/enum/요청 ID, 홈·목록→상세·개체 전환·뒤로가기, 401/403/404, 세션 초기화·취소·재시도 |
| API-ANIMAL-UPDATE | PATCH /api/v1/animals/{animalId} | feat/android-animal-update-api. 변경분 DTO·Repository·기존 수정 폼/급여 주기, 공유 상세·목록·홈 갱신, 중복·응답 유실·세션 경계 | 인증 대기, 미호출. 계약 기반 Mock/단위/Widget 검증 | 실제 로그인 후 일반 상세→수정→HTTP 200/동일 ID 및 필드, 목록·홈 갱신, null/빈 문자열/종 변경 정책, 오류·응답 유실 재조회, 계정 전환·취소 |
| API-ANIMAL-DELETE | DELETE /api/v1/animals/{animalId} | feat/android-animal-delete-api. 204 무본문, 실제 ID 확인 UI, 목록·홈·상세/선택 동기화, 삭제 ID의 늦은 GET/PATCH 차단, 결과 불명 재조회 | 인증 대기, 미호출. 계약 기반 Mock/단위/Widget 검증 | 실제 로그인/승인된 테스트 개체의 HTTP 204, 연관 데이터 정책, 일반 삭제/취소·마지막 개체·권한·응답 유실·재조회·계정 전환. 목록 부재와 DELETE 성공 구분 |
| API-ANIMAL-CHANGE-HOME | PATCH /api/v1/animals/{animalId}/home | feat/android-animal-change-home-api. 기본 테마 선택·기존 09-2 서비스 모드·공유 설정/상세/목록 갱신. enclosureId DTO/Repository 계약 지원, 사진 선택은 목록 API 미연결 | 보호된 PATCH/GET 미호출. Swagger/OpenAPI 문서만 HTTP 200 | OAuth 실제 앱 경로·HTTP 200·현재 설정·세션/결과 불명. 캐릭터 없는 상세 GET은 설정 확인 불가. 사진 선택은 독립 API-ENCLOSURE-GET-ENCLOSURES 선행 필요 |

공개 응답 재확인은 성공 HTTP/JSON을 확인한 것이며, 인증 후 사용자 동선 검증까지
완료했다는 의미가 아니다. 공개 종 데이터나 가이드 내용을 동물의 진단/검증된
의료 정보로 간주하지 않는다.

## 사육장 목록 후속 구현 (2026-12-11)

| API 작업 ID | 구현 범위 | 실서버 응답 | 검증 대기 |
| --- | --- | --- | --- |
| API-ENCLOSURE-GET-ENCLOSURES | DTO·Repository·세션 공유 목록·일반 /enclosures·09-2 사진 선택·실제 enclosureId 기반 기존 PATCH 연결 | 보호된 GET/PATCH 미호출. 공개 Swagger 문서만 HTTP 200 | OAuth 콘솔 등록·승인된 테스트 계정, GET 200/최초 기본 테마 생성/nullable 사진, 일반 사용자 동선·사진 PATCH·목록/상세/홈 동기화·에뮬레이터 |

PR #345의 기존 이력은 보존한다. 위 행은 당시 미연결이던 사진 목록의 후속 구현이며
실제 API 완료를 뜻하지 않는다. 목록 응답에는 사진 URL이 없어 임의 URL을 생성하지
않고 서버 색상과 placeholder로 표시한다. 모든 완료 메타데이터는 계속 false다.
GET 최초 호출이 누락된 기본 사육장을 생성할 수 있으므로 승인된 계정으로 검증한다.
계약 출처·UI 범위·미완료 사항은 enclosure-list-api.md를 참고한다.

## 급여 기록 FEED 생성 후속 구현 (2026-12-30)

`API-LOG-CREATE`의 POST `/api/v1/logs` FEED 전용 Android 요청 DTO, Repository,
홈 급여 CTA 연결을 로컬에서 구현했다. 서버 계약 출처는 기존 카탈로그에 등록된
tail-server develop SHA `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`의
`LogController`, `LogCreateRequest`, `LogCreateResponse`다. 정상 응답은 HTTP 201이며,
요청은 실제 animalId, KST 날짜, FEED, food/count/refused/dusted/memo와 clientId를
포함한다. 안 먹음은 count 0으로 보낸다. 화면에 더스팅 입력 UI가 없어 dusted는
false로 전송한다. UI에 있는 먹이 문자열은 서버 `food` 문자열 필드에 그대로 전달한다.

중복 탭은 화면 로딩 상태로 막고, 동일 입력의 결과 불명/취소 재시도는 앱 실행 중
Repository가 같은 clientId를 재사용한다. 서버의 `DUPLICATE_CLIENT_ID` 응답은
기존 기록 ID로 해석한다. 이 캐시는 프로세스 메모리에만 있으므로 앱 프로세스 종료 후
결과 불명 요청의 재개는 아직 보장하지 않는다. 실제 서버 POST는 기록·포인트·재고 등
사이드 이펙트가 있으므로 인증된 승인 테스트 계정과 테스트 개체가 확보될 때까지
호출하지 않는다. 일반 사용자 OAuth 세션, HTTP 201, 실제 홈 갱신, 취소 후 readback은
미검증이며 API 완료 근거로 취급하지 않는다.

## 출처와 검증 근거

2026-12-11 `API-ANIMAL-CHANGE-COOLING`을 독립 구현했다.
PUT /api/v1/animals/{animalId}/cooling, Bearer, 예상 HTTP 200이다.
일반 상세→기존 05-g sheet, 날짜/해제 DTO·Repository·세션/결과 불명·공유 갱신을
Mock으로 검증한다. 실제 PUT/인증 GET은 미호출이며 completed:false다.
실제 OAuth 이후 승인된 테스트 개체로 기간/null 해제·재조회·목록/상세/홈 파생 상태,
계정 전환·권한·Timeout을 확인해야 한다. 사진 목록은 열린 #346을 재사용하고
생성/삭제는 해당 선행 Merge 이후 별도 구현한다. 일반 사육장 수정 Endpoint는 없다.
계약과 재개 순서는 animal-cooling-api.md 및 api-batch-dependencies.md에 기록한다.
2026-12-11 OAuth 복구: `API-AUTH-LOGIN`, `API-AUTH-REISSUE`, `API-USER-GET-ME`,
`API-CONSENT-GET-CONSENTS`, `API-CONSENT-SAVE-CONSENTS`, `API-AUTH-LOGOUT`은
기존 보존 기반을 재사용해 일반 앱 연결/계약 테스트를 구현했다. 실제 callback,
토큰 발급/회전, me, 동의 PUT, logout 204와 계정 전환은 실서버 미검증이다.
당시 Google 빈 redirectUri는 서버 @NotBlank와 호환되지 않았으며 Kakao
Android 인가 코드 전달/Redirect URI·키 해시 등록도 확인 대기다. 기기/AVD가 없다.
이 여섯 API는 모두 completed:false다. 기존 개체 관리 API의 실제 검증도 계속 대기한다.
로그인 이후 승인된 테스트 계정/데이터로만 생성·수정·삭제를 검증한다.

2026-12-18 Google 재개: 서버 PR #217/develop
`7a675c7af0631db0e8141b9a90b8ad749244decd`에 맞춰 Google native
serverAuthCode의 빈 redirectUri를 생략하여 callback에 연결했다. 기존 보안 저장,
재발급, 로그아웃, 일반 홈을 복구하고 이후 머지된 Animal/Enclosure Repository의
인증 capability와 목록 세션을 연결했다. 기존 쿨링 구현도 유지한다.
공개 OpenAPI GET은 HTTP 200이나 아직 redirectUri required/minLength 1이다.
릴리스 #215는 open이며 배포 반영은 미확인이다. 연결된 Android 기기/AVD도 없다.
따라서 여섯 인증 API와 보호된 개체/사육장 API는 계속 completed:false다.
실제 callback/토큰 발급, me·동의, refresh 회전, 재실행 유지, logout 204,
실제 사용자별 목록 조회/초기화는 배포 및 승인된 기기/계정 확보 이후 검증한다.
Kakao/Apple 실제 인증은 이번 작업에 포함하지 않는다.
상세 근거와 백엔드 요청안은 oauth-android-integration.md를 참고한다.

- 백엔드 develop: `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a` (2026-12-10 재확인).
- 상세 구현 기준 앱 HEAD: `1ff3c052bd852c93f3839e5f06d40ab4d9ed2b1a`.
- 2026-12-10 origin/develop은 `c85e67f1e9aec023383a1f1ad6c720b8bfc2882b`.
  추가 8커밋은 iOS PR #329의 파일 4개이며 Android 변경과 겹치지 않는다.
  이 최종 확인 당시에는 미커밋 작업을 보존하고 브랜치를 전환·Merge하지 않았다.
  이후 제출 커밋과 최종 HEAD는 실제 PR 본문에 기록한다.
- 이전 상세 검증: 관련 회귀 테스트 408개, 상세 신규 테스트 51개(408개에 포함).
  2026-12-10 최종 확인에서 기능 코드/Fixture의 당시 SHA-256이 모두 일치했고,
  상세·목록·등록 테스트 127개를 다시 실행해 전부 통과했다(408개와 중복 포함).
  flutter analyze lib test, 변경 Dart 파일 포맷 및 git diff --check도 통과했다.
- test/fixtures/animals/의 파일은 백엔드 DTO 기반 합성 계약 Fixture다.
  실제 인증 사용자 응답을 캡처한 것처럼 취급하지 않는다.
- 각 구현의 구체적인 계약/화면/제한은 species-api-integration.md,
  species-guide-api.md, animal-create-api.md, animal-list-api.md, animal-detail-api.md 참조.

## 로그인 구현 후 검증 순서

1. 승인된 Google/Kakao OAuth Request/Response, Android 콘솔 설정, 토큰 만료·재발급·로그아웃 계약과 승인된 테스트
   계정을 확보한다. 로컬 인증 보존 브랜치를 재사용할 범위를 재검토한다.
2. 일반 main 진입점에서 실제 로그인 → 홈으로 이동한다. Preview 진입이나
   임의 capability=true를 실제 인증으로 대신하지 않는다.
3. 목록 조회 → 승인된 테스트 개체 등록 → 목록 갱신 → 해당 생성 ID의 상세 조회.
   다른 사용자 ID를 추측하거나 무단 조회하지 않고 승인된 권한 시나리오로 검증한다.
4. 만료·오프라인·재시도·취소·빠른 전환·로그아웃/계정 변경에서 데이터가 섞이지
   않는지 확인한다. 기록 변경을 수반하는 테스트는 승인된 테스트 데이터만 사용한다.
5. 종 검색·필터·직접 입력과 공개 가이드를 일반 앱 및 Android 기기에서 검증한다.
6. backend에 nullable speciesId 및 직접 입력 종의 null 의미를 확인한 뒤에만
   개체별 가이드 자동 연결을 구현한다. 이름으로 ID를 역추정하지 않는다.
7. 각 행에 검증 시각·실제 HTTP 결과·화면 경로·최종 HEAD 전체 SHA와 남은 제한을
   추가하고 완료 기준 충족 여부를 판단한다. 이후 승인된 PR 메타데이터와 기존
   재집계를 사용하며 진행률 JSON을 직접 수정하지 않는다.

인증 기반 작업은 69개 Endpoint 분모와 분리한다. 2026-12-10 PR #331의 상세 조회
Merge를 확인하고 최신 origin/develop `0321960d59cde63437c3f10b7bf9f39b46aad503`에서
수정 API를 독립 구현했다. PATCH의 null/누락=유지, 모프·메모 빈 문자열=제거,
명시적 종 선택만 전송 정책과 응답 유실 재조회 절차는 animal-update-api.md에 기록한다.
기존 인증 보존 브랜치/ZIP을 유지하고 실제 인증 사용자 검증 전 완료 처리하지 않는다.

PR #335 Merge 이후 origin/develop `e9b3a5eae304659774fe3008718ced6e4e5146d9`에서
삭제 API를 독립 구현했다. 서버 기준은 동일한 `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`.
삭제 정책·응답 불명 재조회·기존 Preview 분리는 animal-delete-api.md에 기록했다.
실제 DELETE 요청과 인증된 GET은 로그인 및 승인된 테스트 데이터 확보까지 보류한다.

PR #338의 develop Merge를 확인하고 origin/develop `133f5dbe79f3b3517325003cb48e925b64fc87fd`에서
평소 사육장 변경을 독립 구현했다. 이번 서버 출처는 `b51cec7718f4aba71a6debeceea937d5fc3b8aac`.
보호된 요청 없이 Swagger 문서와 Controller/DTO/Service를 비교했다. 기본 테마는 home
enum으로 독립 구현할 수 있지만 카탈로그의 사육장 목록 의존성은 전체 사진 선택 경로에 남는다.
사육장 목록 GET은 최초 기본 사육장 생성 부작용이 있어 실제 검증 시 승인된 계정을 사용한다.

## 체중 추이 조회 — API-WEIGHT-GET-WEIGHTS

백엔드 develop `0857be6cb5e8d0d219e583cf29a139b12f6b8e04`의 WeightController,
WeightGraphResponse, WeightPoint 계약을 기준으로 구현했다. 실제 개체 상세의
그래프 영역에서 인증된 `GET /api/v1/animals/{animalId}/weights`를 사용한다.
선택 `from`·`to` 날짜를 Repository에서 지원하며 화면은 서버 기본 최근 1년을
사용한다. 같은 날 여러 측정치를 보존하고 서버가 반환한 점만 그래프에 그린다.
기존 체중 디자인 미리보기와 분리한다. 실서버 및 승인된 인증 사용자 동선,
기간 경계와 세션 만료 재시도는 추가 검증이 필요하며 completed:false를 유지한다.

## 기록 목록 조회 — API-LOG-GET-LOGS

기록 삭제 `API-LOG-DELETE`는 기존 목록의 실제 기록 ID와 확인 창을 연결했다.
정상 응답은 DELETE /api/v1/logs/{logId}의 본문 없는 HTTP 204이며,
실제 개발 서버 삭제 요청은 보내지 않았다. 계약 기반 테스트의 204와 실서버
응답을 구분한다. 타임아웃·응답 유실은 결과 불명으로 유지하고 동일 화면에서
자동·중복 삭제를 차단한다. 목록을 재조회해 확인하며, 실제 인증 계정과 승인된
삭제용 데이터로 일반 사용자 동선 및 연관 정보 갱신을 추가 검증해야 한다.
completed:false를 유지한다.

Android `feat/android-record-log-list-api`에서 `GET /api/v1/logs`를 기존 기록 목록
화면에 연결했다. 백엔드 develop 계약상 `animalId`는 필수이고 `type`, `cursor`는
선택, `size`는 기본 20이며 1–100 범위다. 응답은 `logs`와 다음 페이지가 없을 때
null인 `nextCursor`를 포함한다. 전체 유형은 `type`을 생략하며, 서버 계약에
다중 개체 통합 조회는 없다. 기록 목록의 실제 조회는 인증이 필요하므로 승인된
인증 세션과 테스트 계정으로 일반 사용자 화면을 검증하기 전까지 실서버 요청,
HTTP 결과 및 API 완료 판정은 보류한다. 계약 Fixture 기반 테스트는 실제 서버
검증으로 간주하지 않는다.

## 급여 기록 수정 — API-LOG-UPDATE

PATCH /api/v1/logs/{logId}의 FEED 편집을 기존 기록 목록과 편집 화면에 연결했다.
변경한 food/count/refused/memo만 전송하고, type 및 수정하지 않은 dusted/date는
전송하지 않는다. 서버 null/누락은 유지, 빈 memo는 제거 정책을 따른다.
날짜·더스팅 및 다른 기록 유형 편집은 후속 범위다. 요청 중 중복 저장을 차단하고
타임아웃·응답 유실 시 자동 PATCH 재시도를 금지하며 복귀 후 목록을 재조회한다.
실제 인증된 PATCH와 HTTP 200, 목록·홈 재조회 검증은 대기 상태이며
completed:false를 유지한다.

## 오늘 할 일 조회 — API-TODAY-GET-TODAY

GET /api/v1/today의 서버 기본 KST 오늘 날짜를 사용한다. 일반 홈의 선택된
사육장 탭을 누르면 오늘 할 일 화면으로 이동하며 기존 카드와 목록을 재사용한다.
응답의 feeds, schedules, alerts, done을 표시하고 Preview 예시와 분리했다.
로딩·빈 목록·오류·재시도·요청 취소 및 계정 변경 시 이전 응답 무효화를 처리한다.
각 행의 완료 처리와 일괄 기록은 이 조회 작업의 범위에 포함하지 않는다.
실제 인증된 GET, HTTP 200, 일반 사용자 기기 동선은 검증 대기 상태다.
계약 기반 Mock 테스트와 실제 서버 검증을 구분하며 completed:false를 유지한다.
