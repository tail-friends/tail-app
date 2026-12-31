import SwiftUI

struct WeightTrendChartView: View {
    let snapshot: WeightTrendSnapshot
    @Binding var selectedPointID: String

    private let ink = CreatureDetailStyle.ink
    private let secondary = CreatureDetailStyle.secondary
    private let tertiary = CreatureDetailStyle.tertiary

    var body: some View {
        GeometryReader { geometry in
            let layout = WeightTrendChartLayout(snapshot: snapshot, size: geometry.size)
            let locations = layout.locations
            let linePositions = layout.linePositions
            let selectedLocation = locations.first { $0.point.id == selectedPointID }

            ZStack(alignment: .topLeading) {
                ForEach([30.5, 75.5, 120.5], id: \.self) { y in
                    horizontalRule(at: y, from: 0, to: geometry.size.width, color: CreatureDetailStyle.line, dash: [2, 4])
                }

                if let first = locations.first, let last = locations.last, !linePositions.isEmpty {
                    areaPath(positions: linePositions, bottom: layout.plotBottom)
                        .fill(secondary.opacity(0.08))

                    linePath(positions: linePositions)
                        .stroke(ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                    horizontalRule(at: 18, from: -2, to: geometry.size.width + 2, color: secondary, dash: [4, 3])
                    horizontalRule(at: 126, from: -2, to: geometry.size.width + 2, color: Color(weightTrendChartHex: 0xD3CCBE), dash: [4, 3])

                    Text("최대 \(snapshot.maximumWeight, specifier: "%.1f")g")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                        .frame(minHeight: 14)
                        .offset(x: 2, y: 2)
                        .accessibilityIdentifier("weightTrend.chart.maximum")

                    Text("최소 \(snapshot.minimumWeight, specifier: "%.1f")g")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(tertiary)
                        .frame(minHeight: 14)
                        .offset(x: 2, y: 110)
                        .accessibilityIdentifier("weightTrend.chart.minimum")

                    if let selectedLocation {
                        Path { path in
                            path.move(to: CGPoint(x: selectedLocation.position.x, y: selectedLocation.position.y))
                            path.addLine(to: CGPoint(x: selectedLocation.position.x, y: layout.plotBottom))
                        }
                        .stroke(Color(weightTrendChartHex: 0xA19C92), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))

                        Text("\(selectedLocation.point.selectedLabel) · \(selectedLocation.point.weight, specifier: "%.1f")g")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .frame(height: 22)
                            .background(ink, in: Capsule())
                            .position(
                                x: min(max(selectedLocation.position.x - 21, 48), geometry.size.width - 48),
                                y: max(11, selectedLocation.position.y - 26)
                            )
                            .accessibilityIdentifier("weightTrend.chart.selection")
                    }

                    ForEach(locations, id: \.point.id) { location in
                        Button {
                            selectedPointID = location.point.id
                        } label: {
                            Circle()
                                .fill(.clear)
                                .frame(width: 44, height: 44)
                                .overlay {
                                    if location.point.id == selectedPointID {
                                        Circle()
                                            .fill(CreatureDetailStyle.amber)
                                            .frame(width: 8, height: 8)
                                            .overlay(Circle().stroke(ink, lineWidth: 1.5))
                                    } else if location.point.id == last.point.id {
                                        Circle()
                                            .fill(ink)
                                            .frame(width: 8, height: 8)
                                    }
                                }
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .position(location.position)
                        .accessibilityLabel("\(location.point.selectedLabel), \(location.point.weight, specifier: "%.1f")g")
                        .accessibilityValue(location.point.id == selectedPointID ? "선택됨" : "선택 안 됨")
                        .accessibilityIdentifier("weightTrend.chart.point.\(location.point.id)")
                    }

                    HStack(spacing: 0) {
                        ForEach(Array(snapshot.axisLabels.enumerated()), id: \.offset) { index, label in
                            if index > 0 { Spacer(minLength: 0) }
                            Text(label)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(tertiary)
                        }
                    }
                    .frame(minHeight: 14)
                    .offset(y: 160)
                    .accessibilityIdentifier("weightTrend.chart.axis")
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("weightTrend.chart")
    }

    private func horizontalRule(at y: CGFloat, from start: CGFloat, to end: CGFloat, color: Color, dash: [CGFloat]) -> some View {
        Path { path in
            path.move(to: CGPoint(x: start, y: y))
            path.addLine(to: CGPoint(x: end, y: y))
        }
        .stroke(color, style: StrokeStyle(lineWidth: 1, dash: dash))
        .accessibilityHidden(true)
    }

    private func linePath(positions: [CGPoint]) -> Path {
        Path { path in
            guard let first = positions.first else { return }
            path.move(to: first)
            positions.dropFirst().forEach { path.addLine(to: $0) }
        }
    }

    private func areaPath(positions: [CGPoint], bottom: CGFloat) -> Path {
        Path { path in
            guard let first = positions.first, let last = positions.last else { return }
            path.move(to: CGPoint(x: first.x, y: bottom))
            path.addLine(to: first)
            positions.dropFirst().forEach { path.addLine(to: $0) }
            path.addLine(to: CGPoint(x: last.x, y: bottom))
            path.closeSubpath()
        }
    }
}

/// Figma 그래프 좌표: 최댓값은 y 20, 최솟값은 y 128, 채움 영역은 y 140까지.
private struct WeightTrendChartLayout {
    let snapshot: WeightTrendSnapshot
    let size: CGSize

    var plotLeft: CGFloat { 4 }
    var plotRight: CGFloat { size.width - 4 }
    var plotBottom: CGFloat { 140 }

    // Figma의 6개월 곡선. 5월, 9월, 10월만 체중 값이 있어 그 사이는 모양만 옮겼다.
    private static let visualCurve: [(x: CGFloat, y: CGFloat)] = [
        (0, 128), (0.1987, 106), (0.404, 86), (0.6093, 62), (0.8147, 40), (1, 20)
    ]

    var locations: [WeightTrendChartLocation] {
        guard !snapshot.points.isEmpty else { return [] }
        let valueRange = max(snapshot.maximumWeight - snapshot.minimumWeight, 1)

        return snapshot.points.enumerated().map { index, point in
            let fraction = snapshot.points.count == 1 ? 0.5 : CGFloat(index) / CGFloat(snapshot.points.count - 1)
            let xFraction = CGFloat(point.xFraction ?? Double(fraction))
            // 6개월 곡선에서는 점이 선 위에 놓이도록 곡선의 높이를 쓴다.
            let curveY = snapshot.period == .oneMonth ? nil : Self.visualCurve.first { $0.x == xFraction }?.y
            return WeightTrendChartLocation(
                point: point,
                position: CGPoint(
                    x: plotLeft + xFraction * (plotRight - plotLeft),
                    y: curveY ?? 128 - CGFloat((point.weight - snapshot.minimumWeight) / valueRange) * 108
                )
            )
        }
    }

    var linePositions: [CGPoint] {
        guard snapshot.period != .oneMonth else { return locations.map(\.position) }
        return Self.visualCurve.map { CGPoint(x: plotLeft + $0.x * (plotRight - plotLeft), y: $0.y) }
    }
}

private struct WeightTrendChartLocation {
    let point: WeightTrendPoint
    let position: CGPoint
}

private extension Color {
    init(weightTrendChartHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}
