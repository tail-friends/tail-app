# 내 개체 목록 API 연결 준비

- API 작업 ID: `API-ANIMAL-GET-ANIMALS`
- 기준 앱 커밋: `53790f100f29695f8ba834edf485d845510e4870` (PR #327 Merge)
- 계약 출처: tail-friends/tail-server develop
  `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 확인한 소스: AnimalController, AnimalListResponse, AnimalSummaryResponse,
  FeedResponse, FeedStatus, AnimalService, FeedService.

## 계약

인증된 사용자의 `GET /api/v1/animals`에 HTTP 200 공통 ApiResponse를 반환한다.
data.animals 배열은 사용자 소유 개체의 ID 오름차순 목록이며 페이지 커서나
임의 userId 파라미터가 없다. 빈 배열은 정상이고 data 누락/null은 빈 목록이 아니다.

| 필드 | 계약 |
| --- | --- |
| id | 서버 개체 ID |
| name / species | 개체 이름 / 종 표시 이름 |
| morph | nullable 특징 문자열 |
| feed.status | NO_RECORD / UPCOMING / DUE / OVERDUE / COOLING |
| feed.lastDate / nextDate | nullable LocalDate, YYYY-MM-DD |
| feed.daysLeft | nullable 정수, 음수면 기한 경과 |
| alertCount | 열린 경고 수 |

급여일과 건강 상태를 앱에서 다시 계산하지 않는다. 목록에는 체중·나이·사진·
speciesId가 없다. 표시 이름으로 종 ID를 추측하지 않고 미조회 값은 표시하지 않는다.
상세·체중·기록 조회는 후속 API 작업이다.

## 구현

기존 AnimalRepository에 load/canRead를 추가하고 기존 ApiClient를 재사용했다.
별도 HTTP 클라이언트나 인증 코드를 복사하지 않았다. API DTO와 AnimalSummary
표시 모델을 구분하고 중복 ID, 잘못된 enum·날짜·필드 형식을 거절한다.

AppApiDependencies가 AnimalListController 하나를 소유하고 AppApiScope로 공유한다.
목록·홈의 consumer가 동일한 캐시와 선택된 개체 ID를 사용한다. 이름이 같은 개체도
ID로 구분하고 새 목록에서 기존 선택이 사라지면 첫 실제 ID 또는 null로 전환한다.

- 동시 조회는 하나의 Future로 합친다. 강제 갱신은 이전 요청을 취소한다.
- 요청 세대와 세션 identity를 함께 검사하여 오래된 성공·실패 응답을 무시한다.
- 마지막 consumer 이탈 시 진행 중 조회를 취소한다. 다른 화면이 같은 상태를
  사용 중이면 그 화면의 요청까지 취소하지 않는다.
- 계정 전환/로그아웃은 목록·선택·진행 요청을 즉시 지운다.
- 401은 이전 데이터를 지우고 로그인 필요 상태로 전환한다. 일반 조회 실패는
  오류 화면과 명시적 재시도를 제공한다.

## 사용자 화면 연결

- 일반 HomeScreen → 공유 목록 상태로 이름·종·특징·급여 상태 표시.
- 홈 제목 또는 `내 아이들` 탭 → AnimalListScreen → 개체 선택 → 홈 복귀.
- `/animals` 일반 라우트도 같은 인증 차단과 controller를 사용한다.
- 기존 06-0 목록 카드, 06-0a 빈 화면, 06-0b 스켈레톤, 06-0c 오류 콘텐츠를 재사용한다.
- 체중/최근 기록은 미조회 상태로 표시하고 Preview 예시 수치를 섞지 않는다.
- 휠 보기(06), 기록 친구 선택(08-3), 일괄 기록(10-2), 합사(12-3)는 이번 작업에서
  서버 데이터로 연결하지 않는다. 서비스 목록의 휠 버튼은 미연결 안내를 제공한다.
  해당 화면마다 GET을 추가하거나 기존 정적 Preview를 실제 데이터로 바꾸지 않는다.
- 기존 로그인 시작 화면, Figma Preview 배경·컴포넌트·예시 데이터는 유지한다.
  목록 Preview에서 등록을 열 때도 명시적 디자인 등록 Preview를 사용한다.

## 인증 연결 대기

현재 실제 로그인 구현이 없어 앱 구성의 canRead/canCreate는 false이고 controller의
session identity는 null이다. 보호된 서버 GET/POST를 실제 호출하지 않는다.

실제 인증 작업이 준비되면 인증 Interceptor가 연결된 ApiClient와 실제 세션 판정을
Repository에 주입하고 로그인 세션마다 새로운 opaque identity를 setSession으로
전달해야 한다. 로그아웃/계정 변경 시 반드시 setSession(null/newIdentity)을 호출한다.
토큰 문자열을 identity나 UI에 넣지 않는다. identity만 설정하거나 capability만 true로
바꾸는 것은 실제 인증이 아니며 완료 검증이 아니다.

## 등록과 복구

등록 POST 성공 후 동일 세션의 controller를 재조회하고 반환된 개체 ID를 선택한다.
계정이 바뀐 뒤 도착한 등록 응답은 새 계정 UI나 목록을 갱신하지 않는다.

등록 결과가 불명확한 경우 `목록에서 등록 결과 확인`은 GET 재조회 후 목록만 연다.
이름 일치로 생성 성공을 추정하거나 자동으로 POST를 반복하지 않는다. 조회 후에도
목록에 없으면 지연 반영인지 실제 실패인지 클라이언트만으로 확정할 수 없다.
백엔드 idempotency key/생성 요청 식별자 계약은 여전히 필요하다.

## 검증과 완료 상태

test/fixtures/animals/list-contract.json은 확인한 DTO에 맞춘 **합성 계약 Fixture**이며
실서버 사용자 데이터 캡처가 아니다. HTTP adapter와 Fake Repository도 테스트에서만
사용한다. localhost/Docker/가짜 로그인을 앱에 추가하지 않았다.

관련 단위/Widget 회귀 테스트는 283개 통과했다. DTO·GET 요청·빈/복수 목록·
오류·재시도·동시 요청·취소·계정 전환·등록 갱신·기존 Preview와 홈/종 선택을 포함한다.
390×844 / 360×800 / 320×640, 텍스트 1.0/1.5/2.0 레이아웃을 검사했다.
`flutter analyze lib test`, 변경 파일 포맷, `git diff --check` 결과를 최종 보고한다.

실제 인증 사용자 경로, 실서버 목록 응답, 에뮬레이터 시각/TalkBack 검증은 미완료다.
completed:false를 유지하고 UI/iOS 진행률 JSON이나 알림 이력을 변경하지 않는다.
이번 작업의 APK 빌드는 0회다. 최종 HEAD 전체 SHA는 승인 후 커밋과 검증 시 기록한다.
