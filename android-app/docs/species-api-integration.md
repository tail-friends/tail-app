# API-SPECIES-GET-SPECIES-LIST

`GET /api/v1/species`만 호출한다. query/body 파라미터는 추가하지 않았다.
Controller/DTO 기준: tail-server develop `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`.
Category는 현재 reptile 하나다. 도마뱀/뱀/거북 UI 탭은 실제 Shape의
gecko/lizard, snake, turtle에 대응하고 모르는 shape는 기타에 표시한다.
서버 category/shape 원문과 실제 ID는 유지하며 새 종 코드/ID를 만들지 않는다.

Species DTO → Repository → 기존 선택 시트 및 등록 폼으로 주입한다. 선택 결과는
serverId가 있는 서버 항목과 serverId가 null인 직접 입력을 구분한다. 취소는 폼을
변경하지 않으며 급여 주기 자동 설정/실제 등록 저장은 구현하지 않는다.
검색은 이름·별칭·영문명·학명에 대한 로컬 필터다. 카테고리 전환은 HTTP 요청을
추가하지 않는다. 로딩/빈 목록/오류/재시도 및 화면 dispose 시 CancelToken을 처리한다.

기존 기본 Preview 생성자와 예시 UI는 유지된다. API를 사용하는 호출부는
`PetRegistrationScreen(speciesRepository: ...)` 또는 `showServiceSpeciesPicker`를
명시적으로 사용한다. Repository 오류 시 예시 목록으로 대체하지 않는다.
실제 앱의 로그인 시작점은 유지하며 인증을 우회하는 production 경로를 추가하지 않는다.

승인된 서버 설정 후 독립 Debug 진입점으로 확인할 수 있다.

```text
flutter run --target lib/species_api_preview.dart --dart-define=TAIL_API_ENV=development --dart-define=TAIL_API_DEV_URL=https://tail-api.https.gsmsv.site
```

Profile/Release에서는 기존 main으로 복귀한다. 백엔드 팀 승인 개발 origin은
`https://tail-api.https.gsmsv.site`다. `/api/v1`을 환경값에 중복해서 넣지 않는다.
Docker 설치나 로컬 서버 구축은 하지 않는다. HTTPS 검증은 유지한다.

2026-12-08 실제 GET은 HTTP 200, success:true, error:null, 종 10개를 반환했다.
기존 ApiClient/Repository로 직접 HTTPS 요청해 10개 전체를 정상 파싱했다.
실제 nullable 필드, 소수점 환경 범위 및 고유 ID 1~10이 DTO와 일치했다.
도마뱀 5개, 뱀 4개, 거북 1개이며 python 검색과 볼 파이톤 ID 6 반환도 확인했다.
공개 응답은 `test/fixtures/species/`에 출처와 함께 보관하며 런타임 fallback으로 쓰지 않는다.
Swagger는 검증 근거에 포함하지 않고 Controller/DTO와 비교했다.
Android Pixel 9 Pro(API 35)에서도 기존 등록 폼 → 종 선택 시트에서 실제 목록을
표시했다. 도마뱀/뱀 필터 전환, python 검색, 볼 파이톤 선택과 서버 ID 6의
콜백 반환을 화면 캡처로 확인했다. Debug 결과 안내만 추가했고 실제 개체 저장은 없다.
처음 시도한 Pixel 4는 adb offline 상태였으며 기존 Pixel 9 Pro로 동일 APK를 실행했다.
실서버 응답 Fixture 포함 관련 테스트 55개와 변경 범위 analyze/format이 통과했다.
실제 Android HTTPS 실행 확인을 위해 Preview APK를 1회 빌드했다.
위 결과는 PR #317의 독립 Debug 경로 검증 이력이다.

## 일반 앱 의존성 연결

`TailFriendsApp`은 환경 설정으로 ApiClient와 SpeciesRepository를 한 번 생성하고
Navigator 위의 AppApiScope로 제공한다. 요청은 종 선택 시트를 열 때 시작하며
앱 종료 시 Client를 정리한다. 일반 HomeScreen → PetRegistrationScreen은 이
Repository를 사용한다. 개별 테스트/호출부의 명시적인 Repository 주입은 우선한다.
환경 설정이 없으면 로그인 화면은 실행되며 종 목록 조회는 오류 상태로 처리한다.
예시 목록으로 대체하지 않는다. 기존 독립 Preview 및 명시적 `.preview()`는 유지한다.

일반 앱 실행에도 위 명령의 target을 `lib/main.dart`로 바꾸고 같은 환경값을 사용한다.
현재 로그인 버튼은 미구현 안내만 표시하므로 로그인 → 홈 → 등록의 실제 사용자
경로는 아직 접근할 수 없다. 홈 → 등록 의존성 전달은 Widget 테스트로 검증하며,
이 테스트를 실제 로그인 또는 에뮬레이터 사용자 경로 검증으로 보고하지 않는다.
인증 우회 경로는 추가하지 않는다. 로그인 API 연결 후 일반 main 진입점에서
실서버 목록·검색·필터·서버 ID 반환을 에뮬레이터로 다시 검증해야 한다.
그 전에는 API 완료 여부를 확인 필요, completed:false로 유지한다.
현재 미커밋 변경을 검증한 HEAD SHA로 기존 커밋을 기재하지 않는다.

이번 연결 변경의 검증: 변경 Dart 파일 포맷과 범위 분석 통과, 종 데이터·서비스 UI·
일반 앱 연결·등록·로그인 회귀 테스트 61개 통과, 홈 첫 방문 및 연결 테스트 19개
통과(연결 테스트 2개 중복 포함). 공개 HTTPS 재조회도 HTTP 200 / success:true /
종 10개·고유 ID 10개였다. 전체 analyze는 결과 없이 지연되어 중단하고 변경 파일
5개 분석으로 확인했다. 일반 사용자 경로의 에뮬레이터 검증은 로그인 의존성으로
미완료이며 추가 APK는 빌드하지 않았다. PR #317의 실기기 검증과 구분한다.
