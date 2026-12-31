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
    var radius = DialRing.radius

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(
                center: CGPoint(x: rect.midX, y: rect.midY),
                radius: radius,
                startAngle: .degrees(startAngle - 90),
                endAngle: .degrees(endAngle - 90),
                clockwise: false
            )
        }
    }
}

/// 07, 07-1, 07-6이 함께 쓰는 상단 기간 선택과 캘린더 버튼.
struct CareTopControls: View {
    let isWeekSelected: Bool
    let todayIdentifier: String
    let weekIdentifier: String
    let calendarIdentifier: String
    var onToday: (() -> Void)?
    var onWeek: (() -> Void)?
    let onCalendar: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: 0) {
                period("오늘", isSelected: !isWeekSelected, identifier: todayIdentifier, action: onToday)
                period("주간", isSelected: isWeekSelected, identifier: weekIdentifier, action: onWeek)
            }
            .padding(4)
            .figmaGlass(in: Capsule())

            Spacer()

            Button(action: onCalendar) {
                Image("care_dial_saved_calendar")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
                    .contentShape(Rectangle().inset(by: -4))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("캘린더")
            .accessibilityIdentifier(calendarIdentifier)
        }
        .frame(height: 36)
    }

    private func period(
        _ title: String, isSelected: Bool, identifier: String, action: (() -> Void)?
    ) -> some View {
        Button { action?() } label: {
            Text(title)
                .font(.custom("Jua", size: 12))
                .foregroundStyle(isSelected ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
                .padding(.horizontal, isSelected ? 13 : 12)
                .frame(height: isSelected ? 28 : 26)
                .background {
                    if isSelected { Color.clear.figmaSelectedSurface(in: Capsule()) }
                }
                .contentShape(Rectangle().inset(by: -8))
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }
}

/// 점과 이름으로 된 기록 종류 안내.
struct CareLegendItem: View {
    let title: String
    let color: Color
    var isOutlined = false

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .strokeBorder(color, lineWidth: isOutlined ? 1 : 3)
                .frame(width: 6, height: 6)
                .accessibilityHidden(true)
            Text(title)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(CreatureDetailStyle.secondary)
        }
        .frame(height: 14)
        .accessibilityElement(children: .combine)
    }
}

/// 다음 급여까지 남은 시간을 보여 주는 다이얼. 342×340 영역의 중심이 Figma 다이얼 중심(195, 388)과 같다.
struct CareDialFace: View {
    let ring: String
    let value: String
    let unit: String
    /// 진행 호가 끝나는 각도. 자산 카탈로그가 그리지 않는 호와 손잡이의 그림자를 채운다.
    var elapsedAngle: Double?

    var body: some View {
        ZStack {
            DialDisc(style: .glass, diameter: 300)
            if let elapsedAngle {
                DialArc(startAngle: 0, endAngle: elapsedAngle, radius: 110)
                    .stroke(CreatureDetailStyle.green, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .shadow(color: CreatureDetailStyle.green.opacity(0.35), radius: 6, y: 4)
                    .frame(width: 300, height: 300)
            }
            Image(ring)
                .resizable()
                .frame(width: 300, height: 300)
            if let elapsedAngle {
                knobShadow
                    .offset(y: -110)
                    .rotationEffect(.degrees(elapsedAngle))
            }
            DialDisc(style: .core, diameter: 176)

            VStack(spacing: 4) {
                Text("다음 급여까지")
                    .font(.custom("Jua", size: 15))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(height: 19)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(value)
                        .font(.custom("Jua", size: 28))
                        .foregroundStyle(CreatureDetailStyle.ink)
                    Text(unit)
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                }
                .frame(height: 32)
            }

            label("0", x: 168, y: 8)
            label("1일", x: 335, y: 170)
            label("2일", x: 169, y: 332)
            label("3일", x: 3, y: 170)
        }
        .frame(width: 342, height: 340)
    }

    private var knobShadow: some View {
        Circle()
            .fill(Color(red: 47 / 255, green: 38 / 255, blue: 32 / 255).opacity(0.22))
            .blur(radius: 5)
            .mask {
                Rectangle()
                    .padding(-20)
                    .overlay { Circle().blendMode(.destinationOut) }
                    .compositingGroup()
            }
            .frame(width: 24, height: 24)
    }

    private func label(_ text: String, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .fixedSize()
            .position(x: x, y: y)
    }
}

/// 다이얼 아래의 정보 카드(높이 51).
struct CareInfoCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(height: 14)
            Text(value)
                .font(.custom("Jua", size: 13))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(height: 19)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 51)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
