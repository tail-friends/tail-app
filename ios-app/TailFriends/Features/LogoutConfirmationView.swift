import SwiftUI

struct LogoutConfirmationView: View {
    let onCancel: () -> Void
    let onLogout: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.24, green: 0.48, blue: 0.38)
                    .opacity(0.27)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                confirmationCard
                    .frame(width: min(310, geometry.size.width - 48), height: 148)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
    }

    private var confirmationCard: some View {
        VStack(spacing: 0) {
            Text("로그아웃할까요?")
                .font(.custom("Jua", size: 15, relativeTo: .headline))
                .foregroundStyle(Color(red: 0.16, green: 0.16, blue: 0.14))
                .accessibilityIdentifier("logoutConfirmation.title")
                .padding(.top, 25)

            Text("기록은 계정에 안전하게 보관돼요.")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(Color(red: 0.42, green: 0.40, blue: 0.37))
                .accessibilityIdentifier("logoutConfirmation.message")
                .padding(.top, 7)

            HStack(spacing: 10) {
                Button(action: onCancel) {
                    Text("취소")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(Color(red: 0.16, green: 0.16, blue: 0.14))
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("logoutConfirmation.cancel")

                Button(action: onLogout) {
                    Text("로그아웃")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(Color(red: 0.16, green: 0.16, blue: 0.14))
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            Color(red: 0.96, green: 0.89, blue: 0.76),
                            in: Capsule()
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("logoutConfirmation.confirm")
            }
            .padding(.horizontal, 20)
            .padding(.top, 11)
            .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.white, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
        .shadow(color: Color(red: 0.17, green: 0.30, blue: 0.23).opacity(0.20), radius: 18, x: 0, y: 10)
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
