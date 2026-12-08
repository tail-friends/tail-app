# 실제 공개 종 목록 응답

`development-species-20261208.json`은 2026-12-08 사용자가 승인한 개발 서버의
`GET https://tail-api.https.gsmsv.site/api/v1/species`에서 HTTP 200으로 수신한
공개 마스터 데이터다. 토큰·개인정보·사용자 개체 데이터는 포함하지 않는다.
실시간 데이터가 아닌 회귀 테스트용 스냅샷이며 앱 런타임 대체 목록으로 사용하지 않는다.

검증 결과: success:true, error:null, 종 10개, 고유 서버 ID 1~10.
도마뱀 5개(gecko/lizard), 뱀 4개, 거북 1개다.
nullable scientificName/shedIntervalDays 및 null/소수점 envRange를 기존 DTO로 파싱했다.
Controller/DTO 출처는 tail-server develop의 SpeciesController/SpeciesResponse다.
서버 배포 런타임 SHA는 확인되지 않았으며 저장소 SHA와 동일하다고 단정하지 않는다.
Swagger/OpenAPI 문서 확인은 이번 검증 근거에 포함하지 않는다.
