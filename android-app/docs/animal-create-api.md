# 개체 등록 API 준비

API 작업 ID: `API-ANIMAL-CREATE` — 실제 연동 검증 전 `completed: false`.

## 계약 출처

`tail-friends/tail-server` develop
`bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`의
AnimalController, AnimalCreateRequest/Response, AnimalService, Sex를 확인했다.

- `POST /api/v1/animals`, 인증 필수, 성공 HTTP 201.
- 요청: name(필수, 30자), speciesId 또는 speciesName(40자), morph(40자),
  sex(MALE/FEMALE/UNKNOWN), hatchDate(LocalDate), feedIntervalDays(필수, 1~60), memo(300자).
- 서버 종 선택은 실제 speciesId만 전송한다. 직접 입력은 speciesName만 전송한다.
  서버는 둘 다 받으면 speciesId를 우선하지만 앱은 두 값을 함께 보내지 않는다.
- 응답: 공통 ApiResponse의 data `{ "id": <생성된 서버 ID> }`.
- 해칭일은 KST 오늘 이후 불가. 일자 미상의 UI 값은 임의로 1일로 바꾸거나
  무시하지 않고 등록 전에 정확한 날짜 선택 또는 날짜 비우기를 안내한다.

## 구현과 인증 경계

기존 ApiClient를 사용하는 AnimalRepository와 등록 화면 저장 처리를 연결했다.
일반 앱 AppApiScope에도 주입하되 현재 실제 로그인/인증 클라이언트가 없으므로
`canCreate`는 항상 false이다. 환경 설정이 없어도 차단용 Repository를 주입한다.
정상 앱에서 요청을 보내거나 토큰을 임의로 만들지 않는다.

나중에 승인된 로그인 구현이 머지되면 **인증된 ApiClient와 실제 세션 판정 함수**를
함께 주입해야 한다. canCreate만 true로 바꾸는 것은 인증 구현이 아니다.
보존된 OAuth 브랜치의 코드는 이 작업에 포함하지 않았다.

화면은 기존 일반 등록 생성자에서 scope를 사용한다. 명시적 Figma Preview는
AnimalRepository를 사용하지 않으며 기존 디자인/사진 시트 흐름을 유지한다.
로그인 초기 화면과 홈의 인증 경계도 유지한다. 아직 일반 사용자가 로그인해서
등록까지 진행하는 흐름은 검증할 수 없다.

## 실패와 중복 처리

- 진행 중 중복 클릭 차단, 로딩 표시, 서버 생성 ID 확인 후 추가 저장 차단.
- 4xx 확정 거절(408 제외)은 입력값 유지 후 사용자가 명시적으로 재시도 가능.
- timeout/연결 단절/5xx/성공 응답 파싱 실패는 서버 저장 여부가 불확실하다.
  같은 폼에서 추가 저장을 막고 등록 결과 확인을 안내한다. 자동 POST 재시도 없음.
- 서버에 idempotency key/중복 판별 계약이 없어 화면을 다시 열었을 때까지의
  중복 방지는 보장하지 못한다. 목록 조회 구현 후 확인·복구 동선이 필요하다.
- 이탈 시 CancelToken 취소, 늦은 응답으로 화면 변경 금지. 취소가 서버 트랜잭션을
  되돌린다고 가정하지 않는다.

## 후속 개체 API 계획 (별도 브랜치/PR)

| 우선순위 | 작업 ID | 실제 계약과 기존 화면 |
| --- | --- | --- |
| 1 | API-ANIMAL-GET-ANIMALS | GET /api/v1/animals, data.animals 배열. PetListOverviewScreen/PetListWheelScreen의 정적 Preview와 서비스 상태 분리 |
| 2 | API-ANIMAL-GET-ANIMAL | GET /api/v1/animals/{animalId}. PetDetailMainScreen 재사용. nullable character/cooling/weight 등 하위 계약 별도 확인 |
| 3 | API-ANIMAL-UPDATE | PATCH /api/v1/animals/{animalId}. 보낸 non-null 필드만 변경. PetInfoEditScreen은 현재 PetDeleteScreen.infoEditPreview를 재사용하므로 서비스 폼 경계 우선 분리 |
| 4 | API-ANIMAL-DELETE | DELETE /api/v1/animals/{animalId}, 본문 없는 204. 소유권 확인 및 실제 계정·삭제 승인 후 검증. 기록 삭제와 구분 |

AnimalListResponse/AnimalSummaryResponse/AnimalResponse/AnimalUpdateRequest와
서비스의 소유권 검사를 읽었다. 목록 요약에는 species 표시 이름만 있으며 실제
speciesId가 없다. 이름으로 ID를 역추측하지 않는다. 목록·상세에 필요한 종 ID를
백엔드 팀에 확인한다. 수정의 null은 유지 의미라 기존 값을 지우는 별도 정책도 확인한다.
삭제는 기록·캐릭터·사진·경고 cascade 및 사진 파일 후처리가 있어 읽기 검증과 분리한다.

## 검증 제한과 다음 단계

변경 Dart 파일 포맷 검사, `flutter analyze lib test`, 관련 단위/Widget 테스트
88개 및 `git diff --check`가 통과했다. 테스트는 개체 등록, 기존 등록 UI,
종 선택 서비스/앱 동선, 가이드 계약/화면 회귀를 포함한다. 390×844, 360×800,
320×640과 텍스트 1.0/1.5/2.0을 검사했다. 실제 전체 테스트 실행은 하지 않았다.

실서버 공개 종·가이드 GET은 확인했으나 인증이 필요한 개체 POST는 호출하지 않았다.
새 단위/Widget 테스트의 성공 응답은 메모리 Fake/HTTP adapter이며 실제 저장 증거가 아니다.
에뮬레이터 연결 기기와 등록된 AVD가 없어 실제 화면·TalkBack 검증은 미완료다.
기존 APK는 가이드 변경 전 빌드다. 이 작업에서는 APK를 추가 빌드하지 않았다.

다음 단계는 자체 로그인 계약 확정 → 인증 세션/클라이언트 연결 → 승인된 테스트 계정으로
일반 앱 등록·목록 확인 → 응답 유실 복구 및 화면 시각 검증이다. 그 전에는 API 완료로
집계하거나 UI 완료 이력을 변경하지 않는다.
