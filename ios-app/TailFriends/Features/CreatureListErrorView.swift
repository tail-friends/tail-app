import SwiftUI

struct CreatureListErrorView: View {
    @State private var isRegistrationPresented = false
    @State private var selectedViewMode: CreatureListViewMode = .list

    /// The retry flow is injected by the owner when its behavior is defined.
    var onRetry: (() -> Void)? = nil

    var body: some View {
        CreatureListScaffold(
            idPrefix: "creatureListError",
            mode: selectedViewMode,
            onSelectMode: { selectedViewMode = $0 },
            onRegister: { isRegistrationPresented = true }
        ) {
            CreatureListStateMessage(
                title: "목록을 불러오지 못했어요",
                subtitle: "잠시 후 다시 시도해 주세요",
                idPrefix: "creatureListError.message"
            ) {
                Button { onRetry?() } label: {
                    Text("다시 시도")
                        .font(.custom("Jua", size: 14, relativeTo: .body))
                        .tracking(-0.2)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isElevated: true)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureListError.retry")
            }
        }
        .overlay {
            GeometryReader { geometry in
                // 화면 아래에서 104pt, 하단 탭 바 바로 위에 놓인다.
                FailureToast(message: "인터넷 연결을 확인해 주세요", identifier: "creatureListError.connectionToast")
                    .padding(.bottom, max(0, 104 - geometry.safeAreaInsets.bottom))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
        .fullScreenCover(isPresented: $isRegistrationPresented) {
            RegistrationView()
        }
    }
}
