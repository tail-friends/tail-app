# Android UI 상호작용 점검 — Issue #298

작업 브랜치: `fix/#298-android-ui-interaction-audit`  
기준: `origin/develop`의 `1b82812a293c06f78a4c36e61f5c79a0ea826e10`  
범위: 기존 Android UI 89개 검수 및 Debug 화면 연결. iOS·Backend·인증·진행률 JSON은 변경하지 않는다.

## 실행 및 범위

```powershell
cd android-app
fvm flutter run --target lib/ui_preview.dart
```

프로젝트 지정 Flutter 3.41.7을 사용한다. 이번 환경에서는 같은 버전의 기존 SDK를 직접 실행하여 FVM의 중복 SDK 설치를 피했다.
89개 화면을 검색하고 예시 데이터 안내에 동의한 뒤 진입한다. 모든 화면에는 `UI PREVIEW` 표시가 있다.
일반 `main.dart` 시작점은 로그인 화면 그대로이며, 독립 진입점도 Profile/Release에서는 기존 앱을 실행한다.
모달·팝업 화면도 기존 Widget을 사용한다. 04-1/04-2는 기존 기록 추가 시트의 초기 탭만 지정한다.

## 수정 내용

- Debug 전용 공통 내비게이션 범위를 추가했다. 이 범위 밖의 기존 화면은 원래 동작과 미연결 안내를 유지한다.
- 하단 탭은 사육장(02), 기록 전체(08), 내 아이들 목록(06-0), 마이(09)로 이동한다.
- 홈의 급여·체중·탈피·최근 기록, 개체 목록/휠/상세/수정/관리, 케어 오늘/주간/캘린더/기록을 연결했다.
- 체중 추이·탈피 기록에서 해당 기록 추가 탭, 일괄 선택에서 확인·청소, 일정 추가, 건강 탭·진료 입력·사육 가이드를 연결했다.
- 공지 목록의 **상세 시안이 있는 첫 공지**만 기존 상세 화면으로 연결한다. 다른 제목에 동일한 상세 내용을 보여 주지 않는다.
- 캘린더 월 이동·날짜 선택, 테마·카테고리 선택은 통합 미리보기 안의 일시적 UI 상태만 변경한다.
- 다른 월에는 2026년 10월의 예시 기록·점 표시를 복사하지 않는다. 다른 아이템 카테고리에는 확인되지 않은 항목을 만들지 않는다.
- 같은 출발 화면의 빠른 반복 진입을 막되, 다음 화면 안에서 다른 화면으로 이동하는 중첩 내비게이션은 허용한다.
- 급여 폼의 최근 기록 삭제 버튼이 잘못된 ScaffoldMessenger를 참조하여 예외를 내던 문제를 수정했다. 실제 삭제는 실행하지 않는다.
- 체중 추이, 체중 다이얼, 사육장 꾸미기/구매 배경, 일괄 청소, 온습도, 쿨링 헤더, 케어 완료 요약의 좁은 화면 오버플로를 수정했다.

## 검증 방법

1. 수정 전 기존 전체 테스트 1,652개 통과를 기준으로 확인했다.
2. 등록된 Figma ID 89개와 Debug 카탈로그 ID가 정확히 일치하는지 검사한다.
3. 390×844, 360×800, 320×640 × 글자 1.0/1.5/2.0의 **801개 조건**에서 렌더링하고 세로 스크롤 끝까지 확인한다. 시스템 여백도 적용한다.
4. 각 화면의 처음 생성된 활성 버튼·스위치·체크박스를 새 상태에서 실제 탭한다. offscreen 컨트롤은 스크롤하여 노출한다.
5. 모달 뒤의 배경과 가려진 컨트롤은 탭 성공으로 세지 않는다. 중첩 InkWell/GestureDetector가 있어 **횟수는 고유한 버튼 수가 아니다**.
6. 새 화면 연결의 목적지, 안내 동의 전 진입 차단, 검색·복귀, 월 이동, 선택 초기화, 중복 진입을 별도로 검증한다.
7. 기존 전체 테스트를 마지막에 함께 실행한다. 기본 앱의 로그인, 개인정보 동의, 종 선택, 폼, 계정 화면 등의 기존 상호작용 검사를 유지한다.

```powershell
flutter analyze
flutter test test/features/ui_preview/ui_preview_test.dart
flutter test test/features/ui_preview/ui_interaction_sweep_test.dart
flutter test
git diff --check
```

