# Android UI 전수 검수 기록 — 2026-12-07

대상: `origin/develop`의 `2c45b46455266cd82046c8987349543e479f2c0b` 이후
`fix/android-ui-visual-quality-audit`의 검수 수정. 사용자 승인 후 PR로 제출하며 Merge는 하지 않는다.

## 검수 범위와 판정 기준

- 카탈로그와 Figma 레지스트리의 화면·상태 89개를 대조했다.
- 현재 Figma 원본 89개를 확보하고 실제 Pixel 4 에뮬레이터의 각 화면 상단·스크롤 끝을 촬영했다.
- 수정 후 APK를 다시 설치하고 같은 89개를 재실행했다. 각 화면의 Flutter 오류 기록은 비어 있다.
- 기본 화면 구동·구조 비교: 89/89. 기본 화면 미검수: 0.
- 이번 범위에서 실행·에셋 오류가 재현되지 않은 화면: 89.
- 특정 화면에서 직접 확인한 문제: 8개 화면(01, 02, 05-b, 05-d, 07-3a, 08, 08-1, 11).
  해당 문제는 재검증했다. 공통 기록 행의 긴 텍스트 문제는 별도 공통 컴포넌트 사례다.
- 이는 89개 화면의 모든 가능한 입력·상태, 픽셀 단위 일치 또는 사용자 최종 디자인 승인을 뜻하지 않는다.
  아래 남은 검증을 출시 전 게이트로 유지한다. 개발 현황 JSON과 완료 승인은 변경하지 않았다.

## 발견한 원인과 수정

| 심각도 | 화면/범위 | 실제 원인 | 조치와 근거 |
| --- | --- | --- | --- |
| P1 | 05-b, 05-d, 08, 08-1 | 소스에는 있지만 기존 설치 APK/AssetManifest에 없는 에셋 12개. 오래된 APK 재사용 문제이며 pubspec 경로 오타가 아니었다. | 통합 Preview APK **1회** 재빌드·설치. 439개 에셋의 존재·내용 SHA-256 대조: 누락 0, 오래된 내용 0, 빈 파일 0. 실제 기기 manifest도 누락 0. |
| P1/P2 | 07-3a | `not_eaten_layer_3479.svg` 필터의 `inf/-inf`가 SVG 파싱을 실패시켰다. 유한 값만 고치면 원래 opacity=0인 레이어에 렌더러가 30픽셀을 그렸다. | Figma 388:3479의 빈 진행 레이어 의미를 유지해 필터 범위를 32×32로 정규화하고 visibility=hidden을 명시. 실제 native 래스터의 비투명 픽셀 0. 원본 도형·색상은 유지. |
| P2 | 01 | 브랜드 블록 뒤 간격 167로 버튼 시작이 Figma y=613보다 아래에 있었다. 시스템 하단 inset을 브랜드 위치에서도 중복 보정했다. | 간격 136, 상단 디자인 좌표에 상태바만 반영. y=613 회귀 assertion 및 실제 화면 확인. 작은 화면은 스크롤 유지. |
| P2 | 02 | 데이터가 있는 홈의 상단 padding=4, 아바타 36 및 카드 사이 간격이 최신 Figma와 달랐다. | Figma 15:410의 header y=67, hero y=135, CTA y=373, 아바타 40×40에 맞춤. 저장 완료 변형·첫 방문의 독립 간격은 유지. |
| P2 | 공통 AppRecordRow | 제목과 설명의 maxLines=1/ellipsis가 긴 문구 및 큰 글씨를 숨겼다. 긴 시간 문구도 본문 너비를 소모했다. | 자연 줄바꿈, 시간 최대 너비 30%로 제한. 320px 및 1/1.5/2배에서 실제 RenderParagraph 잘림 검사. 홈·상세·캘린더·목록의 공통 원인 수정. |
| P2 | 11 | Wrap 안의 보조 버튼 Center가 한 행 전체 너비를 사용해 버튼 두 개가 수직으로 쌓였다. 사육 가이드는 기존 화면이 있는데도 미연결 안내만 했다. 접근성 트리에서는 버튼·탭의 제목이 두 번 반복됐다. | Center.widthFactor=1로 한 줄 복원, 44px 터치 높이 유지. 통합 Debug 범위에서 기존 15 미리보기 연결. 버튼·탭 자식 텍스트의 중복 semantics만 제외하고 탭 동작과 부모 레이블 유지. 일반 앱에서는 기존 미연결 안내 유지. |

