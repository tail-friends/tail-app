import SwiftUI

struct AccountWithdrawalView: View {
    @Environment(\.dismiss) private var dismiss
    let onBack: (() -> Void)?

    @State private var selectedReason: WithdrawalReason = .stoppedKeepingReptiles
    @State private var hasAcknowledgedGuidance = true
    @State private var isFinalConfirmationPresented = false
    @State private var activeAlert: WithdrawalAlert?

    init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                navigationHeader

                characterPlaceholder
                    .padding(.top, 33)

                Text("정말 떠나시나요?")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(WithdrawalPalette.primary)
                    .accessibilityIdentifier("accountWithdrawal.title")
                    .padding(.top, 16)

                Text("탈퇴 전에 아래 내용을 꼭 확인해 주세요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(WithdrawalPalette.secondary)
                    .accessibilityIdentifier("accountWithdrawal.subtitle")
                    .padding(.top, 9)

                noticeCard
                    .padding(.top, 23)

                Text("떠나는 이유를 알려주세요 (선택)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(WithdrawalPalette.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("accountWithdrawal.reason.title")
                    .padding(.top, 25)
                    .padding(.bottom, 23)

                reasonPicker
                    .padding(.bottom, 18)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomActions
        }
        .background {
            LinearGradient(
                colors: [WithdrawalPalette.canvas, WithdrawalPalette.canvasHighlight, WithdrawalPalette.canvas],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .accessibilityHidden(isFinalConfirmationPresented)
        .overlay {
            if isFinalConfirmationPresented {
                WithdrawalFinalConfirmationView(
                    onCancel: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isFinalConfirmationPresented = false
                        }
                    },
                    onConfirmWithdrawal: showSafePreviewNotice
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isFinalConfirmationPresented)
        .alert(item: $activeAlert) { alert in
            switch alert {
            case .finalConfirmation:
                Alert(
                    title: Text("탈퇴할까요?"),
                    message: Text("모든 기록과 캐릭터가 즉시 삭제돼요."),
                    primaryButton: .cancel(Text("취소")),
                    secondaryButton: .destructive(Text("탈퇴"), action: showSafePreviewNotice)
                )
            case .safePreviewNotice:
                Alert(
                    title: Text("미리보기"),
                    message: Text("미리보기에서는 실제 회원 탈퇴를 실행하지 않아요."),
                    dismissButton: .default(Text("확인"))
                )
            }
        }

    }

    private var navigationHeader: some View {
        ZStack {
            Text("회원 탈퇴")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .foregroundStyle(WithdrawalPalette.primary)
                .accessibilityIdentifier("accountWithdrawal.navigationTitle")

            HStack {
                Button {
                    if let onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(WithdrawalPalette.primary)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("accountWithdrawal.back")

                Spacer()
            }
        }
        .frame(height: 48)
        .padding(.top, 7)
    }

    private var characterPlaceholder: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [.white, Color(red: 0.99, green: 0.98, blue: 0.96)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                Circle()
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .shadow(color: WithdrawalPalette.shadow, radius: 12, x: 0, y: 6)
            .frame(width: 88, height: 88)
            .accessibilityLabel("캐릭터")
            .accessibilityIdentifier("accountWithdrawal.character")
    }

    private var noticeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            noticeRow("친구 7마리와 캐릭터가 모두 삭제돼요")
            noticeRow("기록 128개는 복구할 수 없어요")
            noticeRow("같은 계정으로 다시 가입해도 이전 기록은 없어요")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 25)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.70), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.88), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityIdentifier("accountWithdrawal.noticeCard")
    }

    private func noticeRow(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            Circle()
                .fill(WithdrawalPalette.secondary)
                .frame(width: 4, height: 4)
                .accessibilityHidden(true)

            Text(text)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(WithdrawalPalette.primary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
    }

    private var reasonPicker: some View {
        VStack(spacing: 0) {
            ForEach(Array(WithdrawalReason.allCases.enumerated()), id: \.element.id) { index, reason in
                Button {
                    selectedReason = reason
                } label: {
                    HStack(spacing: 10) {
                        radioMark(isSelected: selectedReason == reason)

                        Text(reason.title)
                            .font(.custom("Jua", size: 11, relativeTo: .body))
                            .foregroundStyle(WithdrawalPalette.primary)

                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(reason.title)
                .accessibilityValue(selectedReason == reason ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("accountWithdrawal.reason.\(reason.id)")

                if index < WithdrawalReason.allCases.count - 1 {
                    Rectangle()
                        .fill(WithdrawalPalette.divider)
                        .frame(height: 1)
                        .padding(.leading, 28)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.88), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private func radioMark(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? WithdrawalPalette.forest : WithdrawalPalette.radioBorder, lineWidth: 1)
                .background(Circle().fill(isSelected ? WithdrawalPalette.forest : .clear))

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }

    private var bottomActions: some View {
        VStack(spacing: 12) {
            Button {
                hasAcknowledgedGuidance.toggle()
            } label: {
                HStack(spacing: 9) {
                    radioMark(isSelected: hasAcknowledgedGuidance)

                    Text("안내 사항을 모두 확인했어요")
                        .font(.custom("Jua", size: 11, relativeTo: .body))
                        .foregroundStyle(WithdrawalPalette.primary)

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("안내 사항을 모두 확인했어요")
            .accessibilityValue(hasAcknowledgedGuidance ? "선택됨" : "선택 안 됨")
            .accessibilityIdentifier("accountWithdrawal.acknowledgement")

            Button {
                withAnimation(.easeOut(duration: 0.2)) {
                    isFinalConfirmationPresented = true
                }
            } label: {
                Text("탈퇴하기")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(
                        LinearGradient(
                            colors: [WithdrawalPalette.destructiveHighlight, WithdrawalPalette.destructive],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Capsule()
                    )
                    .shadow(color: WithdrawalPalette.destructive.opacity(0.18), radius: 9, x: 0, y: 5)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!hasAcknowledgedGuidance)
            .opacity(hasAcknowledgedGuidance ? 1 : 0.45)
            .accessibilityIdentifier("accountWithdrawal.submit")
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .padding(.bottom, 2)
    }

    private func showSafePreviewNotice() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            activeAlert = .safePreviewNotice
        }
    }

}

private enum WithdrawalReason: String, CaseIterable, Identifiable {
    case stoppedKeepingReptiles
    case missingFeatures
    case usingAnotherApp
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stoppedKeepingReptiles: "더 이상 파충류를 키우지 않아요"
        case .missingFeatures: "기록 기능이 부족해요"
        case .usingAnotherApp: "다른 앱을 사용해요"
        case .other: "기타"
        }
    }
}

private enum WithdrawalAlert: String, Identifiable {
    case finalConfirmation
    case safePreviewNotice
    var id: String { rawValue }
}

private enum WithdrawalPalette {
    static let canvas = Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255)
    static let canvasHighlight = Color(red: 252 / 255, green: 250 / 255, blue: 246 / 255)
    static let primary = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let forest = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
    static let divider = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255).opacity(0.78)
    static let radioBorder = Color(red: 211 / 255, green: 207 / 255, blue: 195 / 255)
    static let destructive = Color(red: 185 / 255, green: 61 / 255, blue: 52 / 255)
    static let destructiveHighlight = Color(red: 194 / 255, green: 73 / 255, blue: 63 / 255)
    static let shadow = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255).opacity(0.08)
}

#if DEBUG
struct AccountWithdrawalPreviewHost: View {
    @State private var isWithdrawalVisible = true
    @State private var isAccountPreviewPresented = false

    var body: some View {
        Group {
            if isWithdrawalVisible {
                AccountWithdrawalView(onBack: { isWithdrawalVisible = false })
            } else {
                AccountManagementView(
                    onLogoutTap: { isAccountPreviewPresented = true },
                    onWithdrawalTap: { isWithdrawalVisible = true }
                )
                .alert("계정 관리 미리보기", isPresented: $isAccountPreviewPresented) {
                    Button("확인", role: .cancel) {}
                } message: {
                    Text("미리보기에서는 계정 작업을 실행하지 않아요.")
                }
            }
        }
    }
}
#endif