Pixel 4 임시 에뮬레이터에서도 다음 경로의 실제 탭과 목적지 표시를 확인했다.

- 점검 목록 → 홈 → 내 아이들 → 개체 상세 → 펼친 급여 폼 → 뒤로가기
- 내 아이들 → 마이 → 건강 관리 → 진료 탭 → 진료 기록 입력

기존 APK와 Hot Restart를 재사용했으며 신규 APK 빌드, `flutter clean`, 새 worktree 생성은 하지 않았다.
89개를 모두 에뮬레이터에서 수동 시각 비교했다고 주장하지 않는다. 위 경로 외 화면의 전수 검사는 Widget 자동 검사다.

## API 전 완료 판단과 남은 범위

UI 퍼블리싱 89/89라는 공식 집계는 수정하지 않았다. 이번 검수 통과를 실제 서비스 기능 100% 완료나 새로운 디자인 승인으로 처리하지 않는다.

- 로그인·로그아웃·탈퇴·기록 저장/삭제·업로드·AI·알림·테마 적용·구매/포인트·내보내기는 실제 처리를 하지 않고 미연결 안내를 유지한다.
- 카메라/갤러리·기기 알림 권한·실제 CSV/PDF 파일 생성·공유는 API와 별개로 네이티브 기능 연결 범위와 정책 확정이 필요하다.
- 방해 금지 시간 편집, 다른 공지의 상세 본문, 다른 장식 카테고리의 항목은 현재 시안/범위가 없어 준비 중 안내다. 임의 디자인·본문·상품을 만들지 않았다.
- Debug 예시 입력값은 영구 저장되지 않는다. 다른 화면에도 같은 실제 개체 정보처럼 전파하거나 서버 성공 화면으로 바꾸지 않는다.
- 자동 탭 검사는 최초 생성 컨트롤의 런타임 검수다. 모든 입력 조합·권한 상태·실제 기기의 TalkBack 탐색·최신 Figma 픽셀 일치는 별도 검증 범위다.

## 화면별 자동 점검

아래 `가림/배경`은 모달 뒤의 배경·가림·재구성 등으로 실제 탭하지 않은 컨트롤이다. 탭 성공으로 세지 않았다.
정상 화면은 별도 카탈로그 항목과 기존 개별 테스트로 확인하지만, 이 숫자를 모든 상태/조합의 완전 검증으로 해석하면 안 된다.