기존 APK에 빠져 있던 파일:

```text
assets/icons/pet_detail_health_warning_feed.svg
assets/icons/pet_detail_health_warning_photo.svg
assets/icons/pet_detail_record_delete_feed.svg
assets/icons/pet_detail_record_delete_photo.svg
assets/icons/records_list_chevron_down.svg
assets/icons/records_list_shed.svg
assets/icons/record_edit_plus.svg
assets/icons/record_edit_unchecked.svg
assets/images/pet_detail_health_warning_background.png
assets/images/pet_detail_record_delete_background.png
assets/images/records_list_background.png
assets/images/record_edit_background.png
```

에셋 이름을 바꾸거나 에러 위젯을 숨기는 방식으로 처리하지 않았다.
APK가 오래된 상태에서도 DevFS 동기화/Hot Restart 이후 일시적으로 그림이 보일 수 있다.
따라서 Hot Restart 성공만으로 설치 APK의 에셋이 최신이라고 판단하지 않는다.

## 실행한 검증

기존 Flutter/FVM 고정 버전 3.41.7 SDK를 사용했다. FVM 재설치나 패키지 추가는 하지 않았다.

| 검사 | 실제 결과 |
| --- | --- |
| 수정 Dart 파일 format | 통과 |
| flutter analyze | 최종 No issues found |
| flutter test 전체 회귀 1회 | 2,583개 통과 |
| 마지막 건강 관리 수정 이후 해당 화면 + 통합 Preview 재검사 | 851개 통과(전체 회귀와 중복 포함, 합산하지 않음) |
| 마지막 접근성 레이블 수정 이후 해당 화면 재검사 | 14개 통과, 레이블 단일 낭독 데이터 assertion 포함 |
| 89 화면 × 3 해상도 × 3 글자 배율 | 801개 렌더링 테스트 포함. 390×844/360×800/320×640, 1/1.5/2배, 스크롤 끝 포함 |
| 처음 생성된 조작 가능 컨트롤 점검 | 1,654개 후보 중 실제 탭 1,380회, 오류 없음. 모달 뒤 배경 등 hit-test 불가 274개는 성공으로 세지 않음 |
| SVG 및 이미지 번들 테스트 | 439개 등록·바이트 확인, SVG 379개 실제 파싱, 래스터 이미지 실제 디코딩, 숨김 레이어 픽셀 검사 통과 |
| APK 에셋 검사 도구 단위 테스트 | 누락/오래됨/빈 파일 거부 및 정상 중첩 경로 허용 2개 통과 |
| flutter build apk --debug --target lib/ui_preview.dart | 1회 성공 |
| 새 APK 내용 대조 | 439개 일치, 누락/오래됨/빈 파일 0 |
| Pixel 4 실제 native 재검수 | 89개 상단·끝 촬영, Flutter 오류 0, hidden progress의 잉크 0 |
| 추가 native 실제 조작 | 14개 체크포인트: 건강 관리→사육 가이드→Android 뒤로가기, 급여 필터 후 체중 행 제거, 실제 소프트 키보드 표시·29자 입력·키보드 닫은 뒤 입력 유지, 360×800/1.5배 및 320×640/2배에서 01/02/08/11 스크롤 확인 |
| git diff --check | 통과 |

