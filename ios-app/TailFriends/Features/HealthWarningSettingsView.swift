import SwiftUI

struct HealthWarningSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var anorexiaCount = 3
    @State private var weightLossPercent = 10
    @State private var looseStoolCount = 2
    @State private var temperatureUnit: TemperatureUnit = .celsius

    private let onBack: (() -> Void)?

    init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(title: "경고 기준 · 단위", idPrefix: "healthWarning", onBack: { if let onBack { onBack() } else { dismiss() } }) {
            EmptyView()
        } content: {
            sectionTitle("건강 경고 기준")
            card {
                thresholdRow(
                    title: "거식 경고",
                    subtitle: "연속 안 먹음 횟수",
                    value: $anorexiaCount,
                    suffix: "번",
                    identifier: "healthWarning.anorexia"
                )
                rowDivider
                thresholdRow(
                    title: "체중 감소 경고",
                    subtitle: "최근 30일 기준",
                    value: $weightLossPercent,
                    suffix: "%",
                    identifier: "healthWarning.weightLoss"
                )
                rowDivider
                thresholdRow(
                    title: "묽은 변 경고",
                    subtitle: "연속 횟수",
                    value: $looseStoolCount,
                    suffix: "번",
                    identifier: "healthWarning.looseStool"
                )
            }
            sectionTitle("단위")
            card {
                row(title: "온도 단위", subtitle: "서버에는 °C로 저장돼요") {
                    FigmaSegmentedControl(
                        options: TemperatureUnit.allCases.map { ($0, $0.title, "healthWarning.temperatureUnit.\($0.rawValue)") },
                        selection: $temperatureUnit,
                        isOnWhite: false
                    )
                    .frame(width: 140)
                }
            }
        } bottom: {
            EmptyView()
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: 19)
            .padding(.top, 4)
            .accessibilityAddTraits(.isHeader)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.horizontal, 17)
            .padding(.vertical, 3)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
            .accessibilityElement(children: .contain)
    }

    private func row<Trailing: View>(
        title: String, subtitle: String, @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                Text(subtitle)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
            }
            Spacer(minLength: 0)
            trailing()
        }
        .padding(.vertical, 14)
    }

    private func thresholdRow(
        title: String, subtitle: String, value: Binding<Int>, suffix: String, identifier: String
    ) -> some View {
        row(title: title, subtitle: subtitle) {
            HStack(spacing: 10) {
                stepperButton("−", label: "\(title) 줄이기", identifier: "\(identifier).decrement") {
                    value.wrappedValue = max(0, value.wrappedValue - 1)
                }
                .disabled(value.wrappedValue == 0)

                Text(verbatim: "\(value.wrappedValue)\(suffix)")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("\(identifier).value")

                stepperButton("+", label: "\(title) 늘리기", identifier: "\(identifier).increment") {
                    value.wrappedValue += 1
                }
            }
        }
    }

    private func stepperButton(
        _ symbol: String, label: String, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(symbol)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(width: 28, height: 28)
                .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
                .contentShape(Rectangle().inset(by: -8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private var rowDivider: some View {
        CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
    }
}

private enum TemperatureUnit: String, CaseIterable, Identifiable {
    case celsius
    case fahrenheit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .celsius: "°C"
        case .fahrenheit: "°F"
        }
    }
}

#Preview {
    HealthWarningSettingsView()
}
