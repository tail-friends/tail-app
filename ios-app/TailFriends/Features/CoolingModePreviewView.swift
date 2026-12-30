import SwiftUI

struct CoolingModePreviewView: View {
    let onClose: () -> Void

    @State private var isPreviewNoticePresented = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Capsule()
                .fill(CoolingModePalette.divider)
                .frame(width: 32, height: 4)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            titleRow
            dateFields
            dormantPreview
            Text("중간에 끄면 바로 일반 상태로 돌아가요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CoolingModePalette.tertiary)
                .accessibilityIdentifier("coolingMode.preview.disclaimer")

            Button {
                isPreviewNoticePresented = true
            } label: {
                Text("쿨링 시작")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(CoolingModePalette.forest, in: Capsule())
                    .overlay {
                        Capsule()
                            .strokeBorder(.white.opacity(0.14), lineWidth: 1)
                    }
                    .shadow(color: Color(red: 20.0 / 255, green: 18.0 / 255, blue: 15.0 / 255).opacity(0.18), radius: 5, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("coolingMode.start")
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
        .overlay(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .alert("미리보기", isPresented: $isPreviewNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("화면 미리보기에서는 쿨링 모드를 시작하거나 실제 상태를 바꾸지 않아요.")
        }
    }

    private var titleRow: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("쿨링(휴면) 모드")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CoolingModePalette.primary)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("coolingMode.title")

                Text("기간 동안 급여 알림과 거식 경고를 멈춰요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CoolingModePalette.tertiary)
                    .accessibilityIdentifier("coolingMode.subtitle")
            }

            Spacer(minLength: 0)

            Button(action: onClose) {
                Image("cooling_mode_close")
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("coolingMode.close")
        }
    }

    private var dateFields: some View {
        HStack(alignment: .top, spacing: 8) {
            dateField(title: "시작일", value: "11월 15일", identifier: "startDate")
            dateField(title: "종료일", value: "2월 20일", identifier: "endDate")
        }
    }

    private func dateField(title: String, value: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CoolingModePalette.secondary)

            HStack {
                Text(value)
                    .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                    .tracking(-0.1)
                    .foregroundStyle(CoolingModePalette.primary)
                    .accessibilityIdentifier("coolingMode.\(identifier).value")

                Spacer(minLength: 8)

                Image("cooling_mode_calendar")
                    .resizable()
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .frame(height: 47)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(CoolingModePalette.fieldGradient)
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .accessibilityElement(children: .contain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var dormantPreview: some View {
        HStack(alignment: .center, spacing: 12) {
            Color.clear
                .frame(width: 16.8, height: 25.2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("휴면 중 · Zzz")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CoolingModePalette.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(CoolingModePalette.sunken, in: Capsule())
                    .accessibilityIdentifier("coolingMode.status")

                Text("캐릭터는 은신처에서 잠들고, 종료일에 깨어나요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CoolingModePalette.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("coolingMode.preview.description")
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("coolingMode.preview")
    }
}

private enum CoolingModePalette {
    static let primary = Color(red: 43.0 / 255, green: 42.0 / 255, blue: 38.0 / 255)
    static let secondary = Color(red: 107.0 / 255, green: 103.0 / 255, blue: 94.0 / 255)
    static let tertiary = Color(red: 115.0 / 255, green: 110.0 / 255, blue: 101.0 / 255)
    static let divider = Color(red: 230.0 / 255, green: 225.0 / 255, blue: 214.0 / 255)
    static let forest = Color(red: 47.0 / 255, green: 107.0 / 255, blue: 87.0 / 255)
    static let sunken = Color(red: 243.0 / 255, green: 239.0 / 255, blue: 230.0 / 255)
    static let fieldGradient = LinearGradient(
        colors: [Color.white.opacity(0.94), Color.white.opacity(0.64)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
