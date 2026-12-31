import SwiftUI

struct CohabitationPreviewView: View {
    private let onBack: () -> Void

    @State private var selectedNames: Set<String> = ["욱이", "레오", "하루"]

    private let names = ["욱이", "레오", "하루", "치토"]

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(title: "합사 보기", idPrefix: "cohabitation", onBack: onBack) {
            EmptyView()
        } content: {
            habitat
            creaturePicker
            Text("최대 4마리까지 함께 볼 수 있어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("cohabitation.limit")
            disclaimer
        } bottom: {}
    }

    private var habitat: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(red: 228 / 255, green: 221 / 255, blue: 211 / 255))

                Image("pet_play_placeholder")
                    .resizable()
                    .frame(width: 28, height: 24)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    .accessibilityLabel("사육장 사진 자리")
                    .accessibilityIdentifier("cohabitation.habitat.placeholder")

                // The Figma frame reserves these three positions for character art.
                // The art itself is intentionally blank in this preview.
                Color.clear
                    .frame(width: 62.055, height: 69.083)
                    .rotationEffect(.degrees(30))
                    .position(x: 30.2 + 31.03, y: 119 + 34.54)
                    .accessibilityLabel("비어 있는 캐릭터 자리 1")
                    .accessibilityIdentifier("cohabitation.characterSlot.1")
                Color.clear
                    .frame(width: 52.298, height: 63.056)
                    .rotationEffect(.degrees(-20))
                    .position(x: 179 + 26.149, y: 56.69 + 31.528)
                    .accessibilityLabel("비어 있는 캐릭터 자리 2")
                    .accessibilityIdentifier("cohabitation.characterSlot.2")
                Color.clear
                    .frame(width: 60.448, height: 54.298)
                    .rotationEffect(.degrees(60))
                    .position(x: 185.35 + 30.224, y: 169 + 27.149)
                    .accessibilityLabel("비어 있는 캐릭터 자리 3")
                    .accessibilityIdentifier("cohabitation.characterSlot.3")
            }
        }
        .frame(height: 300)
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.9), lineWidth: 1) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("cohabitation.habitat")
    }

    private var creaturePicker: some View {
        HStack(spacing: 8) {
            ForEach(names, id: \.self) { name in
                let isSelected = selectedNames.contains(name)
                Button {
                    toggle(name)
                } label: {
                    FigmaChoicePill(title: name, isSelected: isSelected)
                        .contentShape(Rectangle().inset(by: -6))
                }
                .buttonStyle(.plain)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("cohabitation.creature.\(name)")
            }
        }
    }

    private var disclaimer: some View {
        Text("실제 합사를 권하는 것은 아니에요 · 화면에서만 함께 보여요")
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.warning)
            .frame(minHeight: 14)
            .padding(.horizontal, 15)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .figmaAmberGlass(shadowOpacity: 0.06)
            .accessibilityIdentifier("cohabitation.disclaimer")
    }

    private func toggle(_ name: String) {
        var updatedSelection = selectedNames
        if updatedSelection.contains(name) {
            updatedSelection.remove(name)
        } else if updatedSelection.count < 4 {
            updatedSelection.insert(name)
        }
        selectedNames = updatedSelection
    }
}

#if DEBUG
struct CohabitationPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                CohabitationPreviewView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("12-3 · 합사 보기")
                        .font(.custom("Jua", size: 18, relativeTo: .headline))
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .accessibilityIdentifier("cohabitation.preview.disclosure")

                    Text("선택한 개체와 사육장은 화면 예시예요. 실제 합사나 개체 정보 변경은 일어나지 않아요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Button("다시 열기") { isShowingScreen = true }
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .accessibilityIdentifier("cohabitation.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CreatureDetailStyle.ink.opacity(0.04).ignoresSafeArea())
            }
        }
        .preferredColorScheme(.light)
    }
}
#endif