테스트에서 탭 이벤트가 예외 없이 실행됐다는 사실을 API 성공이나 모든 동작의 의미 검증으로 확대하지 않는다.
날짜·성별·필터·모달 취소·저장 안내·개별 내비게이션의 상태 assertion은 기존 화면별 테스트를 함께 실행했다.

## 스크린샷 및 증거

로컬 증거는 저장소의 무시된 `maintenance-reports/visual-quality/`에 있다.
에뮬레이터의 원본 PNG, 에셋 배치·텍스트·에러 JSON, Figma 원본 PNG를 보존했다.
`inspection`은 수정 전 일부 상태(이미 유한 필터 수정은 적용)를, `final`은 최종 수정을 담는다.
초기 드라이버 오류가 섞인 `before`, 에뮬레이터가 종료된 `baseline`은 앱 결함의 증거로 사용하지 않는다.

| 내용 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 로그인 위치 | [01 이전](assets/ui-quality-audit/inspection-01-top.png) | [01 최종](assets/ui-quality-audit/final-01-top.png) |
| 홈 헤더·간격 | [02 이전](assets/ui-quality-audit/inspection-02-top.png) | [02 최종](assets/ui-quality-audit/final-02-top.png) |
| 건강 경고 보조 버튼 | [11 이전](assets/ui-quality-audit/inspection-11-top.png) | [11 최종](assets/ui-quality-audit/final-11-top.png) |
| 기록 전체 | 기존 APK archive의 누락 목록으로 확인. 유효한 빨간 X 이전 캡처는 확보하지 못함 | [08 최종](assets/ui-quality-audit/final-08-top.png) |
| 전체 대조 이미지 | [이전 대조](assets/ui-quality-audit/panels-inspection-01.jpg) | [최종 대조](assets/ui-quality-audit/panels-final-01.jpg) |

이 문서의 `assets/ui-quality-audit/panels-final-01.jpg`부터 `panels-final-09.jpg`까지 Figma/Android 대조를 PR에 포함했다.
추가 조작의 [실제 키보드](assets/ui-quality-audit/interaction-registration-keyboard.png),
[급여 필터 결과](assets/ui-quality-audit/interaction-records-feed-filter.png),
[320px/2배 기록 화면](assets/ui-quality-audit/interaction-320x640-2.0-08.png)도 보존했다.
추가 접근성 레이블 수정과 검수 드라이버 변경은 Hot Restart로 확인했으며 APK를 반복 빌드하지 않았다.
검수용 APK는 배포 승인본이 아니며, 향후 배포 때는 최종 소스로 빌드해야 한다.
긴 Figma 프레임은 첫 가시 영역과 스크롤 끝을 별도로 검토한다.
아래 인벤토리 링크는 Figma 원본과 PR에 포함된 비교 이미지로 연결된다. 고해상도 native 상단/하단 원본은 위 로컬 증거 경로에 보존했다.

## Figma와 차이가 남는 범위 / 미검증

- 실제 Android 상태바·하단 제스처 영역을 사용한다. Figma의 가짜 9:41 상태바를 그리지 않는다.
- 긴 Figma 프레임과 844px 실제 가시 영역은 다르다. 하단 고정 탭 및 버튼은 SafeArea와 스크롤을 유지한다.
- 개인정보 동의·회원 탈퇴의 최초 미선택 상태, 일반 등록 폼의 빈 값은 안전 조건이다.
  Figma의 예시 선택값을 실제 동의·계정 정보로 자동 적용하지 않았다.
- 빈 character/lizard 및 사진 플레이스홀더는 원본 디자인에 있는 상태다. 임의 이미지를 넣지 않았다.
- 44px 접근성 터치 영역 및 확대 글씨 때문에 일부 카드 높이·줄바꿈이 Figma 정적 프레임과 달라질 수 있다.
- P3 디자인 확인 항목: Figma의 45% 보조 버튼·옅은 예시 문구 가독성. 원본을 임의로 진하게 바꾸지 않았다.
  모든 텍스트의 명암비 정량 측정 및 사용자 최종 시각 승인은 미완료다.
