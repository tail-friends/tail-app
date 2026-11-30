import SwiftUI

struct WithdrawalFinalConfirmationView: View {
    let onCancel: () -> Void
    let onConfirmWithdrawal: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.24, green: 0.48, blue: 0.38)
                    .opacity(0.27)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                confirmationCard
                    .frame(width: min(310, geometry.size.width - 48), height: 138)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
    }

    private var confirmationCard: some View {
        VStack(spacing: 0) {
            Text("탈퇴할까요?")
                .font(.custom("Jua", size: 15, relativeTo: .headline))
                .foregroundStyle(Color(red: 0.16, green: 0.16, blue: 0.14))
                .accessibilityIdentifier("withdrawalFinalConfirmation.title")
                .padding(.top, 25)

            Text("모든 기록과 캐릭터가 즉시 삭제돼요.")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(Color(red: 0.42, green: 0.40, blue: 0.37))
                .accessibilityIdentifier("withdrawalFinalConfirmation.message")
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
                .accessibilityIdentifier("withdrawalFinalConfirmation.cancel")

                Button(action: onConfirmWithdrawal) {
                    Text("탈퇴")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.76, green: 0.28, blue: 0.24), Color(red: 0.69, green: 0.20, blue: 0.17)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: Capsule()
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("withdrawalFinalConfirmation.confirm")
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
