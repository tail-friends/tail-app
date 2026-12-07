import SwiftUI

struct BatchCleaningConfirmationView: View {
    let onBack: () -> Void

    @State private var selectedMode: CleaningMode = .partial
    @State private var samples = CleaningSample.rows
    @State private var showsSaveNotice = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                CleaningPalette.canvas.ignoresSafeArea()

                Image("batch_cleaning_confirmation_background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 24)

                    modePicker
                        .padding(.horizontal, 24)
                        .padding(.top, 18)

                    sampleCard
                        .padding(.horizontal, 24)
                        .padding(.top, 16)

                    Text("미리보기 · 저장과 되돌리기는 아직 연결되지 않았어요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption2))
                        .foregroundStyle(CleaningPalette.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineLimit(1)
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .accessibilityIdentifier("batchCleaning.sampleCopy")

                    Spacer(minLength: 12)
                }
                .padding(.top, 50)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .overlay(alignment: .bottom) {
                saveButton
                    .padding(.horizontal, 24)
            }
        }
        .preferredColorScheme(.light)
        .alert("저장 미리보기", isPresented: $showsSaveNotice) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요.")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
                Image("batch_cleaning_confirmation_back")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 6, height: 10)
                    .frame(width: 36, height: 36)
                    .background(
                        LinearGradient(
                            colors: [.white.opacity(0.94), .white.opacity(0.64)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(.white, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("batchCleaning.back")

            Spacer()

            Text("3마리 청소 기록")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(CleaningPalette.ink)
                .accessibilityIdentifier("batchCleaning.title")

            Spacer()
            Color.clear
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var modePicker: some View {
        HStack(spacing: 0) {
            ForEach(CleaningMode.allCases) { mode in
                Button {
                    selectedMode = mode
                } label: {
                    Text(mode.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(selectedMode == mode ? .white : CleaningPalette.muted)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background {
                            if selectedMode == mode {
                                Capsule()
                                    .fill(CleaningPalette.green)
                                    .shadow(color: CleaningPalette.shadow.opacity(0.65), radius: 4, x: 0, y: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("batchCleaning.mode.\(mode.rawValue)")
                .accessibilityValue(selectedMode == mode ? "선택됨" : "선택 안 됨")
            }
        }
        .padding(3)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule()
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
                .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
        }
    }

    private var sampleCard: some View {
        VStack(spacing: 0) {
            ForEach(samples.indices, id: \.self) { index in
                if index > 0 {
                    Rectangle()
                        .fill(CleaningPalette.line)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
                sampleRow(index: index)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(.white, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: CleaningPalette.shadow.opacity(0.2), radius: 16, x: 0, y: 6)
        .accessibilityIdentifier("batchCleaning.sampleCard")
    }

    private func sampleRow(index: Int) -> some View {
        let sample = samples[index]
        return HStack(spacing: 12) {
            Text(sample.avatar)
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(CleaningPalette.green, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.white, lineWidth: 1))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(sample.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(CleaningPalette.ink)
                    .accessibilityIdentifier("batchCleaning.name.\(index)")

                Text("배변 상태")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CleaningPalette.muted)
            }

            Spacer(minLength: 4)

            HStack(spacing: 6) {
                ForEach(BowelCondition.allCases) { condition in
                    conditionButton(index: index, condition: condition)
                }
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchCleaning.row.\(index)")
    }

    private func conditionButton(index: Int, condition: BowelCondition) -> some View {
        let isSelected = samples[index].condition == condition

        return Button {
            samples[index].condition = condition
        } label: {
            Text(condition.title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(isSelected ? .white : CleaningPalette.secondary)
                .frame(minWidth: 48)
                .frame(height: 34)
                .background {
                    if isSelected {
                        Capsule().fill(CleaningPalette.green)
                    } else {
                        Capsule().fill(
                            LinearGradient(
                                    colors: [.white.opacity(0.78), .white.opacity(0.52)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                    }
                }
                .overlay {
                    Capsule()
                        .strokeBorder(
                            isSelected ? CleaningPalette.line.opacity(0.9) : .white.opacity(0.62),
                            lineWidth: 1
                        )
                }
                .shadow(
                    color: isSelected ? Color(red: 61 / 255.0, green: 46 / 255.0, blue: 31 / 255.0).opacity(0.06) : .clear,
                    radius: 2,
                    x: 0,
                    y: 1
                )
                .shadow(
                    color: isSelected ? Color(red: 61 / 255.0, green: 46 / 255.0, blue: 31 / 255.0).opacity(0.1) : .clear,
                    radius: 8,
                    x: 0,
                    y: 2
                )
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityIdentifier("batchCleaning.condition.\(index).\(condition.rawValue)")
    }

    private var saveButton: some View {
        Button {
            showsSaveNotice = true
        } label: {
            Text("3마리 저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(CleaningPalette.green, in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
                .shadow(color: CleaningPalette.shadow.opacity(0.65), radius: 8, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("batchCleaning.save")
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

private enum CleaningPalette {
    static let canvas = Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
    static let green = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let muted = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let line = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
    static let shadow = Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0)
}
