# Android 평소 사육장 변경 API 구현 및 검증 대기

- ID: `API-ANIMAL-CHANGE-HOME`, Figma `09-2`, Android
- 브랜치: `feat/android-animal-change-home-api`
- 앱 기준: origin/develop `133f5dbe79f3b3517325003cb48e925b64fc87fd`
- 서버 기준: tail-server develop `b51cec7718f4aba71a6debeceea937d5fc3b8aac`
- 확인일: 2026-12-10. 실제 인증 앱 검증 전 `completed:false`.
- 삭제 PR #338은 develop에 Merge 완료(merge SHA 060f357cf37a269db67b531dc62e9be01bad9fa7).
- Google/Kakao OAuth 확정, Android 콘솔 등록 대기. 인증 보존 브랜치는 유지하며
  이 작업에서 OAuth 코드/설정/키/SDK를 수정하지 않는다.

## Swagger와 소스 비교

승인된 Origin `https://tail-api.https.gsmsv.site`에서 공개 문서만 읽었다.
`/swagger-ui/index.html`, `/swagger-ui/swagger-initializer.js`,
`/v3/api-docs/swagger-config`, `/v3/api-docs` 모두 HTTP 200이었다.
initializer에 기본 Petstore URL 문자열이 남아 있으나 실제 configUrl은
`/v3/api-docs/swagger-config`이며, Tail Friends OpenAPI JSON을 직접 비교했다.
이 HTTP 200은 보호된 PATCH/GET의 통신 검증 결과가 아니다.

| 항목 | 실제 계약 |
| --- | --- |
| Method/Path | PATCH /api/v1/animals/{animalId}/home |
| 인증 | 현재 사용자 Bearer 세션 |
| Request | home 또는 enclosureId 중 하나 |
| home | DESERT/FOREST/ROCK/NIGHT/POND, 소스는 대소문자 무관 수신 |
| Response | HTTP 200, ApiResponse.data={home,enclosureId} |
| 기본 테마 응답 | home은 소문자, enclosureId=null |
| 사진 테마 응답 | home=null, enclosureId는 소유한 서버 사육장 ID |

Swagger 요청 enum은 대문자로 나열되지만 설명과 소스 JsonFormat은 대소문자 무관이다.
앱은 소문자로 전송한다. 필드명/경로/응답 200은 Swagger와 소스가 일치한다.
두 필드 중 하나만 있어야 하는 XOR 검증은 소스의 @AssertTrue에 있으나 Swagger
schema만으로는 충분히 표현되지 않는다. null/null로 지정 해제하는 기능은 지원하지 않는다.

AnimalService.changeHome는 home이면 사진 사육장 연결을 비우고 기본 테마를 저장한다.
enclosureId면 현재 사용자가 소유한 사육장을 잠금 조회한다. 기본 테마 사육장 ID면
그 home으로 정규화하고, 사진 테마 ID면 enclosureId를 저장한다. 없거나 남의 개체는
ANIMAL_NOT_FOUND, 없거나 남의 사육장은 ENCLOSURE_NOT_FOUND다.
앱은 ID를 생성하거나 종/이름/화면 순서에서 추정하지 않는다.

출처(위 서버 SHA): AnimalController, AnimalHomeRequest/Response, AnimalService,
Animal/AnimalStatusService/CharacterSummaryResponse, EnclosureController/Service,
EnclosureListResponse/EnclosureSummaryResponse/BackgroundResponse.

## 선행 사육장 목록 의존성

기본 5개 테마는 home enum으로 변경하므로 목록 API 없이 독립 구현할 수 있다.
이번 일반 UI는 이 경로를 구현한다. `API-ENCLOSURE-GET-ENCLOSURES`의 Android 구현은
없으며 사진 사육장 ID를 선택하는 완전한 경로에는 필요하다. 기존 카탈로그의 이
의존성을 삭제/완료 처리하지 않는다. 사진 선택을 임의 ID/예시 데이터로 대체하지 않는다.

DTO/Repository는 실제 enclosureId 계약도 처리하지만 이번 UI의 사진 카드는 미연결
안내만 표시한다. 기존 현재 설정이 사진 테마면 서버가 준 ID를 표시할 수 있다.
사진 선택은 독립 사육장 목록 API 작업 후 연결해야 한다. 서로 다른 API 코드를
이 브랜치에 섞지 않는다. 사진 업로드/사진 테마 생성은 구현하지 않는다.

GET /api/v1/enclosures도 인증 필수이며, EnclosureService.getEnclosures는 최초 조회 시
없는 기본 사육장 5개를 서버에서 생성한다. 순수한 무변경 조회로 간주하면 안 된다.
이 작업에서는 해당 GET도 보내지 않았다. 향후 실제 검증은 승인된 계정/테스트 데이터로 한다.

## 현재 설정의 조회 한계

AnimalResponse의 최상위에는 home/enclosureId가 없다. 저장한 캐릭터가 있을 때만
character.home/enclosureId에서 확인할 수 있다. 미지정이면 서버가 종 기본 home을
계산하고, 직접 입력 종은 기본값이 null일 수 있다. 캐릭터가 없으면 character=null이라
GET만으로 설정을 확인할 수 없다. 앱은 사막을 임의로 사용 중 처리하지 않는다.

