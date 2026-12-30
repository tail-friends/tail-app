# Android 쿨링 모드 API 구현 및 검증 대기

- API-ANIMAL-CHANGE-COOLING / Figma 05-g / Android
- 브랜치: feat/android-animal-cooling-api
- 앱 기준 develop: 93813e086a1382a61595322d7c9cd6e9c62a9261
- 서버 기준 develop: eb45bc08670e21b7d407341b40e11b8607353d21
- 2026-12-11 공개 OpenAPI와 AnimalController, AnimalCoolingRequest/Response,
  CoolingResponse, AnimalService.changeCooling 계약을 확인했다.

## 계약

Bearer 인증 PUT /api/v1/animals/{animalId}/cooling.
정상은 HTTP 200 / data.cooling={startDate,endDate} 또는 cooling:null이다.
204는 성공 응답이 아니다. 요청은 두 LocalDate 필드이며 이름·상태·기간 수 같은
필드를 추가하지 않는다. startDate:null/endDate:null은 해제이고 startDate만 있으면
종료일 없이 계속된다. 시작 없이 종료일만 전송하거나 종료가 시작보다 빠르면 400.
시작·종료가 같은 날짜는 허용한다. 미래/과거 금지 규칙을 임의로 추가하지 않는다.

현재 활성 쿨링 여부는 detail/feed.status==COOLING을 기준으로 한다.
기간 설정 응답만으로 급여·건강 경고·캐릭터 상태를 앱에서 추정하지 않는다.
API 호출은 출시 정책 승인이나 실제 동물 휴면 유도 지침을 뜻하지 않는다.

## 일반 앱 연결

기존 홈/개체 목록 → 실제 ID의 개체 상세 → 쿨링(휴면) 모드 → 기존 05-g sheet.
Preview의 날짜·저장 안내는 유지하고 service 모드는 실제 detail.cooling으로 초기화한다.
미지정 시작일을 Figma 예시 날짜로 채우지 않는다. 켠 뒤 사용자가 날짜를 확인해야
저장할 수 있다. 종료일 미지정, 설정 해제, 변경 없음·역전 기간 차단을 제공한다.
스위치/달력은 저장 전 로컬 입력만 변경하며 명시적 저장 때 PUT을 보낸다.

기존 ApiClient/AnimalRepository/AppApiScope를 재사용한다. 별도 네트워크나 인증을
추가하지 않는다. capability와 opaque session이 없으면 보호된 요청을 차단한다.
미머지 OAuth 브랜치나 사육장 PR #346에 의존하지 않는다.

PUT 확인 후 공유 목록 mutation revision을 올려 이전 GET을 취소/무효화하고
상세 및 목록을 다시 읽는다. 홈은 기존 공유 목록을 소비하므로 함께 갱신된다.
파생 상태를 다시 읽기 전 상세의 이전 정보를 최신 상태처럼 노출하지 않는다.
다른 개체/선택 ID를 임의로 바꾸지 않는다. 사용자 전환·개체 삭제·화면 종료는
요청을 취소하고 늦은 응답이 기존 데이터를 복구하지 못하게 한다.

중복 저장/진입을 막고 저장 중 닫기/뒤로가기를 제한한다. Timeout/응답 유실/5xx/
잘못된 성공 응답은 결과 불명으로 처리하고 자동 PUT 재시도하지 않는다.
명시적 detail GET → 조회 결과 검토 → 입력 재개 순서로 처리한다.
GET 실패나 다른 최신 조회/수정이 개입하면 결과가 확인된 것으로 처리하지 않는다.

## 실제 검증 대기

공개 Swagger의 HTTP 200만 확인했다. 실제 보호된 PUT/GET은 0건이다.
OAuth 서버 계약 수정과 실제 로그인 이후 승인된 테스트 계정/개체로 다음을 확인한다.

1. 일반 상세에서 실제 animalId와 현재 기간 표시.
2. 시작/종료, 종료일 null, 해제 null/null의 PUT HTTP 200 및 동일 날짜 반환.
3. detail/list/home의 서버 파생 급여 상태/현재 선택 갱신과 다른 개체 보존.
4. 권한/삭제/세션 전환, 중복·취소·Timeout 후 조회 검토.
5. 390×844 / 360×800 / 320×640, 글자 1.0/1.5/2.0 및 실제 TalkBack/화면 비교.

단위/Widget Mock 테스트는 실서버 완료가 아니다. completed:false 유지.
진행률 JSON·iOS·백엔드·Actions·main 변경 없음. APK 빌드 0회.
