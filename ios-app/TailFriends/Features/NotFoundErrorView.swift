import SwiftUI

/// Figma E-2.
struct NotFoundErrorView: View {
    let onHome: () -> Void

    var body: some View {
        ServiceErrorView(
            icon: "service_error_search",
            title: "화면을 찾을 수 없어요",
            message: "주소가 바뀌었거나 삭제된 화면이에요.\n홈에서 다시 찾아 주세요.",
            actionTitle: "홈으로 가기",
            onAction: onHome
        )
    }
}
