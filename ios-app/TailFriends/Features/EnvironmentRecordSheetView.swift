import SwiftUI

struct EnvironmentRecordSheetView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(EnvironmentRecordPalette.line)
                .frame(width: 32, height: 4)
                .accessibilityHidden(true)

            header
            measurements
            guidance
            saveButton
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.white)
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("환경 기록")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(EnvironmentRecordPalette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("environmentRecord.title")

                Text("레오파드 게코 적정 범위 기준")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(EnvironmentRecordPalette.secondary)
                    .accessibilityIdentifier("environmentRecord.subtitle")
            }

            Spacer(minLength: 0)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(EnvironmentRecordPalette.ink)
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Circle().fill(LinearGradient(
                                    colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                            }
                    }
                    .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("environmentRecord.close")
        }
        .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
    }

    private var measurements: some View {
        HStack(alignment: .top, spacing: 8) {
            measurement(
                title: "핫존",
                value: "31.5",
                unit: "°C",
                status: "적정 범위 안",
                isHighlighted: false,
                statusIsWarning: false,
                identifier: "hotZone"
            )
            measurement(
                title: "쿨존",
                value: "22.0",
                unit: "°C",
                status: "적정 24–27°C",
                isHighlighted: true,
                statusIsWarning: true,
                identifier: "coolZone"
            )
            measurement(
                title: "습도",
                value: "38",
                unit: "%",
                status: "적정 범위 안",
                isHighlighted: false,
                statusIsWarning: false,
                identifier: "humidity"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("environmentRecord.measurements")
    }

    private func measurement(
        title: String,
        value: String,
        unit: String,
        status: String,
        isHighlighted: Bool,
        statusIsWarning: Bool,
        identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(EnvironmentRecordPalette.secondary)
                .lineLimit(1)
                .accessibilityIdentifier("environmentRecord.\(identifier).title")

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.custom("Jua", size: 28, relativeTo: .title))
                    .tracking(-1)
                    .foregroundStyle(isHighlighted ? EnvironmentRecordPalette.warning : EnvironmentRecordPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .accessibilityIdentifier("environmentRecord.\(identifier).value")

                Text(unit)
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(EnvironmentRecordPalette.tertiary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 62)
            .padding(.horizontal, 2)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isHighlighted ? EnvironmentRecordPalette.warningSoft : .white.opacity(0.7))
                    .overlay {
                        if !isHighlighted {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(LinearGradient(
                                    colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        }
                    }
            }
            .overlay {
                if !isHighlighted {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(.white, lineWidth: 1)
                        .allowsHitTesting(false)
                }
            }
            Text(status)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(statusIsWarning ? EnvironmentRecordPalette.warning : EnvironmentRecordPalette.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("environmentRecord.\(identifier).status")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("environmentRecord.\(identifier)")
    }

    private var guidance: some View {
        HStack(alignment: .center, spacing: 10) {
            Color.clear
                .frame(width: 14, height: 22)
                .accessibilityHidden(true)

            Text("쿨존이 낮아서 캐릭터가 웅크리고 있어요. 적당해지면 바스킹 바위로 올라가요.")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .lineSpacing(3)
                .foregroundStyle(EnvironmentRecordPalette.secondary)
                .frame(width: 270, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("environmentRecord.guidance")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white, lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var saveButton: some View {
        Button(action: onClose) {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(EnvironmentRecordPalette.green, in: Capsule())
                .shadow(color: EnvironmentRecordPalette.buttonShadow, radius: 10, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("environmentRecord.save")
    }
}

private enum EnvironmentRecordPalette {
    static let ink = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x26 / 255)
    static let secondary = Color(red: 0x6B / 255, green: 0x67 / 255, blue: 0x5E / 255)
    static let tertiary = Color(red: 0x73 / 255, green: 0x6E / 255, blue: 0x65 / 255)
    static let warning = Color(red: 0x96 / 255, green: 0x57 / 255, blue: 0x0C / 255)
    static let warningSoft = Color(red: 0xFB / 255, green: 0xEB / 255, blue: 0xD3 / 255)
    static let green = Color(red: 0x2F / 255, green: 0x6B / 255, blue: 0x57 / 255)
    static let line = Color(red: 0xE6 / 255, green: 0xE1 / 255, blue: 0xD6 / 255)
    static let buttonShadow = Color(red: 0x14 / 255, green: 0x12 / 255, blue: 0x0F / 255).opacity(0.18)
}
