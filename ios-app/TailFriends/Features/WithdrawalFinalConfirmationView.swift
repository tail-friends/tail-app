import SwiftUI

struct WithdrawalFinalConfirmationView: View {
    let onCancel: () -> Void
    let onConfirmWithdrawal: () -> Void

    var body: some View {
        FigmaConfirmationDialog(
            title: "탈퇴할까요?",
            message: "모든 기록과 캐릭터가 즉시 삭제돼요.",
            idPrefix: "withdrawalFinalConfirmation",
            confirmTitle: "탈퇴",
            isDestructive: true,
            onCancel: onCancel,
            onConfirm: onConfirmWithdrawal
        )
    }
}

#if DEBUG
struct WithdrawalFinalConfirmationPreviewHost: View {
    @State private var isConfirmationPresented = true
    @State private var isPreviewNoticePresented = false

    var body: some View {
        ZStack {
            AccountWithdrawalView(onBack: {})
                .accessibilityHidden(isConfirmationPresented)

            if isConfirmationPresented {
                WithdrawalFinalConfirmationView(
                    onCancel: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isConfirmationPresented = false
                        }
                    },
                    onConfirmWithdrawal: { isPreviewNoticePresented = true }
                )
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isConfirmationPresented)
        .alert("미리보기", isPresented: $isPreviewNoticePresented) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("미리보기에서는 실제 회원 탈퇴를 실행하지 않아요.")
        }
    }
}
#endif
