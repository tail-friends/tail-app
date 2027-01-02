import SwiftUI

/// 쿨링(휴면) 모드 시트 내용. F-25가 정해지지 않아 화면만 보여 준다.
struct CoolingModePreviewView: View {
    let onClose: () -> Void

    @State private var isPreviewNoticePresented = false

    var body: some View {
        Group {
            FigmaSheetHeader(
                title: "쿨링(휴면) 모드",
                subtitle: "기간 동안 급여 알림과 거식 경고를 멈춰요",
                idPrefix: "coolingMode",
                onClose: onClose
            )

            HStack(spacing: 8) {
                dateField(title: "시작일", value: "11월 15일", identifier: "startDate")
                dateField(title: "종료일", value: "2월 20일", identifier: "endDate")
            }

            dormantPreview

            caption("중간에 끄면 바로 일반 상태로 돌아가요", color: CreatureDetailStyle.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("coolingMode.preview.disclaimer")

            FigmaPrimaryButton(title: "쿨링 시작", identifier: "coolingMode.start") {
                isPreviewNoticePresented = true
            }
            .alert("미리보기", isPresented: $isPreviewNoticePresented) {
                Button("확인", role: .cancel) { }
            } message: {
                Text("화면 미리보기에서는 쿨링 모드를 시작하거나 실제 상태를 바꾸지 않아요.")
            }
        }
    }

    private func caption(_ text: String, color: Color = CreatureDetailStyle.secondary) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(color)
            .frame(minHeight: 14)
    }

    private func dateField(title: String, value: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            caption(title)

            HStack {
                Text(value)
                    .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityIdentifier("coolingMode.\(identifier).value")

                Spacer(minLength: 8)

                Image("cooling_mode_calendar")
                    .resizable()
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 15)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64, isOnWhite: true)
        }
    }

    private var dormantPreview: some View {
        HStack(spacing: 12) {
            // Figma에서도 비어 있는 캐릭터 자리.
            Color.clear
                .frame(width: 16.8, height: 25.2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                FigmaStatusBadge(title: "휴면 중 · Zzz", tone: .neutral)
                    .accessibilityIdentifier("coolingMode.status")
                caption("캐릭터는 은신처에서 잠들고, 종료일에 깨어나요")
                    .accessibilityIdentifier("coolingMode.preview.description")
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isOnWhite: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("coolingMode.preview")
    }
}
