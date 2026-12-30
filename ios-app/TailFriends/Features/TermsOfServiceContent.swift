import Foundation

struct TermsArticle: Identifiable, Equatable {
    let number: Int
    let title: String
    let body: String

    var id: Int { number }
}

enum TermsOfServiceContent {
    static let title = "서비스 이용약관"
    static let effectiveDate = "시행일 2026년 11월 1일"
    static let previewNotice = "이 화면은 Figma 디자인 미리보기입니다. 표시된 약관 문구와 시행일은 시안이며, 실제 서비스 이용약관이나 동의 절차가 아닙니다."

    // The wording is copied verbatim from Figma frame 21:1174.
    static let articles = [
        TermsArticle(
            number: 1,
            title: "제1조 목적",
            body: "이 약관은 꼬리친구(이하 \"서비스\")가 제공하는 파충류 사육 기록 및 캐릭터 서비스의 이용 조건과 절차, 회원과 서비스의 권리·의무를 정하는 것을 목적으로 합니다."
        ),
        TermsArticle(
            number: 2,
            title: "제2조 회원가입",
            body: "회원은 Apple, 카카오, Google 계정으로 가입할 수 있으며, 약관에 동의함으로써 이용계약이 성립됩니다."
        ),
        TermsArticle(
            number: 3,
            title: "제3조 사진 및 캐릭터",
            body: "회원이 업로드한 사진은 캐릭터 생성 목적으로만 사용되며, 생성 완료 후 원본은 회원의 요청에 따라 삭제할 수 있습니다."
        ),
        TermsArticle(
            number: 4,
            title: "제4조 회원 탈퇴",
            body: "회원은 마이 > 계정 관리에서 언제든지 탈퇴할 수 있으며, 탈퇴 시 기록과 캐릭터는 즉시 삭제됩니다."
        )
    ]
}
