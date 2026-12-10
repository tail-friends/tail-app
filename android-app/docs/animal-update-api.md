# Android 개체 수정 API 구현 및 검증 대기

- API 작업 ID: `API-ANIMAL-UPDATE`
- 앱 기준: origin/develop `0321960d59cde63437c3f10b7bf9f39b46aad503` (PR #331 Merge)
- 작업 브랜치: `feat/android-animal-update-api`
- 서버 기준: tail-server develop `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 계약 확인일: 2026-12-10
- Figma: 05-1, 05-5. 기존 UI 퍼블리싱을 새 완료 화면으로 집계하지 않는다.
- 진행 상태: 코드/계약 테스트 구현, 실제 인증 사용자·실서버 PATCH 검증 대기.
  completed:false. 사용자 승인으로 제출하며 실제 서버 검증과 Merge는 별도다.

## 실제 서버 계약

`PATCH /api/v1/animals/{animalId}`는 인증된 소유자만 호출한다.
AnimalController.update는 `@Valid AnimalUpdateRequest`를 받아
`ApiResponse<AnimalResponse>`를 반환한다(정상 HTTP 200).
AnimalService.update / Animal.update 기준으로 null 또는 미전송 필드는 유지한다.

| 필드 | 서버 의미 및 앱 처리 |
| --- | --- |
| name | 30자 이하, 공백만 금지, 서버 strip. 변경된 값만 전송 |
| speciesId | 실제 선택한 서버 종 ID. 미등록 ID는 INVALID_INPUT |
| speciesName | 직접 입력, 40자 이하·공백만 금지, strip. 서버 종 연결 해제 |
| morph | 40자 이하. 빈 문자열로 기존 텍스트 제거 가능 |
| sex | MALE / FEMALE / UNKNOWN. 변경 없으면 미전송 |
| hatchDate | YYYY-MM-DD, KST 오늘 이후 금지. null로 삭제할 수 없음 |
| feedIntervalDays | 1–60 정수. 변경 없으면 미전송 |
| memo | 300자 이하. 빈 문자열로 기존 텍스트 제거 가능 |

speciesId와 speciesName을 함께 보내면 서버는 speciesId를 우선한다. 앱은 둘 중
하나만 직렬화한다. AnimalResponse에는 speciesId가 없으므로 기존 종 표시 이름을
ID로 역추정하거나 직접 입력 종으로 재전송하지 않는다. 사용자가 명시적으로 종을
바꿨을 때만 기존 공개 종 목록 선택기의 실제 ID 또는 직접 입력 이름을 전송한다.

해칭일의 `일자 미상` 상태는 기존 로컬 Preview에는 유효하지만 현재 LocalDate 계약에
저장할 수 없다. 임의로 1일을 넣지 않고 정확한 날짜 선택을 안내한다. 날짜 삭제도
현재 계약에서 지원하지 않는다. 모프/메모를 null로 보내 삭제한 척하지 않는다.

AnimalResponse는 기존 상세 DTO/Domain을 재사용한다. 응답 ID 불일치, null/malformed
data는 실패다. 사육장·쿨링·캐릭터·사진·알림 시각은 이 PATCH 필드가 아니다.
다른 사용자 개체와 없는 개체는 서버가 동일하게 404 ANIMAL_NOT_FOUND로 처리한다.

출처:
- `src/main/java/com/tailfriends/animal/controller/AnimalController.java`
- `src/main/java/com/tailfriends/animal/dto/AnimalUpdateRequest.java`
- `src/main/java/com/tailfriends/animal/dto/AnimalResponse.java`
- `src/main/java/com/tailfriends/animal/service/AnimalService.java`
- `src/main/java/com/tailfriends/animal/domain/Animal.java`
- 서버 ServiceTest의 보낸 필드만 수정/직접 입력 종 연결 해제 시나리오 확인.
  서버 테스트 자체를 이 작업 환경에서 실행한 것은 아니다.

## 일반 사용자 화면과 상태

- 홈/내 개체 목록 → 기존 실제 ID의 상세 → 수정 → 기존 05-1 폼.
- 기존 폼 레이아웃/Glass/Mist/Jua/에셋 재사용. 초기값은 실제 상세 응답이다.
- 이름·모프·성별·해칭일·종·급여 주기·메모 수정, 입력 검증, 변경분만 전송.
- 저장 중 폼 입력/중복 저장을 차단하고 뒤로가기는 결과 확인까지 대기시킨다.
- 수정하지 않은 폼의 취소는 PATCH하지 않고 기존 상세를 유지한다.
- 05-5는 기존 휠을 재사용한다. 서버 계약의 1–60일을 선택한 뒤 수정 폼에서 최종 저장.
  Preview의 1–21일·알림 시간 예시는 유지하며 서비스 모드에서는 미지원 알림 시각과
  정적 다음 급여일을 표시하거나 저장하지 않는다.
- 성공 응답은 공유 AnimalListController의 같은 ID 요약과 현재 상세에 먼저 반영한다.
  선택 ID를 유지하고 목록을 재조회한다. 이전 GET은 취소·세대 검사로 무효화한다.
  재조회 실패 시 마지막 확정 요약은 보존한다. 홈/목록/상세는 같은 저장 결과를 사용한다.
- 계정/세션 전환 시 폼을 숨기고 이전 요청을 취소한다. 이전 성공·실패 응답은 버린다.
- 400: 입력 유지/수정 안내. 401: 공유 세션 비우기. 403/404: 권한/접근 불가 안내.
- Timeout/네트워크/취소/5xx/잘못된 응답: 반영 여부 불명. PATCH 자동 재시도 금지.
  GET으로 서버 내용을 확인하고 실제 서버 필드를 표시한다. 사용자가 명시적으로
  서버 내용을 폼에 불러온 뒤 다시 편집할 수 있다. 기존 입력을 자동 삭제하지 않는다.
  결과 불명 상태에서 상세로 복귀해도 GET으로 상세·목록을 다시 확인한다.
- 위 로직은 Mock/단위/Widget 검증이다. 현재 일반 앱의 실제 인증 capability는 닫혀
  있으므로 로그인 없이 보호된 API를 호출하거나 수정 폼에 진입하는 우회는 만들지 않는다.
- 기존 Debug Preview·로그인 시작점 유지. iOS/Backend/.github/진행률 JSON 변경 없음.

## 검증과 실제 통신 제한

`test/features/pets/animal_update_api_test.dart`는 기존 상세 합성 Fixture와
Mock HTTP adapter를 사용한다. 실제 계정 응답을 캡처한 자료가 아니다.
2026-12-10 최종 관련 15개 테스트 파일에서 330개 통과(신규 수정 API 테스트 55개 포함).
변경 Dart 14개 파일 포맷 검사, flutter analyze lib test 및 git diff --check 통과.
전체 앱 테스트나 실제 서버 테스트를 330개로 집계한 것은 아니다.

검증 범위: 직렬화/변경분/공백·길이·날짜·수량 검증, PATCH 경로/ID/인증 차단,
누락·잘못된 응답, 400/401/403/404, 중복 저장, 오래된 GET/세션 응답 무효화,
성공 후 상세·목록·홈 Widget 갱신, 결과 불명 재조회/복귀, 종 ID/직접 입력,
날짜·종 선택 취소, 해칭일 미상 차단, 05-5 연결, 3개 크기×글자 1/1.5/2.

실제 인증 토큰 발급이 불가능해 보호된 PATCH/GET 요청은 전송하지 않았다.
실서버 HTTP 200 또는 실제 개체 수정 성공을 주장하지 않는다. ADB 연결 기기와
등록된 AVD가 없어 이 작업의 에뮬레이터·실제 TalkBack·새 Figma 시각 비교는 미검증이다.
APK 빌드/Hot Reload/Hot Restart/clean/캐시 삭제는 실행하지 않는다.

## 로그인 구현 후 검증

1. 승인된 테스트 계정의 실제 로그인과 현재 capability/session을 연결한다.
2. 일반 홈/목록 → 상세 → 정보 수정/급여 주기에서 변경한 필드만 PATCH되는지 확인한다.
3. HTTP 200과 실제 반환 ID/필드, 같은 ID의 GET/목록/홈/선택 상태를 확인한다.
4. 직접 입력 종 연결 해제 및 서버 종 변경을 승인된 테스트 개체에서만 확인한다.
5. 취소/변경 없음/빈 문자열/해칭일 한계, 오류/오프라인/중복/계정 전환을 확인한다.
6. 응답 유실 시 쓰기를 반복하지 않고 재조회하여 실제 반영 여부를 확인한다.
7. 최종 PR HEAD 전체 SHA·실제 HTTP·일반 사용자 동선·검증 시각을 기록한다.
   완료 조건 확인 후에만 기존 메타데이터/재집계로 반영한다.

서버에 nullable speciesId 제공과 해칭일 삭제/일자 미상 계약, 동시 수정 충돌 정책
(현재 ETag/revision 미제공)을 확인할 필요가 있다. 다른 클라이언트의 동시 수정까지
막는 기능은 이 계약에서 제공되지 않는다. 다음 개체 삭제 API는 독립 작업으로 한다.

작업 중 origin/develop에 iOS PR #332의 5커밋이 추가되었다(최종 확인
`8f9940c34afe4af6def302da5296a8c8137fd16c`). Android 파일과 경로 중복이 없으며
이번 작업에는 병합/재배치하지 않았다. 인증 보존 브랜치와 ZIP SHA-256은 그대로다.

저장공간(GiB): build 11.319826 → 11.320134(+약 0.315 MiB), .dart_tool
0.466465 → 0.466465, C 드라이브 여유 132.456371 → 132.439564.
디스크 여유 변화에는 다른 프로세스 사용량이 포함될 수 있다. APK 빌드 0회,
불필요한 빌드/클린/캐시 삭제/산출물 복사 없음. 비정상 증가를 관찰하지 않았다.
