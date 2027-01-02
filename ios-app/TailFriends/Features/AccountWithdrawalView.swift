import SwiftUI

struct AccountWithdrawalView: View {
    @Environment(\.dismiss) private var dismiss
    let onBack: (() -> Void)?

    @State private var selectedReason: WithdrawalReason = .stoppedKeepingReptiles
    @State private var hasAcknowledgedGuidance = true
    @State private var isFinalConfirmationPresented = false
    @State private var isPreviewNoticePresented = false

    init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(
            title: "회원 탈퇴", idPrefix: "accountWithdrawal", titleIdentifier: "accountWithdrawal.navigationTitle",
            spacing: 22, onBack: { if let onBack { onBack() } else { dismiss() } }
        ) {
            EmptyView()
        } content: {
            introduction
            noticeCard
            Text("떠나는 이유를 알려주세요 (선택)")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .accessibilityIdentifier("accountWithdrawal.reason.title")
            reasonPicker
        } bottom: {
            bottomActions
        }
        .accessibilityHidden(isFinalConfirmationPresented)
        .overlay {
            if isFinalConfirmationPresented {
                WithdrawalFinalConfirmationView(
                    onCancel: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isFinalConfirmationPresented = false
                        }
                    },
                    onConfirmWithdrawal: {
                        isPreviewNoticePresented = true
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isFinalConfirmationPresented)
        .alert("미리보기", isPresented: $isPreviewNoticePresented) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("미리보기에서는 실제 회원 탈퇴를 실행하지 않아요.")
        }
    }

    private var introduction: some View {
        VStack(spacing: 12) {
            // 캐릭터 이미지가 들어갈 자리. Figma에서도 비어 있다.
            Color.clear
                .frame(width: 88, height: 88)
                .figmaGlass(in: Circle(), isElevated: true)
                .accessibilityElement()
                .accessibilityLabel("캐릭터")
                .accessibilityIdentifier("accountWithdrawal.character")

            VStack(spacing: 4) {
                Text("정말 떠나시나요?")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                    .accessibilityIdentifier("accountWithdrawal.title")
                Text("탈퇴 전에 아래 내용을 꼭 확인해 주세요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("accountWithdrawal.subtitle")
            }
        }
        .padding(.top, 12)
        .frame(maxWidth: .infinity)
    }

    private var noticeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            noticeRow("친구 7마리와 캐릭터가 모두 삭제돼요")
            noticeRow("기록 128개는 복구할 수 없어요")
            noticeRow("같은 계정으로 다시 가입해도 이전 기록은 없어요")
        }
        .padding(19)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityIdentifier("accountWithdrawal.noticeCard")
    }

    private func noticeRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(CreatureDetailStyle.secondary)
                .frame(width: 4, height: 4)
                .padding(.top, 8)
                .accessibilityHidden(true)

            Text(text)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 19)
        }
    }

    private var reasonPicker: some View {
        FigmaListCard(items: WithdrawalReason.allCases) { reason in
            Button { selectedReason = reason } label: {
                checkLabel(reason.title, isSelected: selectedReason == reason, spacing: 10)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(reason.title)
            .accessibilityValue(selectedReason == reason ? "선택됨" : "선택 안 됨")
            .accessibilityIdentifier("accountWithdrawal.reason.\(reason.id)")
        }
    }

    private func checkLabel(_ title: String, isSelected: Bool, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            Image(isSelected ? "character_generation_check_on" : "character_generation_check_off")
                .accessibilityHidden(true)
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
            Spacer(minLength: 0)
        }
    }

    private var bottomActions: some View {
        VStack(spacing: 16) {
            Button {
                hasAcknowledgedGuidance.toggle()
            } label: {
                checkLabel("안내 사항을 모두 확인했어요", isSelected: hasAcknowledgedGuidance, spacing: 8)
                    .contentShape(Rectangle().inset(by: -8))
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
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [CreatureDetailStyle.danger, Color(red: 168 / 255, green: 58 / 255, blue: 48 / 255)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color(red: 115 / 255, green: 64 / 255, blue: 51 / 255).opacity(0.22), radius: 10, y: 8)
                    }
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!hasAcknowledgedGuidance)
            .opacity(hasAcknowledgedGuidance ? 1 : 0.45)
            .accessibilityIdentifier("accountWithdrawal.submit")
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
