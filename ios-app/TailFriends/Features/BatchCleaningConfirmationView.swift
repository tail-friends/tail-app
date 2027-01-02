import SwiftUI

struct BatchCleaningConfirmationView: View {
    let onBack: () -> Void

    @State private var selectedMode: CleaningMode = .partial
    @State private var samples = CleaningSample.rows
    @State private var showsSaveNotice = false

    var body: some View {
        FigmaScreen(title: "3마리 청소 기록", idPrefix: "batchCleaning", onBack: onBack) {
            EmptyView()
        } content: {
            FigmaSegmentedControl(
                options: CleaningMode.allCases.map {
                    (value: $0, title: $0.title, identifier: "batchCleaning.mode.\($0.rawValue)")
                },
                selection: $selectedMode,
                isOnWhite: false,
                isAccent: true
            )

            sampleCard

            Text("저장 후 5초 동안 되돌릴 수 있어요 · 하나라도 실패하면 전부 저장하지 않아요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 16)
                .accessibilityIdentifier("batchCleaning.sampleCopy")
        } bottom: {
            FigmaPrimaryButton(title: "3마리 저장", identifier: "batchCleaning.save", height: 50) {
                showsSaveNotice = true
            }
        }
        .alert("저장 미리보기", isPresented: $showsSaveNotice) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요.")
        }
    }

    private var sampleCard: some View {
        VStack(spacing: 0) {
            ForEach(samples.indices, id: \.self) { index in
                if index > 0 {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }
                sampleRow(index: index)
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchCleaning.sampleCard")
    }

    private func sampleRow(index: Int) -> some View {
        let sample = samples[index]
        return HStack(spacing: 12) {
            FigmaPetAvatar(initial: sample.avatar)

            VStack(alignment: .leading, spacing: 3) {
                Text(sample.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 18)
                    .accessibilityIdentifier("batchCleaning.name.\(index)")

                Text("배변 상태")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                ForEach(BowelCondition.allCases) { condition in
                    let isSelected = sample.condition == condition

                    Button { samples[index].condition = condition } label: {
                        FigmaAccentPill(title: condition.title, isSelected: isSelected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                    .accessibilityIdentifier("batchCleaning.condition.\(index).\(condition.rawValue)")
                }
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchCleaning.row.\(index)")
    }
}

private enum CleaningMode: String, CaseIterable, Identifiable {
    case partial
    case full

    var id: String { rawValue }

    var title: String {
        switch self {
        case .partial: "부분 · 배설물"
        case .full: "전체 · 바닥재 교체"
        }
    }
}

private enum BowelCondition: String, CaseIterable, Identifiable {
    case normal
    case soft
    case none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal: "정상"
        case .soft: "묽음"
        case .none: "없음"
        }
    }
}

private struct CleaningSample {
    let name: String
    let avatar: String
    var condition: BowelCondition

    static let rows = [
        CleaningSample(name: "레오", avatar: "레", condition: .normal),
        CleaningSample(name: "욱이", avatar: "욱", condition: .normal),
        CleaningSample(name: "하루", avatar: "하", condition: .normal)
    ]
}
