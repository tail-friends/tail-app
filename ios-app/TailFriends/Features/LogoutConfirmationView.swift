import SwiftUI

struct LogoutConfirmationView: View {
    let onCancel: () -> Void
    let onLogout: () -> Void

    var body: some View {
        ZStack {
            CreatureDetailStyle.green.opacity(0.28)
                .accessibilityHidden(true)

            confirmationCard
                .frame(maxWidth: 310)
                .padding(.horizontal, 24)
        }
        // Figma처럼 안전 영역이 아니라 화면 전체의 가운데에 놓는다.
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var confirmationCard: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text("로그아웃할까요?")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                    .accessibilityIdentifier("logoutConfirmation.title")

                Text("기록은 계정에 안전하게 보관돼요.")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("logoutConfirmation.message")
            }

            HStack(spacing: 8) {
                Button(action: onCancel) {
                    label("취소")
                        .figmaGlass(in: Capsule(), from: 0.7, to: 0.35, isOnWhite: true)
                }
                .accessibilityIdentifier("logoutConfirmation.cancel")

                Button(action: onLogout) {
                    label("로그아웃")
                        .background {
                            Capsule()
                                .fill(CreatureDetailStyle.amber)
                                .overlay { Capsule().strokeBorder(CreatureDetailStyle.line, lineWidth: 1) }
                                .shadow(color: Color(red: 128 / 255, green: 77 / 255, blue: 64 / 255).opacity(0.1), radius: 4, y: 2)
                        }
                }
                .accessibilityIdentifier("logoutConfirmation.confirm")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 21)
        .padding(.top, 25)
        .padding(.bottom, 17)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.white)
                .shadow(color: Color(red: 31 / 255, green: 28 / 255, blue: 26 / 255).opacity(0.16), radius: 20, y: 20)
        }
    }

    private func label(_ title: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .tracking(-0.2)
            .foregroundStyle(CreatureDetailStyle.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Capsule())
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
