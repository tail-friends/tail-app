import SwiftUI

struct LogoutConfirmationView: View {
    let onCancel: () -> Void
    let onLogout: () -> Void

    var body: some View {
        FigmaConfirmationDialog(
            title: "로그아웃할까요?",
            message: "기록은 계정에 안전하게 보관돼요.",
            idPrefix: "logoutConfirmation",
            confirmTitle: "로그아웃",
            onCancel: onCancel,
            onConfirm: onLogout
        )
    }
}

#if DEBUG
struct LogoutConfirmationPreviewHost: View {
    @State private var isConfirmationPresented = true
    @State private var isPreviewNoticePresented = false

    var body: some View {
        ZStack {
            AccountManagementView(
                onLogoutTap: {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isConfirmationPresented = true
                    }
                }
            )
                .accessibilityHidden(isConfirmationPresented)

            if isConfirmationPresented {
                LogoutConfirmationView(
                    onCancel: { isConfirmationPresented = false },
                    onLogout: { isPreviewNoticePresented = true }
                )
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isConfirmationPresented)
        .alert("로그아웃 미리보기", isPresented: $isPreviewNoticePresented) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("미리보기에서는 실제 로그아웃을 실행하지 않아요.")
        }
    }
}
#endif