| Figma | 화면 | 크기/배율 | 탭(회) | 가림/배경(회) |
|---|---|---|---:|---:|
| 01 | 로그인 | 9조건 통과 | 6 | 0 |
| 02 | 홈 | 9조건 통과 | 22 | 0 |
| 03 | 개체 등록 | 9조건 통과 | 14 | 0 |
| 04 | 기록 추가 | 9조건 통과 | 24 | 22 |
| 05 | 개체 상세 | 9조건 통과 | 48 | 0 |
| 06 | 개체 목록 · 휠 보기 | 9조건 통과 | 32 | 0 |
| 07 | 케어 다이얼 | 9조건 통과 | 18 | 0 |
| 06-0 | 개체 목록 | 9조건 통과 | 28 | 0 |
| 04-4 | 기록 추가 · 안 먹음 | 9조건 통과 | 12 | 22 |
| 01-1 | 개인정보 동의 | 9조건 통과 | 10 | 6 |
| 02-0 | 홈 · 첫 방문 | 9조건 통과 | 12 | 0 |
| 02-1 | 알림 | 9조건 통과 | 14 | 0 |
| 01-2 | 이용약관 | 9조건 통과 | 2 | 0 |
| 03-1 | 사진 추가 | 9조건 통과 | 8 | 14 |
| 03-2 | 캐릭터 생성 중 | 9조건 통과 | 4 | 0 |
| 03-3 | 캐릭터 만들기 · AI 결과 | 9조건 통과 | 30 | 0 |
| 03-4 | 종 선택 | 9조건 통과 | 14 | 26 |
| 03-5 | 날짜 선택 | 9조건 통과 | 6 | 14 |
| 03-6 | 등록 완료 | 9조건 통과 | 4 | 0 |
| 04-1 | 기록 추가 · 탈피 | 9조건 통과 | 26 | 22 |
| 04-2 | 기록 추가 · 체중 | 9조건 통과 | 36 | 22 |
| 04-3 | 저장 완료 | 9조건 통과 | 23 | 0 |
| 08 | 기록 전체 | 9조건 통과 | 26 | 0 |
| 08-1 | 기록 수정 | 9조건 통과 | 16 | 0 |
| 07-1 | 케어 · 주간 | 9조건 통과 | 16 | 0 |
| 07-2 | 캘린더 | 9조건 통과 | 77 | 0 |
| 08-3 | 친구 선택 | 9조건 통과 | 14 | 26 |
| 05-1 | 개체 수정 | 9조건 통과 | 18 | 0 |
| 05-2 | 개체 삭제 확인 | 9조건 통과 | 7 | 0 |
| 05-3 | 체중 추이 | 9조건 통과 | 11 | 0 |
| 05-4 | 탈피 기록 | 9조건 통과 | 3 | 0 |
| 05-5 | 급여 주기 설정 | 9조건 통과 | 6 | 22 |
| 09 | 마이 | 9조건 통과 | 32 | 0 |
| 09-1 | 알림 설정 | 9조건 통과 | 16 | 0 |
| 09-2 | 사육장 테마 | 9조건 통과 | 14 | 0 |
| 09-3 | 계정 관리 | 9조건 통과 | 6 | 0 |
| 09-4 | 로그아웃 확인 | 9조건 통과 | 5 | 6 |
| 09-5 | 회원 탈퇴 | 9조건 통과 | 12 | 0 |
| 09-6 | 탈퇴 최종 확인 | 9조건 통과 | 6 | 12 |
| 09-7 | 공지사항 | 9조건 통과 | 10 | 0 |
| 09-8 | 문의하기 | 9조건 통과 | 9 | 0 |
| 09-9 | 개인정보 처리방침 | 9조건 통과 | 2 | 0 |
| 09-10 | 프로필 편집 | 9조건 통과 | 5 | 0 |
| 09-12 | 알림 시간 | 9조건 통과 | 4 | 16 |
| 09-13 | 공지 상세 | 9조건 통과 | 2 | 0 |
| 05-a | 상세 · 급여 폼 펼침 | 9조건 통과 | 61 | 0 |
| 05-b | 상세 · 기록 삭제 | 9조건 통과 | 53 | 0 |
| 05-c | 상세 · 기록 없음 | 9조건 통과 | 24 | 0 |
| 05-d | 상세 · 건강 경고 | 9조건 통과 | 57 | 0 |
| 06-0a | 개체 목록 · 빈 상태 | 9조건 통과 | 16 | 0 |
| 06-0b | 개체 목록 · 로딩 | 9조건 통과 | 14 | 0 |
| 06-0c | 개체 목록 · 오류 | 9조건 통과 | 16 | 0 |
| 03-0 | 등록 · 입력 오류 | 9조건 통과 | 12 | 0 |
| 03-7 | 캐릭터 · 파충류 못 찾음 | 9조건 통과 | 6 | 0 |
| 05-a2 | 상세 · 급여 폼 · 안 먹음 | 9조건 통과 | 32 | 0 |
| 11 | 건강 관리 | 9조건 통과 | 9 | 0 |
| 07-3 | 급여 기록 · 다이얼 | 9조건 통과 | 9 | 0 |
| 07-4 | 체중 기록 · 다이얼 | 9조건 통과 | 7 | 0 |
| 07-5 | 케어 다이얼 · 급여 완료 | 9조건 통과 | 14 | 0 |
| 09-1a | 알림 설정 · 권한 꺼짐 | 9조건 통과 | 18 | 0 |
| 07-3a | 급여 기록 · 안 먹음 | 9조건 통과 | 9 | 0 |
| 10 | 오늘 할 일 | 9조건 통과 | 24 | 0 |
| 10-1 | 오늘 할 일 · 다 챙김 | 9조건 통과 | 18 | 0 |
| 10-2 | 일괄 기록 · 선택 | 9조건 통과 | 20 | 0 |
| 10-3 | 일괄 기록 · 확인 | 9조건 통과 | 10 | 0 |
| 05-e | 기록 · 청소·배변 | 9조건 통과 | 13 | 0 |
| 05-f | 기록 · 온습도 | 9조건 통과 | 3 | 0 |
| 11-1 | 사진 건강 체크 | 9조건 통과 | 4 | 0 |
| 12 | 사육장 꾸미기 | 9조건 통과 | 30 | 0 |
| 12-1 | 사진으로 테마 만들기 | 9조건 통과 | 5 | 0 |
| 12-2 | 펫과 놀기 | 9조건 통과 | 3 | 0 |
| 14 | 일정 · 재고 | 9조건 통과 | 6 | 0 |
| 09-14 | 경고 기준 · 단위 | 9조건 통과 | 18 | 0 |
| 09-15 | 데이터 · 사진 | 9조건 통과 | 14 | 0 |
| 10-4 | 일괄 기록 · 청소 | 9조건 통과 | 14 | 0 |
| 11-0 | 건강 관리 · 사진 체크 | 9조건 통과 | 10 | 0 |
| 11-4 | 건강 관리 · 온습도 | 9조건 통과 | 6 | 0 |
| 12-4 | 아이템 구매 | 9조건 통과 | 8 | 30 |
| 14-1 | 일정 추가 | 9조건 통과 | 33 | 0 |
| 05-g | 쿨링(휴면) 모드 | 9조건 통과 | 9 | 0 |
| 11-2 | 진료 기록 | 9조건 통과 | 4 | 0 |
| 13 | 성장 앨범 | 9조건 통과 | 9 | 0 |
| 15 | 사육 가이드 · 레오파드 게코 | 9조건 통과 | 1 | 0 |
| 16 | 번식 기록 | 9조건 통과 | 3 | 0 |
| 12-3 | 합사 보기 | 9조건 통과 | 9 | 0 |
| 17 | 위젯 · 잠금 화면 | 9조건 통과 | 2 | 0 |
| 11-3 | 건강 관리 · 진료 | 9조건 통과 | 9 | 0 |
| 09-16 | CSV 내보내기 | 9조건 통과 | 22 | 14 |
| 09-17 | 수의사용 PDF 리포트 | 9조건 통과 | 6 | 0 |

