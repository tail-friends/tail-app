import SwiftUI

struct CharacterCreationResultPreview: View {
    let onClose: () -> Void
    let onSave: () -> Void
    let onOtherPhoto: () -> Void

    @State private var selectedShape = "게코"
    @State private var selectedPattern = "점박이"
    @State private var selectedColor = "몸"

    var body: some View {
        FigmaScreen(
            title: "캐릭터 만들기", idPrefix: "characterResult", warmY: 552, spacing: 20, isClose: true, onBack: onClose
        ) {
            EmptyView()
        } content: {
            previewCard

            Text("바꾸는 즉시 사육장 캐릭터에 반영돼요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)

            customizationCard

            VStack(spacing: 8) {
                FigmaPrimaryButton(title: "저장", identifier: "characterResult.save", height: 50, action: onSave)
                FigmaGlassButton(
                    title: "다른 사진 고르기", identifier: "characterResult.otherPhoto", isSubtle: true, action: onOtherPhoto
                )
            }
        } bottom: {
            EmptyView()
        }
    }

    private var previewCard: some View {
        Text("AI가 본 모습: 탠저린 레오파드 게코")
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.ink)
            .frame(minHeight: 19)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 210, alignment: .topLeading)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("AI가 본 모습: 탠저린 레오파드 게코")
            .accessibilityIdentifier("characterResult.previewCard")
    }

    private var customizationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            FigmaFieldLabel(title: "체형")
            selector("체형", options: ["게코", "도마뱀", "뱀", "거북"], selection: $selectedShape)
            FigmaFieldLabel(title: "무늬")
            selector("무늬", options: ["점박이", "가로 밴드", "세로 줄", "없음"], selection: $selectedPattern)
            FigmaFieldLabel(title: "색")
            HStack(spacing: 8) {
                colorOption("몸", asset: "character_result_color_body")
                colorOption("무늬", asset: "character_result_color_pattern")
                colorOption("배", asset: "character_result_color_belly")
                colorOption("눈", asset: "character_result_color_pattern")
            }
        }
        .padding(19)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private func selector(_ title: String, options: [String], selection: Binding<String>) -> some View {
        FigmaSegmentedControl(
            options: options.map { (value: $0, title: $0, identifier: "characterResult.\(title).\($0)") },
            selection: selection,
            isOnWhite: false
        )
    }

    private func colorOption(_ title: String, asset: String) -> some View {
        let isSelected = selectedColor == title
        let shape = RoundedRectangle(cornerRadius: 12)

        return Button {
            selectedColor = title
        } label: {
            VStack(spacing: 6) {
                Image(asset).resizable().frame(width: 26, height: 26)
                Text(title)
                    .font(.custom("Jua", size: isSelected ? 13 : 11, relativeTo: .body))
                    .foregroundStyle(isSelected ? CreatureDetailStyle.ink : CreatureDetailStyle.secondary)
                    .frame(minHeight: isSelected ? 19 : 14)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, isSelected ? 11 : 13)
            .background {
                if isSelected {
                    Color.clear.figmaSelectedSurface(in: shape)
                } else {
                    Color.clear.figmaGlass(in: shape, from: 0.94, to: 0.64)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("characterResult.color.\(title)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
