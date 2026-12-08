# 첫 번째 실제 API 구현 Issue 초안

제목: `🌐 Android 종 목록 API 연동 — Figma 03-4`

GitHub Issue는 생성하지 않았다. `FOUNDATION-NETWORK`와 계약 테스트 환경 준비 후 시작할 첫 Endpoint 작업으로 제안한다. OAuth 운영 키 없이도 검증할 수 있는 공개 GET이므로 실제 토큰/계정 변경보다 먼저 네트워크 경계를 확인할 수 있다.

- API 작업 ID: `API-SPECIES-GET-SPECIES-LIST`
- Endpoint: `GET /api/v1/species`
- 인증: public GET. 관리자 `/api/v1/admin/species`와 혼동하지 않는다.
- 플랫폼: Android / 작업 종류: API / Figma 번호: 03-4
- 서버 기준: `tail-server/develop` `bac1bbcb075d6b4a6ca7c3a611f1d3d579f4386a`
- 선행 작업: 공통 HTTP client·envelope/error·timeout/cancel·승인된 환경 URL·실제 계약 테스트 Fixture 준비.

## Request와 Response

현재 Controller에는 query/body 파라미터가 없다. 서버에 없는 검색·카테고리 query를 만들지 않는다. 성공 data는 `SpeciesListResponse.species`이며 항목은 `SpeciesResponse`다.

확인된 필드: id, name, shape, spiky, feedIntervalDays, shedIntervalDays, envRange, defaultHome, category, englishName, scientificName, aliases. envRange에는 hot/cool/humidity 범위가 있으며 일부 값은 null일 수 있다. JSON 실제 타입·nullability는 서버 테스트 응답과 다시 대조한다.

## 구현 범위

- 기존 종 선택 UI/Preview와 분리한 DTO → 앱 표시 모델 → Repository 경계를 구현한다. 기존 정적 예시 목록을 실제 마스터 목록으로 취급하지 않는다.
- 승인된 서버 환경에서 목록을 요청하고 로딩/빈 목록/네트워크 오류/재시도/취소 상태를 표시한다.
- 검색과 카테고리 전환은 반환된 값으로 로컬 필터링할 수 있지만 category 표시 이름/정렬 정책은 서버·디자인과 확인한다.
- 서버 ID가 있는 선택과 사용자 직접 입력을 구분한다. 추후 개체 등록의 speciesId/speciesName 연결은 별도 작업으로 분리한다.
- 숨긴 종을 앱에서 가짜로 복원하거나 누락 종의 서버 ID를 생성하지 않는다.
- feedIntervalDays는 서버 제공값을 파싱하되 기존 사용자 입력을 자동 덮어쓰는 정책은 별도 승인 전 구현하지 않는다.
- 실제 개체 생성, 사진 업로드, OAuth 성공 처리, DB 저장 및 iOS 코드는 범위에서 제외한다.

## 검증 및 완료 조건

- 승인된 서버 URL/환경을 확인하고 실제 응답 스키마와 null/숫자/배열 필드를 검증한다.
- DTO/Repository 테스트, 검색·카테고리·선택/취소·폼 보존 Widget 테스트, timeout·오류·빈 목록 테스트를 실행한다.
- 실제 서버 연동 검증이 없으면 mock 테스트 성공만으로 API 완료 처리하지 않는다.
- `flutter analyze`, 변경 파일 format, 관련 테스트를 실행한다. 네이티브 설정 변경이 없다면 전체 APK를 반복 빌드하지 않는다.
- 검증한 PR HEAD 전체 SHA, API 연동 완료 범위/근거를 본문에 명시한다. Android만 완료하며 iOS와 UI 완료 수는 변경하지 않는다.
- 서버 필드나 화면 정책이 다르면 구현으로 임의 해결하지 않고 Backend/Android 검토 항목으로 남긴다.