## 실제 결과

- 최종 전체 테스트: **2,575개 통과**. 그 뒤 접근성 레이블과 작은 화면의 점검 목록 테스트를 보완하고 관련 **865개 통과**를 확인했다.
- 89개 화면 × 9개 크기/배율 조건: **801개 통과**. 세로 스크롤 끝의 내용도 검사했다.
- 초기 생성 활성 컨트롤: **1,380회 실제 탭**, 가림/배경 등 **274회 미탭**. 고유 버튼 개수와 다르다.
- `flutter analyze`: 문제 없음. 전체 Dart format: 283개 파일, 변경 필요 없음. `git diff --check`: 통과.
- APK 빌드: **미실행**. 네이티브 설정 변경이 없어 기존 APK + Hot Restart로 실제 UI를 실행했다.
- 임시 에뮬레이터는 생성한 고유 경로를 사용하는 프로세스만 식별해 종료하고 그 임시 데이터만 제거했다. 사용자 AVD와 SDK/Pub/Gradle 캐시는 삭제하지 않았다.

검사 로그·화면 캡처는 Git에서 제외된 `maintenance-reports/ui-interaction-audit/`에 보존한다.
`all-tests-final.log`, `final-targeted-tests.log`, `analyze-final.log`, `format-final.log`, `button-sweep.json`, `native-result.json`을 확인할 수 있다.
공통 API 계약·진행률 JSON·GitHub Actions·iOS는 수정하지 않았다. 기존 사용자 변경 4개 영역(AGENTS, 분석 설정, 테스트 문서, 안전 정리 도구)은 이번 변경과 분리해 그대로 보존했다.

## 디스크

| 대상 | 전(GiB) | 후(GiB) | 변화(MiB) |
|---|---:|---:|---:|
| `.` | 12.122 | 12.140 | +18.5 |
| `android-app/build` | 10.459 | 10.462 | +2.3 |
| `android-app/.dart_tool` | 0.310 | 0.310 | +0.0 |

C 드라이브 여유: 142.975 → 142.876 GiB. 저장소 밖의 다른 프로세스 사용량까지 이번 코드 변화 때문이라고 단정하지 않는다.

## 변경 파일

