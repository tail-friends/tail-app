# Android 사육장 목록 조회 — 구현 및 실서버 검증 대기

- API ID: `API-ENCLOSURE-GET-ENCLOSURES`, 브랜치 `feat/android-enclosure-list-api`
- 앱 기준: develop `bd787262ef53dffc7b872589b8df16f6c71127dc` (PR #345 Merge 확인)
- 서버 기준: tail-server develop `b51cec7718f4aba71a6debeceea937d5fc3b8aac`
- 확인일: 2026-12-11. 실제 인증 사용자 검증 전 `completed:false`.

## 계약 및 Swagger 비교

Bearer 인증 `GET /api/v1/enclosures`, 정상 HTTP 200.
`ApiResponse.data.enclosures` 배열이며 페이지/검색 파라미터는 없다.
항목은 `id`, `background`, `decorationCount`다.

| background.type | 필드 | 앱 처리 |
| --- | --- | --- |
| BUILT_IN | theme: desert/forest/rock/night/pond | 실제 사육장 ID와 기본 테마를 구분 |
| PHOTO | photoId, floorColor, wallColor | 실제 enclosureId로 선택, photoId와 혼동하지 않음 |

원본 사진이 삭제되면 photoId=null이다. 색상 null은 모델에 그대로 보존하고
화면에서만 중립 플레이스홀더로 처리한다. 잘못된 ID/색상/장식 수, 중복 ID,
알 수 없는 타입/테마는 오류다. 서버 순서를 보존하고 ID를 임의 생성하지 않는다.

**목록 응답에는 사진 URL, 사육장 이름, 개체 목록, 장식 좌표가 없다.**
photoId로 다운로드 URL을 추정하거나 별도 사진 API를 임의 호출하지 않는다.
사진 사육장은 서버 바닥·벽 색과 기존 placeholder SVG로 표시한다.
`사진 사육장 #ID`는 UI 식별용 문구이며 서버가 반환한 이름으로 취급하지 않는다.
실제 사진 이미지를 표시하려면 별도 사진 조회 계약/작업이 필요하다.

공개 `/v3/api-docs` HTTPS HTTP 200을 확인하고 EnclosureController,
EnclosureListResponse/SummaryResponse, BackgroundResponse, BackgroundType,
EnclosureService/Enclosure와 비교했다. Swagger의 polymorphic background oneOf,
필드와 응답 200은 소스와 일치한다. 공개 문서의 200은 보호된 API 성공이 아니다.

EnclosureService.getEnclosures는 쓰기 `@Transactional`이다. 현재 사용자의
기본 사육장이 5개 미만이면 `insertBuiltInIfAbsent`로 누락된 테마를 만든다.
기본 enum 순서 이후 사진 생성 ID 순서로 반환한다. 인증 없는 연결 테스트를
하지 않으며 실제 검증은 승인된 테스트 계정으로 수행해야 한다.

## 앱 연결

- 기존 ApiClient → EnclosureRepository → AppApiScope 공유 목록 controller.
- 기존 AnimalListController의 opaque session identity로 계정 경계를 공유한다.
  실제 인증 capability는 계속 닫혀 있으며 로그인/토큰을 흉내 내지 않는다.
- 일반 `/enclosures` 경로는 전체 목록을 표시한다. 기존 12 계열에는 독립적인
  서버 목록 화면이 없고 꾸미기/사진 분석/합사 Debug 시안이 있다. 이를 실제
  데이터처럼 바꾸거나 상세·장식·합사 API를 이번 작업에 추가하지 않는다.
- 기존 일반 개체 상세 → 평소 사육장 → 기존 09-2 사진 카드 → 서버 사진 목록
  → 선택 후 복귀 → 명시적 저장 → 기존 changeHome PATCH.
- 선택만으로 PATCH하지 않는다. 취소는 기존 개체 설정을 유지한다.
  사진 생성·업로드·수정·삭제는 구현하지 않는다. 기본 테마와 Preview는 유지한다.
- 세션·capability·현재 목록 객체를 확인한 후 선택한다. 사진은 enclosureId,
  기본 테마는 기존 home enum을 전송한다. photoId로 PATCH하지 않는다.
- PATCH 성공 후 기존 homeChanged 이벤트와 상세·목록·홈 동기화를 재사용한다.
  사육장 목록 조회가 개체의 확정 home 상태를 덮어쓰지 않는다.

로딩/빈 목록/403/오류/명시적 재시도를 제공한다. 동일 요청을 병합하며 새로고침,
계정 전환, 화면 종료는 이전 요청을 취소하고 늦은 응답을 무효화한다.
계정 전환 시 목록·선택 ID를 지운다. 401은 기존 세션 초기화 구조로 전달한다.

## 검증 범위와 미완료

테스트 Fixture는 계약 기반 합성 데이터이며 실서버 응답 캡처가 아니다.
DTO/Repository/인증 차단/중복/취소/늦은 응답/세션/사진 ID/PATCH 연결을 검증한다.
화면 크기 390×844, 360×800, 320×640 × 글자 배율 1.0/1.5/2.0을 Widget으로 확인한다.
실제 실행 결과는 최종 보고와 PR 초안에 기록한다.

검증 대기:
- Google/Kakao Android OAuth 콘솔 등록 및 실제 인증 세션 주입
- 승인된 계정의 실제 GET HTTP 200, 초기 생성·정렬·사진 nullable 응답
- 일반 사용자 경로의 목록·사진 선택·PATCH HTTP 200·상태 동기화
- 실제 사진 URL 계약 및 이미지 표시(현재 목록 응답에는 URL 없음)
- 에뮬레이터 시각 비교와 실제 TalkBack

Commit/Push/Issue/PR/Merge는 별도 승인 대상이다. main에는 반영하지 않는다.
