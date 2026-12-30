import SwiftUI

/// Figma E-4.
struct SessionExpiredErrorView: View {
    let onLogin: () -> Void

    var body: some View {
        ServiceErrorView(
            icon: "service_error_clock",
            title: "로그인이 만료됐어요",
            message: "안전을 위해 로그인 시간이 끝났어요.\n다시 로그인해 주세요.",
            actionTitle: "다시 로그인",
            onAction: onLogin
        )
    }
}
