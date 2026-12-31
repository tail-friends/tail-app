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
        FigmaScreen(title: "계정 관리", idPrefix: "account", spacing: 20, onBack: { dismiss() }) {
            EmptyView()
        } content: {
            Text("로그인 정보")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .accessibilityAddTraits(.isHeader)

            providerCard

            FigmaListCard(items: actions) { item in
                Button(action: item.action) {
                    HStack(spacing: 10) {
                        Text(item.title)
                            .font(.custom("Jua", size: item.isDestructive ? 11 : 13, relativeTo: .body))
                            .tracking(item.isDestructive ? 0 : -0.1)
                            .foregroundStyle(item.isDestructive ? CreatureDetailStyle.clay : CreatureDetailStyle.ink)
                            .frame(minHeight: item.isDestructive ? 14 : 19)
                        Spacer(minLength: 0)
                        Image("my_profile_chevron")
                            .frame(width: 14, height: 14)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(item.id)
            }
        } bottom: {
            EmptyView()
        }
    }

    private var providerCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("카카오")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
                .accessibilityIdentifier("account.provider")
            Text("연결됨 · 2025년 9월 6일 가입")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private var actions: [AccountAction] {
        [
            AccountAction(id: "account.logout", title: "로그아웃", action: onLogoutTap),
            AccountAction(id: "account.withdrawal", title: "회원 탈퇴", isDestructive: true, action: onWithdrawalTap)
        ]
    }

    private struct AccountAction: Identifiable {
        /// 접근성 식별자로도 쓴다.
        let id: String
        let title: String
        var isDestructive = false
        let action: () -> Void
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
