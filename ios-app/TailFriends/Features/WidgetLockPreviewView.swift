import SwiftUI

struct WidgetLockPreviewView: View {
    @State private var isShowingPreviewNotice = false

    private let previewNotice = "디자인 미리보기입니다. 실제 급여 기록이나 시스템 위젯은 변경되지 않았습니다."

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / 390, geometry.size.height / 844)
            // Figma의 아일랜드(y 12)는 실제 기기의 카메라 영역에 가려져, 그 바로 아래로만 내린다.
            let islandTop: CGFloat = 48

            ZStack(alignment: .topLeading) {
                FigmaBackground(showsGreen: false)
                    .frame(width: 390, height: 844)

                dynamicIsland
                    .frame(width: 390)
                    .offset(y: islandTop)

                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 14))
                    .tracking(-0.2)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(height: 20)
                    .accessibilityIdentifier("widgetLockPreview.date")
                    .frame(width: 390)
                    .offset(y: 80)

                Text("9:41")
                    .font(.custom("Jua", size: 78))
                    .tracking(-2)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(height: 80)
                    .accessibilityIdentifier("widgetLockPreview.time")
                    .frame(width: 390)
                    .offset(y: 102)

                lockWidget
                    .offset(x: 59.5, y: 210)

                homeWidget
                    .offset(x: 24, y: 502)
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
            // 캐릭터 자리. Figma에서도 비어 있다.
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
        .background(CreatureDetailStyle.green, in: Capsule())
    }

    private var lockWidget: some View {
        HStack(spacing: 10) {
            Color.clear
                .frame(width: 16.8, height: 25.2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text("욱이 · 오늘 급여")
                    .frame(height: 19)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("widgetLockPreview.lock.title")

                Text("레오 2일 지남 · 하루 D-2")
                    .frame(height: 19)
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .accessibilityIdentifier("widgetLockPreview.lock.detail")
            }
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.white.opacity(0.22), in: CreatureDetailStyle.card)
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
                        .tracking(-0.1)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(height: 19)
                        .accessibilityIdentifier("widgetLockPreview.home.petName")

                    FigmaStatusBadge(title: "오늘 급여", tone: .warning)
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
                    .background(CreatureDetailStyle.green, in: Capsule())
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
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .frame(height: 14)
                .accessibilityIdentifier("widgetLockPreview.home.hint")
        }
        .padding(16)
        .frame(width: 342, alignment: .leading)
        .background(WidgetLockPreviewPalette.canvas.opacity(0.85), in: RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("widgetLockPreview.home")
    }
}

private enum WidgetLockPreviewPalette {
    static let canvas = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xF0 / 255)
}
