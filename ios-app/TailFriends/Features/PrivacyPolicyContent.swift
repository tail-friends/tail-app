import Foundation

struct PrivacyPolicyArticle: Identifiable, Equatable {
    let number: Int
    let title: String
    let body: String

    var id: Int { number }
}

enum PrivacyPolicyContent {
    static let title = "개인정보 처리방침"
    static let effectiveDate = "시행일 2026년 11월 1일"
    static let previewNotice = "이 화면은 Figma 디자인 미리보기입니다. 시행일과 개인정보 수집·이용·사진 처리·파기 문구는 미확정 시안이며, 실제 개인정보 처리방침이나 구현된 서비스 동작이 아닙니다."

    // Verbatim Figma sample copy. These statements are unapproved design text.
    static let articles = [
        PrivacyPolicyArticle(
            number: 1,
            title: "1. 수집하는 정보",
            body: "소셜 로그인 식별자, 닉네임, 반려 파충류 정보(이름·종·성별·날짜), 사육 기록, 업로드한 사진."
        ),
        PrivacyPolicyArticle(
            number: 2,
            title: "2. 이용 목적",
            body: "사육 기록 저장, 돌봄 알림 발송, 사진 기반 캐릭터 생성 및 서비스 개선."
        ),
        PrivacyPolicyArticle(
            number: 3,
            title: "3. 사진 데이터 처리",
            body: "사진은 캐릭터 생성에만 사용되며 외부 AI 처리 시 식별 정보를 제거합니다. 원본 삭제를 요청할 수 있습니다."
        ),
        PrivacyPolicyArticle(
            number: 4,
            title: "4. 보관 및 파기",
            body: "탈퇴 즉시 모든 정보를 파기하며, 법령상 보관 의무가 있는 정보는 해당 기간 동안 분리 보관합니다."
        )
    ]
}
