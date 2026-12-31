import SwiftUI

/// `figmaBottomSheet` 안에 놓는 환경 기록(Figma 05-f).
struct EnvironmentRecordSheetView: View {
    let onClose: () -> Void

    var body: some View {
        FigmaSheetHeader(
            title: "환경 기록", subtitle: "레오파드 게코 적정 범위 기준", idPrefix: "environmentRecord", onClose: onClose
        )

        HStack(alignment: .top, spacing: 8) {
            measurement("핫존", value: "31.5", unit: "°C", status: "적정 범위 안", identifier: "hotZone")
            measurement(
                "쿨존", value: "22.0", unit: "°C", status: "적정 24–27°C", isWarning: true, identifier: "coolZone"
            )
            measurement("습도", value: "38", unit: "%", status: "적정 범위 안", identifier: "humidity")
        }
        .accessibilityIdentifier("environmentRecord.measurements")

        guidance

        FigmaPrimaryButton(title: "저장", identifier: "environmentRecord.save", action: onClose)
    }

    private func measurement(
        _ title: String, value: String, unit: String, status: String, isWarning: Bool = false, identifier: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("environmentRecord.\(identifier).title")

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.custom("Jua", size: 28, relativeTo: .title))
                    .tracking(-1)
                    .foregroundStyle(isWarning ? CreatureDetailStyle.warning : CreatureDetailStyle.ink)
                    .accessibilityIdentifier("environmentRecord.\(identifier).value")
                Text(unit)
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(isWarning ? CreatureDetailStyle.secondary : CreatureDetailStyle.tertiary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            // Figma에서 경고 칸은 테두리가 없고 6pt 낮다.
            .frame(maxWidth: .infinity, minHeight: isWarning ? 56 : 62)
            .background {
                let shape = RoundedRectangle(cornerRadius: 12)
                if isWarning {
                    shape.fill(Color(red: 251 / 255, green: 235 / 255, blue: 211 / 255))
                } else {
                    Color.clear.figmaGlass(in: shape, from: 0.94, to: 0.64, isOnWhite: true)
                }
            }

            Text(status)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(isWarning ? CreatureDetailStyle.warning : CreatureDetailStyle.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 14)
                .accessibilityIdentifier("environmentRecord.\(identifier).status")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("environmentRecord.\(identifier)")
    }

    private var guidance: some View {
        HStack(spacing: 10) {
            // Figma의 도마뱀 캐릭터 자리(비어 있음).
            Color.clear
                .frame(width: 14.4, height: 21.6)
                .accessibilityHidden(true)

            Text("쿨존이 낮아서 캐릭터가 웅크리고 있어요. 적당해지면 바스킹 바위로 올라가요.")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .lineSpacing(6)
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(width: 270, alignment: .leading)
                .frame(minHeight: 38)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("environmentRecord.guidance")
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isOnWhite: true)
    }
}
