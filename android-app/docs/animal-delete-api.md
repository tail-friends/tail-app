# Android 개체 삭제 API 구현 및 실서버 검증 대기

- 작업 ID: `API-ANIMAL-DELETE`, Figma `05-2`, Android
- 브랜치: `feat/android-animal-delete-api`
- 앱 기준: origin/develop `e9b3a5eae304659774fe3008718ced6e4e5146d9` (PR #335 Merge)
- 서버 기준: tail-server develop `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 계약 확인일: 2026-12-10. 사용자 승인으로 제출하며 실제 서버 검증과 Merge는 별도다.
- 실제 인증 세션·승인된 테스트 데이터가 없어 보호된 요청은 보내지 않았다.
  코드 구현과 Mock 검증이며 API 완료가 아니다. `completed:false` 유지.

## 실제 백엔드 계약과 삭제 범위

`AnimalController.delete`: `DELETE /api/v1/animals/{animalId}`, HTTP 204,
본문 없음. 요청 Body/임의 Query를 보내지 않는다.
`AnimalService.delete`: 현재 사용자 ID로 소유 개체를 찾고 사진 파일 정리를 예약한
뒤 트랜잭션에서 개체를 삭제한다. 없는 ID와 다른 사용자 ID는 같은
`404 ANIMAL_NOT_FOUND`다. 404만 보고 삭제 요청이 성공했다고 판정하지 않는다.

확인한 Service와 Flyway SQL 기준:

| 대상 | 개체 삭제에 따른 서버 처리 |
| --- | --- |
| 해당 개체 기록(logs), 캐릭터 | ON DELETE CASCADE |
| 사진 행, 건강 경고, 건강 체크 | ON DELETE CASCADE |
| 해당 개체에 연결된 일정 | ON DELETE CASCADE. animal_id가 null인 공통 일정은 해당 없음 |
| 합사 배치 연결(enclosure_animals) | 연결 행 CASCADE, 사육장 자체 삭제와 다름 |
| 포인트 내역 | 개체/기록 참조 SET NULL, 내역 자체 삭제와 다름 |
| 번식 기록 | male_id/female_id SET NULL, 번식 기록 자체 삭제와 다름 |
| 사진 파일 | PhotoFileRemover가 트랜잭션 커밋 후 정리 시도. 롤백이면 유지 |

사진 파일 삭제 실패는 서버 로그에만 남는다. 따라서 204를 사진 저장소의 모든
실물 파일 삭제까지 별도로 검증한 응답으로 취급하지 않는다. 앱은 파일/캐시/DB를
직접 삭제하지 않는다. 배포 서버 DB나 실제 삭제 결과는 이 작업에서 검증하지 않았다.

출처(모두 위 서버 SHA):
- `src/main/java/com/tailfriends/animal/controller/AnimalController.java`
- `src/main/java/com/tailfriends/animal/service/AnimalService.java`
- `src/main/java/com/tailfriends/photo/service/PhotoFileRemover.java`
- `src/main/resources/db/migration/`의 create_logs, create_characters,
  create_photos, create_health_alerts, create_health_checks, create_schedules,
  create_enclosure_animals, create_point_histories, create_breedings SQL.

## Repository와 화면 연결

- 기존 AnimalRepository에 인증 capability 기반 delete를 추가한다. 실제 양수 ID만 받는다.
- ApiClient의 기존 204 무본문 처리를 재사용하고 호출별 expectedStatusCode 옵션을
  추가한다. DELETE는 정확히 204만 성공이다. 200/201/202를 완료로 오인하지 않는다.
  기존 GET/POST/PATCH는 옵션을 주지 않아 기존 동작을 유지한다.
- 일반 홈/목록 → 실제 ID의 상세 → `이 친구 삭제` → 기존 05-2 확인 UI.
- 기존 PetDeleteScreen에 deleteService 모드를 추가한다. 실제 상세 필드와 대상 이름을
  읽기 전용으로 표시하며, 응답에 없는 기록 개수를 `32개` 등으로 만들지 않는다.
- 기존 Preview의 정적 예시/미연결 동작은 유지한다. 일반 삭제 모드에서는 수정 저장
  버튼을 노출하지 않는다. Glass/Jua/배경/확인 카드/44px 터치를 재사용한다.
- 취소는 확인 카드를 닫고 기존 데이터를 유지한다. 다시 열기는 새 요청을 만들지 않는다.
- 명시적인 삭제 확인만 DELETE한다. 진행 중 중복 확인과 정상 뒤로가기는 차단하고
  결과를 기다린다. 강제 화면 해제/세션 변경은 요청 취소와 늦은 응답 무효화로 처리한다.
- 인증 전에는 destructive 확인 UI를 열지 않는다. 로그인 시작점과 인증 보존 브랜치를
  건드리지 않고 가짜 로그인/토큰/개발 로그인으로 우회하지 않는다.

## 성공 후 동기화 및 늦은 응답

204 확인 후 공유 목록에서 대상 ID만 제거하고 선택을 유지/갱신한다. 선택된 개체를
지웠을 때만 남아 있는 실제 목록의 첫 ID를 선택하며, 마지막 개체면 selectedId=null이다.
기존 내 개체 목록의 빈 상태와 홈의 첫 친구 등록 상태를 재사용한다.

현재 세션의 제거 ID 집합은 삭제 전 GET과 이후 지연된 목록 응답을 걸러낸다.
상세 Controller는 대상 데이터를 비우고 GET을 취소하며 제거된 ID를 재조회하지 않는다.
늦은 PATCH도 제거된 ID를 다시 게시하지 못한다. 다른 개체의 기존 PATCH 이벤트를
삭제 이벤트 때 재생하지 않는다. 목록 재조회는 기존 Controller가 담당한다.
일반 삭제 성공 후 확인 화면과 해당 상세 경로를 종료한다. 다른 개체 데이터는 보존한다.
세션 변경 시 제거 ID 집합과 이전 계정의 목록/선택 상태를 초기화한다.

## 실패와 결과 불명

- 400: 요청 거절. 기존 상태 유지, 명시적 확인으로만 다시 요청 가능.
- 401: 공유 세션과 이전 데이터를 비우고 화면을 가린다.
- 403: 권한 안내. 404: 없음/접근 불가 안내. 둘 다 삭제 성공이 아니다.
- Timeout/연결 실패/취소/5xx/잘못된 응답: 반영 여부 불명, 데이터 유지.
- DELETE 자동 재시도 없음. 사용자가 명시적으로 인증된 전체 목록을 다시 조회한다.
- 재조회에 대상이 있으면 확인 상태로 돌아갈 수 있지만 자동 DELETE하지 않는다.
- 재조회에 대상이 없으면 `absent`다. 내 목록에서 더 이상 확인되지 않는다는 뜻이며
  이 DELETE 요청으로 실제 삭제됐다고 확정하는 `deleted`와 구분한다.
  해당 ID를 현재 계정의 이동 대상에서 제거하고 목록으로 안전하게 복귀할 수 있다.
- 재조회 실패/읽기 404는 삭제 증거가 아니다. 조회 중 계정/다른 수정/더 최신 목록
  요청이 발생하면 그 응답을 버린다. 다른 개체의 최신 상태를 이전 응답으로 덮어쓰지 않는다.
- 현재 목록 API는 전체 비페이지형이다. 향후 pagination 계약이 바뀌면 일부 페이지의
  부재를 전체 부재로 해석하지 않도록 재조회 절차도 변경해야 한다.

## 검증과 남은 작업

계약 기반 합성 Fixture/Mock HTTP adapter와 Widget 테스트를 사용했다. 실제 인증 사용자
응답을 캡처한 자료가 아니다. 실행 개수/결과/용량은 최종 보고 및 로컬 검증 기록에 남긴다.
실제 DELETE 0회, 실제 204 응답 미검증, 로그인 후 일반 사용자 동선 미검증이다.
ADB 기기와 등록된 AVD가 없어 에뮬레이터·실제 TalkBack·새 Figma 시각 비교는 미실행이다.
기존 에셋과 Preview 회귀 검사로 확인한 범위를 시각 검증 완료로 표시하지 않는다.

실제 로그인 구현 후 승인된 테스트 계정·삭제 가능한 테스트 개체를 확보하고:
1. 일반 홈/목록 → 상세 → 대상 이름/ID/연관 삭제 안내 → 취소/명시적 확인을 검증한다.
2. HTTP 204와 무본문, 동일 ID의 상세/목록·홈·선택 전환, 마지막 개체 빈 상태를 확인한다.
3. 다른 개체/공통 일정/포인트·번식 참조 및 서버 사진 정리 정책을 팀과 검증한다.
4. 401/403/404, 오프라인/Timeout/응답 유실, 재조회·계정 전환·중복 클릭을 확인한다.
5. 실제 결과와 일반 앱 경로, 검증 시각, 최종 PR HEAD 전체 SHA를 기록한다.
6. 완료 조건 충족 후 기존 PR 메타데이터/재집계를 사용한다. 진행률 JSON을 직접 고치지 않는다.

다음 독립 작업은 실제 계약을 확인한 개체 사육장 변경/쿨링 변경 API를 검토한다.
이 작업에서 해당 Endpoint나 인증 기능, iOS/Backend/GitHub Actions를 구현하지 않는다.