- 실제 TalkBack 음성 순서, 실제 Android 기기/제조사별 화면, 가로 모드, 모든 필드의 모든 키보드/장문 조합은 미검수다.
  Widget semantics 검사와 전체 9조합 렌더링 검사를 실제 TalkBack 검증으로 표시하지 않는다.
- 서버 연결·계정 변경·저장·삭제·사진 업로드·AI·알림 예약·CSV/PDF 생성은 이번 검수에서 구현하거나 실행하지 않았다.
  이 미연결 사실이 UI 퍼블리싱 완료 자체를 막는다고 보지는 않는다.

기본 89개 화면의 구동·에셋·주요 구조 검수는 마쳤다. 그러나 **서비스 출시 가능한 전체 품질을 최종 승인한 상태는 아니다**.
위 접근성 실기 검증 및 사용자 최종 Figma 확인을 마친 뒤 UI 완료를 확정한다.

## 재발 방지 및 용량

캐시 APK를 설치하기 전 다음 읽기 전용 검사를 실행한다.

```powershell
python -B android-app/tool/check_apk_assets.py
```

실패하면 필요한 Preview APK를 한 번 빌드한 후 다시 검사한다. 검사 도구는 빌드·삭제를 자동 실행하지 않는다.
평소 UI 조정은 Hot Reload/Widget 테스트로 확인하되, 에셋 변경 후 배포할 APK 자체의 최신 여부는 별도로 검사한다.

- 저장소: 12.142 → 13.021 GiB(전체 native 재촬영 중 측정).
- android-app/build: 10.462 → 11.220 GiB. .dart_tool: 0.310 → 0.357 GiB.
- C 여유: 140.226 → 135.636 GiB. 차이에는 저장소 밖 임시 에뮬레이터 데이터와 실행 환경도 포함된다.
- 단일 작업 폴더, 전체 APK 1회, clean 0회, worktree 신규 생성 0개.
- 기존 `build/photo-add/isolated-userdata.img.qcow2` 약 8GiB와 과거 worktree는 이번 작업 산출물이 아니다.
  사용자 승인 없이 삭제하지 않았다. build 상위 clean을 실행하면 안 된다.
- 검수용 AVD는 전역 AVD를 변경하지 않는 별도 TEMP 경로를 사용했다.
  처음 SwiftShader 모드의 QEMU Windows 접근 위반(0xc0000005)은 host GPU 모드로 바꾼 뒤 89개 재검수가 완료됐다.
  이를 앱 크래시로 집계하지 않았다. 추가 조작 재시도에서 디버거 Hot Restart 지연도 발생했으며 앱 오류로 단정하지 않는다.

## 변경 파일과 기존 작업 보존

수정:

- assets/images/not_eaten_layer_3479.svg
- lib/core/design_system/widgets/app_record_row.dart
- lib/features/auth/presentation/login_screen.dart
- lib/features/home/presentation/home_screen.dart
- lib/features/health/presentation/health_alerts_screen.dart
- test/widget_test.dart
- test/features/home/presentation/home_screen_test.dart
- test/features/health/presentation/health_alerts_screen_test.dart
- test/features/ui_preview/ui_preview_test.dart

추가:

- test/core/design_system/asset_bundle_test.dart
- test/core/design_system/app_record_row_accessibility_test.dart
- test/support/native_visual_audit_app.dart — Debug 전용 실제 위젯 검수 드라이버, 일반 실행점 변경 없음
- tool/check_apk_assets.py
- tool/test_check_apk_assets.py
- docs/ui-quality-audit.md(이 문서)

기존 사용자 변경 AGENTS.md, analysis_options.yaml, 루트 docs/testing.md,
tool/assert_safe_clean.ps1 및 기존 미추적 캐시는 그대로 두었다. iOS/Backend/shared/Actions/진행률 JSON 변경 없음.

