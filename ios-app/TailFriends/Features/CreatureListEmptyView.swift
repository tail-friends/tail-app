import SwiftUI

struct CreatureListEmptyView: View {
    @State private var isRegistrationPresented = false
    @State private var selectedViewMode: CreatureListViewMode = .list

    var body: some View {
        CreatureListScaffold(
            idPrefix: "creatureList",
            mode: selectedViewMode,
            onSelectMode: { selectedViewMode = $0 },
            onRegister: { isRegistrationPresented = true }
        ) {
            CreatureListStateMessage(
                title: "첫 개체를 등록해 보세요",
                subtitle: "이름·종·급여 주기만 있으면 시작할 수 있어요",
                idPrefix: "creatureList.empty"
            ) {
                FigmaPrimaryButton(title: "개체 등록하기", identifier: "creatureList.empty.register") {
                    isRegistrationPresented = true
                }
            }
        }
        .fullScreenCover(isPresented: $isRegistrationPresented) {
            RegistrationView()
        }
    }
}
