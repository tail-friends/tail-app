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
        GeometryReader { geometry in
            VStack(spacing: 0) {
                navigationHeader
                    .padding(.top, 10)
                    .padding(.bottom, 30)

                VStack(alignment: .leading, spacing: 26) {
                    section(title: "건강 경고 기준", spacing: 18) {
                        glassCard {
                            VStack(spacing: 0) {
                                thresholdRow(
                                    title: "거식 경고",
                                    subtitle: "연속 안 먹음 횟수",
                                    value: anorexiaCount,
                                    suffix: "번",
                                    identifier: "healthWarning.anorexia",
                                    decrement: { anorexiaCount = max(0, anorexiaCount - 1) },
                                    increment: { anorexiaCount += 1 }
                                )
                                rowDivider
                                thresholdRow(
                                    title: "체중 감소 경고",
                                    subtitle: "최근 30일 기준",
                                    value: weightLossPercent,
                                    suffix: "%",
                                    identifier: "healthWarning.weightLoss",
                                    decrement: { weightLossPercent = max(0, weightLossPercent - 1) },
                                    increment: { weightLossPercent += 1 }
                                )
                                rowDivider
                                thresholdRow(
                                    title: "묽은 변 경고",
                                    subtitle: "연속 횟수",
                                    value: looseStoolCount,
                                    suffix: "번",
                                    identifier: "healthWarning.looseStool",
                                    decrement: { looseStoolCount = max(0, looseStoolCount - 1) },
                                    increment: { looseStoolCount += 1 }
                                )
                            }
                        }
                    }

                    section(title: "단위", spacing: 23) {
                        glassCard {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("온도 단위")
                                        .font(.custom("Jua", size: 14, relativeTo: .body))
                                        .foregroundStyle(WarningSettingsPalette.title)
                                    Text("서버에는 °C로 저장돼요")
                                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                                        .foregroundStyle(WarningSettingsPalette.secondary)
                                }

                                Spacer(minLength: 0)

                                temperaturePicker
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 76)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 390)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .background {
            Image("warning_units_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text("경고 기준 · 단위")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(WarningSettingsPalette.title)
                .accessibilityIdentifier("healthWarning.title")

            HStack {
                Button {
                    if let onBack { onBack() } else { dismiss() }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(WarningSettingsPalette.title)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                        .shadow(color: WarningSettingsPalette.shadow, radius: 8, x: 0, y: 3)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("healthWarning.back")

                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private func section<Content: View>(
        title: String,
        spacing: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(WarningSettingsPalette.secondary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .shadow(color: WarningSettingsPalette.shadow, radius: 16, x: 0, y: 6)
            .accessibilityElement(children: .contain)
    }

    private func thresholdRow(
        title: String,
        subtitle: String,
        value: Int,
        suffix: String,
        identifier: String,
        decrement: @escaping () -> Void,
        increment: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(WarningSettingsPalette.title)
                Text(subtitle)
                    .font(.custom("Jua", size: 10, relativeTo: .caption2))
                    .foregroundStyle(WarningSettingsPalette.secondary)
            }

            Spacer(minLength: 4)

            stepperButton(
                symbol: "minus",
                accessibilityLabel: "\(title) 줄이기",
                identifier: "\(identifier).decrement",
                isEnabled: value > 0,
                action: decrement
            )

            Text("\(value)\(suffix)")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(WarningSettingsPalette.title)
                .frame(minWidth: 36)
                .accessibilityIdentifier("\(identifier).value")

            stepperButton(
                symbol: "plus",
                accessibilityLabel: "\(title) 늘리기",
                identifier: "\(identifier).increment",
                isEnabled: true,
                action: increment
            )
        }
        .padding(.horizontal, 16)
        .frame(height: 65)
    }

    private func stepperButton(
        symbol: String,
        accessibilityLabel: String,
        identifier: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(WarningSettingsPalette.title)
                .frame(width: 28, height: 28)
                .background(.white.opacity(0.92), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier(identifier)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(WarningSettingsPalette.divider)
            .frame(height: 1)
            .padding(.horizontal, 16)
            .accessibilityHidden(true)
    }

    private var temperaturePicker: some View {
        HStack(spacing: 0) {
            ForEach(TemperatureUnit.allCases) { unit in
                Button {
                    temperatureUnit = unit
                } label: {
                    Text(unit.title)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(WarningSettingsPalette.title)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background {
                            if temperatureUnit == unit {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(.white)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(WarningSettingsPalette.divider, lineWidth: 1)
                                    }
                                    .shadow(color: WarningSettingsPalette.shadow, radius: 4, x: 0, y: 2)
                            }
                        }
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(unit.title)
                .accessibilityValue(temperatureUnit == unit ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("healthWarning.temperatureUnit.\(unit.rawValue)")
            }
        }
        .padding(.horizontal, 4)
        .frame(width: 140, height: 44)
        .background(.white.opacity(0.58), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.82), lineWidth: 1))
        .accessibilityElement(children: .contain)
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

private enum WarningSettingsPalette {
    static let title = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    static let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    static let divider = Color(red: 0xD9 / 255.0, green: 0xD4 / 255.0, blue: 0xC8 / 255.0).opacity(0.72)
    static let shadow = Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0).opacity(0.08)
}

#Preview {
    HealthWarningSettingsView()
}