커밋 구성:

- `🐛 Android SVG 및 캐시 APK 에셋 검증 보강`
- `💄 로그인·홈·건강 관리 Figma 배치와 기록 가독성 수정`
- `✅ Android 전체 UI 검수 및 회귀 테스트 보강`

PR 초안 제목: `🐛 Android 전체 UI 에셋 오류·디자인 배치 및 접근성 보강`

PR 초안 본문: 89개 Preview를 Figma와 비교하고 오래된 APK의 에셋 누락,
잘못된 SVG 수치, 홈/로그인 배치, 건강 경고 버튼 배치 및 긴 기록 잘림을 수정.
전체 회귀 2,583개와 후속 검사 851개 통과, APK 1회 빌드 및 439개 에셋 내용 검사,
89개 native 재실행 완료. 위 미검증 접근성·최종 시각 승인 항목을 명시하며 completed를 임의 승인하지 않음.

## 화면별 인벤토리

아래 정상 판정은 기본 화면 실행·에셋 로드·관찰된 구조에 한정한다.
개별 상태의 무한 조합 검수나 사용자 승인으로 해석하지 않는다.

<!-- AUDIT_MATRIX -->

| Figma | 화면·원본 링크 | Native/오류 | 크기·배율 테스트 | 비교 결과·특기사항 | 캡처 |
| --- | --- | --- | --- | --- | --- |
| 01 | [로그인](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=15-320) | 구동/0 | 9조합 통과 | P2 로그인 위치 보정 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 02 | [홈](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=15-410) | 구동/0 | 9조합 통과 | P2 홈 배치·아바타 보정 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 03 | [개체 등록](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=31-2984) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 04 | [기록 추가](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=17-305) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 05 | [개체 상세](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=32-2898) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 06 | [개체 목록 · 휠 보기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=18-495) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 07 | [케어 다이얼](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=18-819) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 06-0 | [개체 목록](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-3415) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 04-4 | [기록 추가 · 안 먹음](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=226-3112) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 01-1 | [개인정보 동의](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-4032) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 02-0 | [홈 · 첫 방문](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=21-970) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 02-1 | [알림](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=21-1093) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 01-2 | [이용약관](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=21-1174) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-1 | [사진 추가](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=22-1026) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-2 | [캐릭터 생성 중](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=22-1123) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-3 | [캐릭터 만들기 · AI 결과](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-4099) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-4 | [종 선택](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=22-1326) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-5 | [날짜 선택](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=22-1428) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 03-6 | [등록 완료](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=22-1547) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-02.jpg) |
| 04-1 | [기록 추가 · 탈피](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=24-1288) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 04-2 | [기록 추가 · 체중](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=24-1564) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 04-3 | [저장 완료](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=24-1844) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 08 | [기록 전체](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=24-2023) | 구동/0 | 9조합 통과 | P1 설치 APK 배경·아이콘 누락 해소 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-01.jpg) |
| 08-1 | [기록 수정](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-4293) | 구동/0 | 9조합 통과 | P1 설치 APK 배경·아이콘 누락 해소 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 07-1 | [케어 · 주간](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=25-1934) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 07-2 | [캘린더](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=25-2140) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 08-3 | [친구 선택](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=29-2515) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 05-1 | [개체 수정](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=31-3164) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 05-2 | [개체 삭제 확인](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=31-3308) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 05-3 | [체중 추이](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=27-2143) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-03.jpg) |
| 05-4 | [탈피 기록](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=27-2216) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 05-5 | [급여 주기 설정](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=27-2301) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09 | [마이](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2215) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-1 | [알림 설정](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2336) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-2 | [사육장 테마](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2405) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-3 | [계정 관리](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2504) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-4 | [로그아웃 확인](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2546) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-5 | [회원 탈퇴](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2583) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-6 | [탈퇴 최종 확인](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2696) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-7 | [공지사항](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2762) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-04.jpg) |
| 09-8 | [문의하기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2811) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 09-9 | [개인정보 처리방침](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=28-2861) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 09-10 | [프로필 편집](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=29-3135) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 09-12 | [알림 시간](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=29-3318) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 09-13 | [공지 상세](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=29-3446) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 05-a | [상세 · 급여 폼 펼침](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=32-3180) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 05-b | [상세 · 기록 삭제](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=32-3500) | 구동/0 | 9조합 통과 | P1 설치 APK 에셋 누락 해소 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 05-c | [상세 · 기록 없음](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=32-3781) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 05-d | [상세 · 건강 경고](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=32-3924) | 구동/0 | 9조합 통과 | P1 설치 APK 에셋 누락 해소 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 06-0a | [개체 목록 · 빈 상태](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-3741) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-05.jpg) |
| 06-0b | [개체 목록 · 로딩](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-3843) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 06-0c | [개체 목록 · 오류](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-3922) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 03-0 | [등록 · 입력 오류](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=31-3074) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 03-7 | [캐릭터 · 파충류 못 찾음](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=33-4212) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 05-a2 | [상세 · 급여 폼 · 안 먹음](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=236-2787) | 구동/0 | 9조합 통과 | 공통 수정 영향 재검수 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 11 | [건강 관리](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-5921) | 구동/0 | 9조합 통과 | P2 버튼 배치·Debug 이동 보정 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 07-3 | [급여 기록 · 다이얼](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6008) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 07-4 | [체중 기록 · 다이얼](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6103) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 07-5 | [케어 다이얼 · 급여 완료](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6214) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 09-1a | [알림 설정 · 권한 꺼짐](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6757) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-06.jpg) |
| 07-3a | [급여 기록 · 안 먹음](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=236-2999) | 구동/0 | 9조합 통과 | P1/P2 SVG 파싱·숨김 보정 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 10 | [오늘 할 일](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-3760) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 10-1 | [오늘 할 일 · 다 챙김](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-4154) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 10-2 | [일괄 기록 · 선택](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-4615) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 10-3 | [일괄 기록 · 확인](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-4766) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 05-e | [기록 · 청소·배변](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-4980) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 05-f | [기록 · 온습도](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-5263) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 11-1 | [사진 건강 체크](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-6128) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 12 | [사육장 꾸미기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5382) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 12-1 | [사진으로 테마 만들기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5517) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-07.jpg) |
| 12-2 | [펫과 놀기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5574) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 14 | [일정 · 재고](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5914) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 09-14 | [경고 기준 · 단위](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-6071) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 09-15 | [데이터 · 사진](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-6139) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 10-4 | [일괄 기록 · 청소](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6498) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 11-0 | [건강 관리 · 사진 체크](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6708) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 11-4 | [건강 관리 · 온습도](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6285) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 12-4 | [아이템 구매](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6360) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 14-1 | [일정 추가](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6529) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 05-g | [쿨링(휴면) 모드](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-5592) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-08.jpg) |
| 11-2 | [진료 기록](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=34-6240) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 13 | [성장 앨범](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5667) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 15 | [사육 가이드 · 레오파드 게코](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-5985) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 16 | [번식 기록](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-6197) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 12-3 | [합사 보기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-6249) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 17 | [위젯 · 잠금 화면](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=35-6428) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 11-3 | [건강 관리 · 진료](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=85-6774) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 09-16 | [CSV 내보내기](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6603) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
| 09-17 | [수의사용 PDF 리포트](https://www.figma.com/design/FpS23pMGjJtXRj0AYVMSDK/?node-id=88-6708) | 구동/0 | 9조합 통과 | 관찰한 기본 구조에서 추가 결함 미발견 | [Figma/Android 비교](assets/ui-quality-audit/panels-final-09.jpg) |
