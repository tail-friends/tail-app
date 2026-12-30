import SwiftUI

struct WeightDialView: View {
    let onBack: () -> Void
    let onSave: () -> Void

    /// 0.1g 단위 정수. Figma 예시는 53.4g이고 눈금은 50~55g이다.
    @State private var tenths = 534

    private static let range = 500...550
    private static let previousTenths = 520

    private var angle: Double {
        DialRing.startAngle + DialRing.sweep * Double(tenths - Self.range.lowerBound) / Double(Self.range.count - 1)
    }

    private var valueText: String { String(format: "%.1f", Double(tenths) / 10) }

    private var changeText: String {
        let change = tenths - Self.previousTenths
        return (change < 0 ? "−" : "+") + String(format: "%.1fg", Double(abs(change)) / 10)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                FigmaBackground()

                ScrollView(showsIndicators: false) {
                    content
                        .frame(width: 342)
                        .padding(.top, 58)
                        .padding(.bottom, 110)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)

                saveButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .background(FeedingDialPalette.canvas)
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            navigationBar

            VStack(alignment: .leading, spacing: 4) {
                Text("욱이 · 지난 측정 52.0g (10월 13일)")
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 16)
                    .accessibilityIdentifier("weightDial.previous")

                Text("다이얼을 돌려 0.1g씩")
                    .font(.custom("Jua", size: 19))
                    .tracking(-0.3)
                    .foregroundStyle(FeedingDialPalette.primary)
                    .frame(height: 26)
                    .accessibilityIdentifier("weightDial.title")
            }

            dial
                .frame(maxWidth: .infinity)

            HStack(spacing: 13) {
                stepButton("−0.1", by: -1, identifier: "weightDial.decrease")
                stepButton("+0.1", by: 1, identifier: "weightDial.increase")
            }
            .frame(maxWidth: .infinity)

            HStack {
                Text("측정 시각")
                    .foregroundStyle(FeedingDialPalette.primary)
                Spacer()
                Text("오늘 오전 9:12")
                    .foregroundStyle(FeedingDialPalette.secondary)
                    .accessibilityIdentifier("weightDial.measuredAt")
            }
            .font(.custom("Jua", size: 13))
            .padding(.horizontal, 17)
            .frame(height: 56)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
        }
    }

    private var navigationBar: some View {
        HStack {
            Button(action: onBack) {
                Image("feeding_dial_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("weightDial.back")

            Spacer()
            Text("체중 기록")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(FeedingDialPalette.primary)
            Spacer()
            Color.clear.frame(width: 36, height: 36).accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    /// 340×340 영역에서 다이얼 중심으로부터 `radius`만큼 떨어진 위치. 0°는 위쪽이다.
    private func dialPoint(degrees: Double, radius: CGFloat) -> CGPoint {
        let radians = degrees * .pi / 180
        let dx = radius * CGFloat(sin(radians))
        let dy = radius * CGFloat(cos(radians))
        return CGPoint(x: 170 + dx, y: 170 - dy)
    }

    private func dialLabel(_ index: Int) -> some View {
        Text("\(50 + index)")
            .font(.custom("Jua", size: 11))
            .foregroundStyle(FeedingDialPalette.tertiary)
            .position(dialPoint(degrees: DialRing.startAngle + 60 * Double(index), radius: 160))
    }

    private var dialValue: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(valueText)
                    .font(.custom("Jua", size: 42))
                    .tracking(-0.3)
                    .foregroundStyle(FeedingDialPalette.primary)
                Text("g")
                    .font(.custom("Jua", size: 13))
                    .foregroundStyle(FeedingDialPalette.secondary)
            }
            .frame(height: 48)

            Text(changeText)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(FeedingDialPalette.forest)
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(FeedingDialPalette.positive, in: Capsule())
        }
    }

    private var dialArtwork: some View {
        let activeTickCount = tenths - Self.range.lowerBound + 1

        return ZStack {
            DialDisc(style: .glass, diameter: 300)
                .position(x: 170, y: 170)
            DialRing(tickCount: 51, majorEvery: 10, activeTickCount: activeTickCount, progressEnd: angle)
                .position(x: 170, y: 170)
            DialDisc(style: .core, diameter: 168)
                .position(x: 170, y: 170)
            DialKnob()
                .position(dialPoint(degrees: angle, radius: DialRing.radius))
            ForEach(0..<6, id: \.self) { dialLabel($0) }
            dialValue
                .position(x: 170, y: 170)
        }
    }

    private var dial: some View {
        dialArtwork
        .frame(width: 340, height: 340)
        .contentShape(Circle())
        .highPriorityGesture(DragGesture(minimumDistance: 4).onChanged { rotate(to: $0.location) })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("체중 다이얼")
        .accessibilityValue("\(valueText)g, 지난 측정보다 \(changeText)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(by: 1)
            case .decrement: step(by: -1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("weightDial.dial")
    }

    private func stepButton(_ title: String, by amount: Int, identifier: String) -> some View {
        Button { step(by: amount) } label: {
            Text(title)
                .font(.custom("Jua", size: 12))
                .foregroundStyle(FeedingDialPalette.secondary)
                .padding(.horizontal, 15)
                .frame(height: 35)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private var saveButton: some View {
        Button(action: onSave) {
            Text("저장")
                .font(.custom("Jua", size: 14))
                .tracking(-0.2)
                .foregroundStyle(.white)
                .frame(maxWidth: 342)
                .frame(height: 50)
                .background(FeedingDialPalette.forest, in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1) }
                .shadow(color: FeedingDialPalette.shadow, radius: 10, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("weightDial.save")
    }

    private func step(by amount: Int) {
        tenths = min(max(tenths + amount, Self.range.lowerBound), Self.range.upperBound)
    }

    private func rotate(to location: CGPoint) {
        let degrees = atan2(location.x - 170, 170 - location.y) * 180 / .pi
        // 아래쪽 빈 구간을 가로질러 50g과 55g 사이를 건너뛰지 않게 한다.
        guard abs(degrees - angle) < 180 else { return }
        let ratio = (degrees - DialRing.startAngle) / DialRing.sweep
        let value = Self.range.lowerBound + Int((ratio * Double(Self.range.count - 1)).rounded())
        tenths = min(max(value, Self.range.lowerBound), Self.range.upperBound)
    }
}
