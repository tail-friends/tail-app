# 개체 상세 조회 API 연결 준비

실서버/일반 사용자 경로 검증 대기 상태는 [누적 목록](api-verification-backlog.md)에
함께 기록한다. 인증 전에도 계약·코드·테스트 구현은 진행하며 실제 연동 완료와 구분한다.

- 작업 ID: `API-ANIMAL-GET-ANIMAL`
- 앱 기준: origin/develop `1ff3c052bd852c93f3839e5f06d40ab4d9ed2b1a` (PR #328 Merge)
- 서버 출처: tail-friends/tail-server develop
  `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 실제 확인: AnimalController, AnimalService, AnimalStatusService, AnimalResponse,
  WeightSummaryResponse, CharacterSummaryResponse/CharacterResponse, CoolingResponse,
  ShedSummary, Mood, AlertResponse와 관련 enum.

## 실제 계약

인증된 `GET /api/v1/animals/{animalId}`는 HTTP 200 ApiResponse.data에 상세 객체를
반환한다. 서비스가 currentUser로 소유권을 확인하며 없거나 남의 개체는 같은
ANIMAL_NOT_FOUND(404)로 숨긴다. 403은 별도의 접근 권한 상태로 처리한다.

| 필드 | 사용 방식 |
| --- | --- |
| id, name, species, morph | 실제 ID/이름/종 표시명/nullable 특징 |
| sex, hatchDate, memo | nullable enum/LocalDate/문자열, 예시값으로 대체하지 않음 |
| feedIntervalDays, feed | 기존 FeedResponse 재사용, 서버 계산 날짜/상태 표시 |
| shed | 마지막 탈피일, 완탈 여부, 평균 간격, 예상일은 nullable. inBluePhase는 boolean |
| weight | latest/diff는 nullable decimal. null을 0g로 바꾸지 않음 |
| character | nullable. shape/patternType/colors/home/enclosureId 계약 보존 |
| cooling | nullable. startDate, nullable endDate. 현재 휴면 여부는 feed.status 기준 |
| alerts | id/animalId/type/message/status/createdAt, enum·소유 개체 ID 확인 |
| mood | SLEEPING/UNWELL/HUNGRY/FEED_DAY/JUST_SHED/NORMAL, 서버 상태만 표시 |

목록 요약과 상세 Domain을 분리했다. 반환 ID가 요청 ID와 다르거나 성공 data가
null이면 invalidResponse로 거절한다. 날짜·enum·숫자·중복 경고 ID·경고 animalId도
확인한다. 실제 기록 목록과 체중 그래프 데이터는 이 API에 없다.

## 사용자 경로와 Preview 경계

- 일반 홈의 개체 선택은 기존 picker를 유지한다. 선택된 홈 Hero 카드로 상세를 연다.
- 일반 `/animals` 목록 카드 선택은 실제 animalId로 상세를 연다.
- 홈/상세의 선택용 목록은 selectionOnly 모드로 결과만 반환하여 중첩 상세를 만들지 않는다.
- 상세 제목에서 개체를 전환하면 이전 GET을 취소하고 새 ID의 상세를 조회한다.
- 기존 PetDetailMainScreen에 service 생성자를 추가했다. Figma 배경·Glass·아이콘·
  영역 구성은 재사용하고 기존 preview 생성자와 관련 하위 Preview를 유지한다.
- 실제 화면에는 서버 이름/종/특징/성별/해칭일/메모/급여·탈피·체중 요약/쿨링/
  참고 경고를 표시한다. 정적 체중 그래프와 최근 기록 예시는 서비스 모드에서 제거한다.
- 캐릭터 데이터는 파싱하지만 실제 캐릭터 렌더러는 구현하지 않는다. 기존 사진
  placeholder를 유지하고 표시 미연결 상태를 알린다. 임의 이미지는 추가하지 않는다.
- 수정·삭제·사육장 변경·쿨링/기록 저장은 구현하지 않았다. 서비스 모드 버튼은
  미연결 안내만 제공하며 실제 화면에서 정적 Preview로 이동해 성공을 가장하지 않는다.

## 인증과 요청 상태

기존 AnimalRepository.canRead와 AppApiScope의 Repository/AnimalListController를
재사용한다. 현재 일반 앱은 capability=false, session identity=null이므로 실제
보호된 GET을 전송하지 않는다. 로그인 시작 화면과 보존된 인증 브랜치는 유지했다.

화면 소유 AnimalDetailController는 목록 Controller의 실제 세션 identity 변경을
관찰한다. 계정 변경/로그아웃/의존성 제거 시 이전 상세와 선택 ID를 지우고 진행
요청을 취소한다. 새 계정에서 이전 계정 개체 ID를 자동 재조회하지 않는다.
401은 목록 세션도 초기화한다. 403/404는 상세 데이터를 지우고 별도 안내를 표시한다.

동일 ID 동시 요청은 하나로 합치고 ID 변경/강제 갱신은 이전 요청을 취소한다.
세대·세션·CancelToken을 확인하여 오래된 성공/실패가 현재 화면을 덮지 못하게 한다.
이탈 시 취소와 listener 해제를 수행한다. 네트워크 오류는 사용자 재시도를 제공한다.

후속 수정 작업은 detail.invalidate() → 같은 세션에서 목록 강제 갱신 → 해당 ID
재조회로 연결할 수 있다. 삭제 작업은 상세를 비우고 목록 갱신 후 복귀해야 한다.
이번에는 해당 변경 API를 호출하거나 구현하지 않았다.

## 사육 가이드 연결 제한

**현재 AnimalResponse에는 speciesId가 없다.** species는 표시 이름뿐이며 직접 입력
종인지도 이 문자열만으로 판단할 수 없다. 이름으로 SpeciesRepository 목록을 검색해
임의 ID를 붙이지 않는다. 기존 가이드 자동 연결은 이 계약 때문에 보류한다.

대신 제한을 안내한 뒤 기존 HusbandryGuideScreen.service를 열어 사용자가 명시적으로
종을 선택하도록 연결했다. 기존 SpeciesRepository/SpeciesGuideRepository를 그대로
사용하며 상세의 종과 선택한 가이드를 자동으로 연관시키거나 저장하지 않는다.
버튼을 누르기만 해서는 특정 종 가이드를 자동 요청하지 않는다.

자동 연결을 위해 백엔드 팀에 nullable speciesId와 직접 입력 종의 null 의미를
추가 계약으로 확인해야 한다. 승인·구현 전에는 DTO에 임의 필드를 만들지 않는다.

## 검증과 미완료

Fixture `test/fixtures/animals/detail-contract.json`은 실제 DTO를 기준으로 만든
합성 데이터이며 실서버 인증 사용자 응답 캡처가 아니다. Mock/HTTP adapter는 테스트
안에서만 사용한다. 실제 Bearer 토큰이나 가짜 로그인은 앱에 추가하지 않았다.

관련 테스트 408개가 통과했다. 상세 DTO/GET 경로/ID·null·enum·401/403/404·오류·
재시도·전환 경쟁·세션 초기화·취소·가이드 수동 선택과 기존 목록/등록/종/홈/
상세 Preview 회귀를 포함한다. 390×844/360×800/320×640과 글자 1.0/1.5/2.0을 검사했다.
전체 저장소 테스트가 아닌 변경 영향 범위의 테스트다.

실제 로그인 후 사용자 경로, 보호된 개발 서버 응답, 에뮬레이터 시각/TalkBack 검증은
미완료다. API 완료로 집계하지 않으며 completed:false를 유지한다. 최종 HEAD 전체
SHA는 사용자 승인 후 커밋·검증 단계에서 기록한다. 이번 APK 빌드는 0회다.
