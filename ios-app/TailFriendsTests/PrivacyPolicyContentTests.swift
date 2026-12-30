import XCTest
@testable import TailFriends

final class PrivacyPolicyContentTests: XCTestCase {
    func testFigmaPolicyPreviewHasEffectiveDateAndFourOrderedArticles() {
        XCTAssertEqual(PrivacyPolicyContent.title, "개인정보 처리방침")
        XCTAssertEqual(PrivacyPolicyContent.effectiveDate, "시행일 2026년 11월 1일")
        XCTAssertEqual(PrivacyPolicyContent.articles.map(\.number), [1, 2, 3, 4])
        XCTAssertEqual(
            PrivacyPolicyContent.articles.map(\.title),
            ["1. 수집하는 정보", "2. 이용 목적", "3. 사진 데이터 처리", "4. 보관 및 파기"]
        )
    }

    func testPreviewNoticeStatesThatPolicyCopyIsUnapprovedDesignText() {
        XCTAssertTrue(PrivacyPolicyContent.previewNotice.contains("미확정 시안"))
        XCTAssertTrue(PrivacyPolicyContent.previewNotice.contains("실제 개인정보 처리방침"))
        XCTAssertEqual(PrivacyPolicyContent.articles.count, 4)
    }

    func testArticleBodiesMatchFigmaSampleCopy() {
        XCTAssertEqual(PrivacyPolicyContent.articles.map(\.body), [
            "소셜 로그인 식별자, 닉네임, 반려 파충류 정보(이름·종·성별·날짜), 사육 기록, 업로드한 사진.",
            "사육 기록 저장, 돌봄 알림 발송, 사진 기반 캐릭터 생성 및 서비스 개선.",
            "사진은 캐릭터 생성에만 사용되며 외부 AI 처리 시 식별 정보를 제거합니다. 원본 삭제를 요청할 수 있습니다.",
            "탈퇴 즉시 모든 정보를 파기하며, 법령상 보관 의무가 있는 정보는 해당 기간 동안 분리 보관합니다."
        ])
    }
}
