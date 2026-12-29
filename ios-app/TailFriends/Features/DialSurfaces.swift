import SwiftUI

/// 다이얼의 유리판과 중심 원. 반투명 면 아래로 그림자가 비치지 않게 바깥쪽만 남긴다.
struct DialDisc: View {
    enum Style { case glass, core }

    let style: Style
    let diameter: CGFloat

    var body: some View {
        let isGlass = style == .glass

        ZStack {
            Circle()
                .fill(Color(red: 60 / 255, green: 50 / 255, blue: 40 / 255).opacity(isGlass ? 0.1 : 0.12))
                .padding(isGlass ? 4 : 2)
                .blur(radius: isGlass ? 24 : 15)
                .offset(y: isGlass ? 24 : 14)
                .mask {
                    Rectangle()
                        .padding(-100)
                        .overlay { Circle().blendMode(.destinationOut) }
                        .compositingGroup()
                }
            Circle().fill(.white.opacity(isGlass ? 0.28 : 0.55))
            Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

struct DialKnob: View {
    var body: some View {
        Circle()
            .fill(.white.opacity(0.5))
            .overlay { Circle().strokeBorder(.white, lineWidth: 1) }
            .overlay {
                Circle()
                    .fill(Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255))
                    .frame(width: 8, height: 8)
            }
            .frame(width: 30, height: 30)
            .shadow(color: Color(red: 47 / 255, green: 38 / 255, blue: 32 / 255).opacity(0.22), radius: 5, x: 0, y: 4)
            .accessibilityHidden(true)
    }
}

/// 300° 다이얼의 눈금, 트랙, 진행 호. 07-3a와 07-4가 함께 쓴다.
struct DialRing: View {
    let tickCount: Int
    let majorEvery: Int
    let activeTickCount: Int
    var progressStart = DialRing.startAngle
    let progressEnd: Double?

    static let startAngle = -150.0
    static let sweep = 300.0
    static let radius: CGFloat = 112

    var body: some View {
        ZStack {
            ForEach(0..<tickCount, id: \.self) { index in
                let isMajor = index.isMultiple(of: majorEvery)
                let isActive = isMajor || index < activeTickCount

                Capsule()
                    .fill(isActive
                        ? Color(red: 154 / 255, green: 148 / 255, blue: 137 / 255).opacity(0.9)
                        : Color(red: 201 / 255, green: 194 / 255, blue: 181 / 255).opacity(0.7))
                    .frame(width: isMajor ? 1.6 : 1, height: isMajor ? 13.6 : 9)
                    .offset(y: isMajor ? -134 : -136)
                    .rotationEffect(.degrees(Self.startAngle + Self.sweep * Double(index) / Double(tickCount - 1)))
            }

            DialArc(startAngle: Self.startAngle, endAngle: Self.startAngle + Self.sweep)
                .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .shadow(color: FeedingDialPalette.shadow.opacity(0.6), radius: 1, x: 0, y: 1)

            if let progressEnd {
                DialArc(startAngle: progressStart, endAngle: progressEnd)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(red: 90 / 255, green: 158 / 255, blue: 130 / 255),
                                FeedingDialPalette.forest
                            ],
                            startPoint: UnitPoint(x: 38 / 300, y: 0.5),
                            endPoint: UnitPoint(x: 241 / 300, y: 0.5)
                        ),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .shadow(color: FeedingDialPalette.forest.opacity(0.35), radius: 6, x: 0, y: 4)
            }
        }
        .frame(width: 300, height: 300)
        .accessibilityHidden(true)
    }
}

private struct DialArc: Shape {
    let startAngle: Double
    let endAngle: Double

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(
                center: CGPoint(x: rect.midX, y: rect.midY),
                radius: DialRing.radius,
                startAngle: .degrees(startAngle - 90),
                endAngle: .degrees(endAngle - 90),
                clockwise: false
            )
        }
    }
}
