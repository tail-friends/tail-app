import SwiftUI

struct AccountManagementView: View {
    @Environment(\.dismiss) private var dismiss
    let onLogoutTap: () -> Void
    let onWithdrawalTap: () -> Void

    init(onLogoutTap: @escaping () -> Void = {}, onWithdrawalTap: @escaping () -> Void = {}) {
        self.onLogoutTap = onLogoutTap
        self.onWithdrawalTap = onWithdrawalTap
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF0 / 255)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    navigationHeader
                        .padding(.top, 4)
                        .padding(.bottom, 19)

                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("로그인 정보")
                                .font(.custom("Jua", size: 12, relativeTo: .caption))
                                .foregroundStyle(Palette.secondary)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("카카오")
                                    .font(.custom("Jua", size: 12, relativeTo: .body))
                                    .foregroundStyle(Palette.title)
                                    .accessibilityIdentifier("account.provider")
                                Text("연결됨 · 2025년 9월 6일 가입")
                                    .font(.custom("Jua", size: 9, relativeTo: .caption))
                                    .foregroundStyle(Palette.secondary)
                            }
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 63, alignment: .leading)
                            .background(.white.opacity(0.78))
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(.white.opacity(0.88), lineWidth: 1)
                                    .allowsHitTesting(false)
                            }
                        }

                        VStack(spacing: 0) {
                            actionRow("로그아웃", identifier: "account.logout", action: onLogoutTap)
                            Rectangle()
                                .fill(Palette.divider)
                                .frame(height: 1)
                                .padding(.leading, 16)
                                .accessibilityHidden(true)
                            actionRow("회원 탈퇴", isDestructive: true, identifier: "account.withdrawal", action: onWithdrawalTap)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .background {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(LinearGradient(
                                    colors: [.white.opacity(0.78), .white.opacity(0.40)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .strokeBorder(.white.opacity(0.86), lineWidth: 1)
                                .allowsHitTesting(false)
                        }
                    }

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: 342)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, 24)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text("계정 관리")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .foregroundStyle(Palette.title)
                .accessibilityIdentifier("account.title")

            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Palette.title)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("account.back")
                Spacer()
            }
        }
        .frame(height: 60)
    }

    private func actionRow(
        _ title: String,
        isDestructive: Bool = false,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(isDestructive ? Palette.destructive : Palette.title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 45)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private enum Palette {
        static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
        static let secondary = Color(red: 0.42, green: 0.40, blue: 0.37)
        static let divider = Color(red: 0xE6 / 255, green: 0xE1 / 255, blue: 0xD6 / 255)
        static let destructive = Color(red: 0.82, green: 0.27, blue: 0.25)
    }
}

#if DEBUG
struct AccountManagementPreviewHost: View {
    @State private var destination: Destination?
    @State private var showsLogoutPreviewNotice = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AccountManagementView(
                    onLogoutTap: showLogoutConfirmation,
                    onWithdrawalTap: showWithdrawal
                )
                .offset(x: destination == .withdrawal ? -geometry.size.width : 0)
                .allowsHitTesting(destination == nil)
                .accessibilityHidden(destination != nil)

                if destination == .logout {
                    LogoutConfirmationView(
                        onCancel: returnToAccountManagement,
                        onLogout: { showsLogoutPreviewNotice = true }
                    )
                    .transition(.opacity)
                } else if destination == .withdrawal {
                    AccountWithdrawalView(onBack: returnToAccountManagement)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .trailing)
                        ))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .alert("로그아웃 미리보기", isPresented: $showsLogoutPreviewNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("미리보기에서는 실제 로그아웃을 실행하지 않아요.")
        }
    }

    private func showLogoutConfirmation() {
        withAnimation(.easeInOut(duration: 0.2)) {
            destination = .logout
        }
    }

    private func showWithdrawal() {
        withAnimation(.easeInOut(duration: 0.3)) {
            destination = .withdrawal
        }
    }

    private func returnToAccountManagement() {
        let duration = destination == .withdrawal ? 0.3 : 0.2
        withAnimation(.easeInOut(duration: duration)) {
            destination = nil
        }
    }

    private enum Destination: Equatable {
        case logout
        case withdrawal
    }
}
#endif
