import SwiftUI

struct WidgetLockPreviewView: View {
    @State private var isShowingPreviewNotice = false

    private let previewNotice = "디자인 미리보기입니다. 실제 급여 기록이나 시스템 위젯은 변경되지 않았습니다."

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / 390, geometry.size.height / 844)
            // This preview is rendered edge-to-edge; keep the simulated pill below
            // the iPhone 17e's physical notch, which otherwise hides its top row.
            let topClearance: CGFloat = 64

            ZStack(alignment: .top) {
                WidgetLockPreviewPalette.canvas
                Image("widget_lock_preview_background")
                    .resizable()
                    .frame(width: 390, height: 844)
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    dynamicIsland
                        .padding(.top, topClearance)

                    Text("10월 20일 화요일")
                        .font(.custom("Jua", size: 14, relativeTo: .body))
                        .foregroundStyle(WidgetLockPreviewPalette.ink)
                        .frame(height: 20)
                        .padding(.top, 38)
                        .accessibilityIdentifier("widgetLockPreview.date")

                    Text("9:41")
                        .font(.custom("Jua", size: 78, relativeTo: .largeTitle))
                        .tracking(-2)
                        .foregroundStyle(WidgetLockPreviewPalette.ink)
                        .frame(height: 80)
                        .padding(.top, 2)
                        .accessibilityIdentifier("widgetLockPreview.time")

                    lockWidget
                        .padding(.top, 28)
                        .offset(x: -45.5)

                    Spacer(minLength: 0)

                    homeWidget
                        .padding(.bottom, 183)
                }
                .frame(width: 390, height: 844)
            }
            .frame(width: 390, height: 844)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            .clipped()
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .preferredColorScheme(.light)
        .alert("미리보기", isPresented: $isShowingPreviewNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(previewNotice)
        }
    }

    private var dynamicIsland: some View {
        HStack(spacing: 8) {
            Color.clear
                .frame(width: 12, height: 18)
                .accessibilityHidden(true)

            Text("욱이 오늘 급여")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .accessibilityIdentifier("widgetLockPreview.islandTitle")
        }
        .padding(.leading, 10)
        .padding(.trailing, 14)
        .padding(.vertical, 6)
        .background(WidgetLockPreviewPalette.green, in: Capsule())
    }

    private var lockWidget: some View {
        HStack(spacing: 10) {
            Color.clear
                .frame(width: 17, height: 25)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text("욱이 · 오늘 급여")
                    .foregroundStyle(WidgetLockPreviewPalette.ink)
                    .accessibilityIdentifier("widgetLockPreview.lock.title")

                Text("레오 2일 지남 · 하루 D-2")
                    .foregroundStyle(WidgetLockPreviewPalette.secondary)
                    .accessibilityIdentifier("widgetLockPreview.lock.detail")
            }
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .lineSpacing(0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white.opacity(0.22))
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("widgetLockPreview.lock")
    }

    private var homeWidget: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Color.clear
                    .frame(width: 36, height: 54)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("욱이")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(WidgetLockPreviewPalette.ink)
                        .accessibilityIdentifier("widgetLockPreview.home.petName")

                    Text("오늘 급여")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(WidgetLockPreviewPalette.warning)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(WidgetLockPreviewPalette.warningSoft, in: Capsule())
                        .accessibilityIdentifier("widgetLockPreview.home.status")
                }

                Spacer(minLength: 0)
            }
            .frame(height: 54)

            Button {
                isShowingPreviewNotice = true
            } label: {
                Text("급여 완료")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 39)
                    .background(WidgetLockPreviewPalette.green, in: Capsule())
                    .overlay(alignment: .top) {
                        Capsule()
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    }
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("widgetLockPreview.home.completeFeeding")

            Text("홈 화면 위젯 · 여러 마리면 보일 개체를 골라요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(WidgetLockPreviewPalette.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityIdentifier("widgetLockPreview.home.hint")
        }
        .padding(16)
        .frame(width: 342, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(WidgetLockPreviewPalette.canvas.opacity(0.85))
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("widgetLockPreview.home")
    }
}

private enum WidgetLockPreviewPalette {
    static let canvas = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF0 / 255)
    static let ink = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x26 / 255)
    static let green = Color(red: 0x2F / 255, green: 0x6B / 255, blue: 0x57 / 255)
    static let secondary = Color(red: 0x6B / 255, green: 0x67 / 255, blue: 0x5E / 255)
    static let tertiary = Color(red: 0x73 / 255, green: 0x6E / 255, blue: 0x65 / 255)
    static let warning = Color(red: 0x96 / 255, green: 0x57 / 255, blue: 0x0C / 255)
    static let warningSoft = Color(red: 0xFB / 255, green: 0xEB / 255, blue: 0xD3 / 255)
}
