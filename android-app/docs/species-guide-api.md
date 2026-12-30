# 종별 사육 가이드 API 연결

작업 ID: API-SPECIES-GUIDE-GET-GUIDE / Figma 15 / Android / API.
기준 APP develop: `0b1a7a1c2754322f227c88fdf0ba5615b14747da`.
SERVER develop: `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`.
근거: SpeciesGuideController, SpeciesGuideResponse, GuideSection,
SpeciesGuideService, SecurityConfig. 런타임 배포 SHA는 미확인이다.

## 구현

기존 ApiClient를 재사용하며 공개 GET /api/v1/species/{speciesId}/guide를 호출한다.
선택적 section 쿼리는 HABIT/FEED/ENV/HEALTH만 전송한다. DTO는 speciesId/name/
sections(key,title,body,updatedAt)를 파싱하고 ID 불일치, 중복 섹션, 잘못된 날짜,
null data는 오류로 처리한다. updatedAt은 서버 LocalDate 원문이며 UTC 변환하지 않는다.

AppApiScope의 guideRepository를 앱에서 생성한 공개 Client로 제공한다.
기존 HusbandryGuideScreen에 service 생성자를 추가했다. 일반 앱의 공개 명명 경로
`/species-guide`에서 이용하며 기존 Figma Preview는 그대로 유지한다.
service 화면의 종 헤더를 누르면 기존 서버 종 선택 시트를 열고 실제 serverId로
조회한다. 직접 입력은 ID를 만들지 않고 가이드 미지원 안내만 표시한다.
선택 취소는 기존 가이드를 유지한다. loading/error/retry/empty/cancel 상태를 지원한다.

기존 카드·배경·폰트·간격을 재사용한다. Preview 관리자/수정일은 서비스에 표시하지
않고 서버의 실제 종 이름과 가장 최근 수정일을 표시한다. 본문은 받은 그대로다.
현재 개발 서버의 짧은 테스트성 문구를 임의의 사육 조언으로 보완하지 않는다.

## 실제 확인한 결과 (2026-12-09)

- 종 1 전체: HTTPS HTTP 200 / success:true / ID 1 / 4개 섹션.
- 종 1 section=FEED: HTTP 200 / FEED 1개.
- 종 2: HTTP 200 / ID 2 / sections:[] (정상 빈 상태).
- 실제 ApiClient + ApiSpeciesGuideRepository로도 동일 응답 파싱 성공.
- 공개 원문 Fixture: test/fixtures/species/guide-development-20261209.json.
  테스트용 캡처이며 런타임 fallback으로 사용하지 않는다.
- 관련 Widget/Repository/기존 Figma Preview/로그인/등록 회귀 테스트 35개 통과.
- 390×844 / 360×800 / 320×640 및 텍스트 1/1.5/2배 테스트 통과.
- 변경 범위 analyze, format 및 git diff --check 통과.

서버 없는 합성 Widget에서 공개 경로→종 선택→ID 1 조회→뒤로가기와 로그인 화면
유지를 확인했다. 이는 실제 서버+에뮬레이터 사용자 동선 검증을 대신하지 않는다.
현재 adb 연결 기기가 없고 자체 로그인도 미구현이다. 로그인 버튼을 통해 가이드로
우회시키지 않으며 홈/건강 경고의 예시 개체에 실제 species ID를 추측해 넣지 않는다.
기존 건강 경고 메뉴의 실개체 기반 연결은 해당 조회 API 구현 뒤 작업해야 한다.
일반 사용자 앱 동선의 실제 기기 검증 전 completed:false를 유지한다.

## 저장공간 및 분리

인증 보존 커밋 4개는 feat/android-auth-api-integration에만 존재하며 현재 브랜치
ancestry에는 없다. 가이드 작업은 최신 develop에서 시작했다. 새 패키지는 없다.
APK 빌드 0회, Hot Reload/Restart 0회. 기존 캐시를 사용했고 복사/clean/삭제는 없다.
build 11.317→11.320 GiB(+0.003), .dart_tool 0.466→0.466 GiB,
디스크 여유 131.026→131.011 GiB. 비정상적인 대량 증가는 관찰되지 않았다.

## PR 초안

제목: `🌐 Android 종별 사육 가이드 API와 기존 화면 연결`

API 작업 ID/Figma 번호는 이 문서 상단 값만 사용한다. 서버 검증과 Widget 검증,
실제 앱 동선/에뮬레이터 미검증을 구분하고 완료 여부는 확인 필요로 기록한다.
기존 UI 완료 이력과 진행률 JSON은 변경하지 않는다. 신규 작업 Commit/Push/PR은
별도 사용자 승인 전 진행하지 않는다.