- `android-app/lib/core/design_system/widgets/app_bottom_navigation.dart`
- `android-app/lib/features/breeding/presentation/breeding_record_screen.dart`
- `android-app/lib/features/habitat/presentation/habitat_decoration_screen.dart`
- `android-app/lib/features/health/presentation/health_alerts_screen.dart`
- `android-app/lib/features/health/presentation/health_environment_screen.dart`
- `android-app/lib/features/health/presentation/health_photo_check_result_screen.dart`
- `android-app/lib/features/health/presentation/health_photo_check_screen.dart`
- `android-app/lib/features/health/presentation/health_vet_visits_screen.dart`
- `android-app/lib/features/home/presentation/batch_cleaning_screen.dart`
- `android-app/lib/features/home/presentation/batch_record_selection_screen.dart`
- `android-app/lib/features/home/presentation/home_screen.dart`
- `android-app/lib/features/home/presentation/today_tasks_all_done_screen.dart`
- `android-app/lib/features/home/presentation/today_tasks_screen.dart`
- `android-app/lib/features/pets/presentation/cooling_mode_screen.dart`
- `android-app/lib/features/pets/presentation/pet_detail_empty_screen.dart`
- `android-app/lib/features/pets/presentation/pet_detail_feeding_refusal_screen.dart`
- `android-app/lib/features/pets/presentation/pet_detail_health_warning_screen.dart`
- `android-app/lib/features/pets/presentation/pet_detail_main_screen.dart`
- `android-app/lib/features/pets/presentation/pet_list_loading_screen.dart`
- `android-app/lib/features/pets/presentation/pet_list_overview_screen.dart`
- `android-app/lib/features/pets/presentation/pet_list_wheel_screen.dart`
- `android-app/lib/features/pets/presentation/shedding_history_screen.dart`
- `android-app/lib/features/pets/presentation/weight_trend_screen.dart`
- `android-app/lib/features/planning/presentation/schedule_inventory_screen.dart`
- `android-app/lib/features/profile/presentation/notices_screen.dart`
- `android-app/lib/features/profile/presentation/profile_screen.dart`
- `android-app/lib/features/records/presentation/care_calendar_screen.dart`
- `android-app/lib/features/records/presentation/care_dial_main_screen.dart`
- `android-app/lib/features/records/presentation/care_fed_screen.dart`
- `android-app/lib/features/records/presentation/care_weekly_screen.dart`
- `android-app/lib/features/records/presentation/feeding_record_preview_screen.dart`
- `android-app/lib/features/records/presentation/feeding_record_sheet.dart`
- `android-app/lib/features/records/presentation/weight_dial_screen.dart`
- `android-app/lib/core/debug_preview/ui_preview_navigation.dart`
- `android-app/lib/features/ui_preview/ui_preview_catalog.dart`
- `android-app/lib/features/ui_preview/ui_preview_overlay_host.dart`
- `android-app/lib/ui_preview.dart`
- `android-app/test/features/ui_preview/ui_interaction_sweep_test.dart`
- `android-app/test/features/ui_preview/ui_preview_test.dart`
- `docs/android-ui-interaction-audit.md`

## 커밋 및 PR 초안

사용자가 PR 제출을 승인했다. 구현·테스트·문서를 분리해 제출하며 Merge는 하지 않는다.

1. `✨ #298 전체 UI 점검 미리보기와 화면 연결 보강`
2. `✅ #298 전체 화면 상호작용 및 반응형 검사 추가`
3. `📝 #298 Android UI 점검 결과와 검증 범위 기록`

PR 제목: `🔧 #298 Android 전체 UI 상호작용 점검 및 미리보기 연결 보강`

PR 본문 초안:

> Issue #298. 기존 Figma 89개 화면을 한곳에서 점검할 수 있는 Debug 미리보기를 추가하고, 기존 화면 사이의 미연결 버튼을 연결했습니다.
> 실제 탭 검사로 확인한 안내 표시 오류와 3가지 화면 크기·3가지 텍스트 배율에서의 오버플로를 수정했습니다.
> 전체 2,575개 및 마지막 관련 865개 테스트 통과, analyze/format/diff 검사 통과, Pixel 4 주요 이동 확인.
> 정상 앱의 로그인 진입점은 유지하며 실제 인증·API·저장·삭제·업로드·알림·파일 생성은 실행하지 않습니다.
> 신규 Figma 화면 완료를 추가 집계하는 PR이 아닙니다. 네이티브 기능, 시안 미제공 메뉴, 전체 실기기 TalkBack/픽셀 비교는 미완료 범위로 남깁니다.
