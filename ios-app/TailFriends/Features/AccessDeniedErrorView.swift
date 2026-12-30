import SwiftUI

/// Figma E-1.
struct AccessDeniedErrorView: View {
    let onHome: () -> Void

    var body: some View {
        ServiceErrorView(
            icon: "service_error_lock",
            title: "접근 권한이 없어요",
            message: "이 화면을 볼 수 있는 권한이 없어요.\n계정을 확인한 뒤 다시 시도해 주세요.",
            actionTitle: "홈으로 가기",
            onAction: onHome
        )
    }
}