PATCH 성공 응답은 실제로 확인한 별도 설정으로 현재 세션의 개체 ID별 상태에 보관한다.
캐릭터가 없는 경우에도 이 응답을 표시할 수 있지만 캐릭터 객체 자체를 생성하지 않는다.
관측 가능한 새 상세 GET은 설정을 갱신하고, 캐릭터 없는 GET으로 임의 값을 만들지 않는다.
앱 재시작/새 세션에서 확인할 수 없는 값은 다시 미확인이다. 사용자 설정을 로컬 DB에 저장하지 않는다.

## 구현과 상태 동기화

- 기존 ApiClient/AnimalRepository/AppApiScope의 인증 capability를 재사용한다.
- 실제 animalId, 정확한 Request와 HTTP 200 및 Response XOR/enum/ID를 검증한다.
- 일반 상세의 기존 사육장 pill → 기존 TerrariumThemeScreen의 service 모드.
- 기존 Mist/Glass/Jua/배경/플레이스홀더/6카드 레이아웃 재사용. Preview 동작 유지.
- 기본 테마의 로컬 선택/취소/변경 없음/저장, 요청 중 중복과 뒤로가기 방지.
- 성공 응답을 공유 ID별 상태에 게시하고 목록과 상세를 재조회한다. 선택 ID와 다른 개체
  정보를 유지한다. 목록/홈에는 없는 API 필드를 임의로 추가하지 않으며 같은 공유 상태를 사용한다.
- 기존 상세 GET을 무효화하여 이전 응답이 변경 결과를 덮어쓰지 않도록 한다.
- 삭제/세션 전환은 설정 캐시도 제거하고 이전 성공/실패 응답을 무시한다.
- 400/401/403/404, Timeout/연결 실패/취소/잘못된 응답을 구분한다.
- 결과 불명은 자동 PATCH 재시도하지 않는다. 명시적 상세 GET 후 관측된 설정을
  확인하고 다시 선택한다. 잘못된 ID, 더 최신 조회/변경, 세션 전환은 재조회 응답을 무효화한다.
- GET이 성공해도 character=null이면 결과 확인 불가(unobservable)다. 저장 성공을
  선언하지 않고 자동 재시도도 막는다. 별도 최상위 home 조회 계약을 서버 팀에 요청해야 한다.

## 실제 검증 대기

공개 Swagger 문서 외에 보호된 PATCH/GET은 0회다. Mock/계약/Widget 테스트는 실제
인증 사용자 응답 또는 로그인 후 일반 앱 실서버 검증을 대체하지 않는다.
OAuth 콘솔 등록과 실제 앱 로그인 후 승인된 계정에서 다음을 검증한다.

1. 일반 홈/목록 → 상세 → 09-2 → 기본 테마 선택/취소/동일 값/저장.
2. HTTP 200과 home/enclosureId, 실제 같은 animalId의 상세·목록·홈·선택 동기화.
3. 401/403/404 및 오프라인/Timeout/응답 유실/빠른 클릭/계정 전환/취소.
4. 캐릭터 있는/없는 개체, 미지정/직접 입력 종/사진 테마의 현재 설정과 재조회 한계.
5. 독립 목록 API 구현 후 실제 소유한 enclosureId 선택, 기본 ID 정규화와 사진 ID 검증.
6. 검증 시각/실제 응답/일반 사용자 동선/최종 PR HEAD 전체 SHA를 기록한 뒤 완료 기준 판단.

최종 관련 11개 테스트 파일의 392개가 통과했다(신규 사육장 변경 57개 포함).
flutter analyze lib test 문제 없음, 변경 Dart 14개 포맷 검사와 git diff --check 통과.
전체 앱 테스트나 실제 서버 검증 결과로 표시하지 않는다.

작업 전후 GiB: build 11.320157 → 11.320276, .dart_tool 0.466465 → 0.466465,
C 여유 129.953888 → 129.634178. 두 프로젝트 캐시 증가 합계 약 0.122 MiB다.
드라이브 여유는 약 0.320 GiB 줄었으며 프로젝트 캐시 증가와 일치하지 않는다.
해당 차이를 전부 이 작업 탓으로 단정하지 않으며 다른 프로세스/전역 캐시 등의
원인은 미확인이다. 파일/캐시를 정리하지 않았다. APK 빌드 0회, Hot Reload/Restart 0회.

ADB 기기와 등록된 AVD가 없어 실제 Android 화면/새 Figma 비교는 미실행이다.
자세한 검증 기록은 최종 보고와 로컬 보고서에 남긴다. APK 빌드/clean/
캐시 삭제/중복 작업 폴더/실제 사진 변경을 수행하지 않는다. 실제 에뮬레이터·TalkBack·
새 Figma 비교를 하지 않은 경우 완료로 표시하지 않는다. iOS/Backend/.github/진행률 JSON은 변경하지 않는다.
