import SwiftUI

/// Figma E-3.
struct NetworkErrorView: View {
    let onRetry: () -> Void

    var body: some View {
        ServiceErrorView(
            icon: "service_error_network",
            title: "인터넷에 연결할 수 없어요",
            message: "연결 상태를 확인한 뒤\n다시 시도해 주세요.",
            actionTitle: "다시 시도",
            onAction: onRetry
        )
    }
}
