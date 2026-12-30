import SwiftUI

struct WeightTrendChartView: View {
    let snapshot: WeightTrendSnapshot
    @Binding var selectedPointID: String

    private let ink = Color(weightTrendChartHex: 0x2B2A26)
    private let secondary = Color(weightTrendChartHex: 0x6B675E)
    private let rule = Color(weightTrendChartHex: 0xB8B3A9)

    var body: some View {
        GeometryReader { geometry in
            let layout = WeightTrendChartLayout(snapshot: snapshot, size: geometry.size)
            let locations = layout.locations
            let linePositions = layout.linePositions
            let selectedLocation = locations.first { $0.point.id == selectedPointID }

            ZStack(alignment: .topLeading) {
                horizontalRule(at: layout.topRuleY, width: geometry.size.width)
                horizontalRule(at: layout.bottomRuleY, width: geometry.size.width)

                if let first = locations.first, let last = locations.last, !linePositions.isEmpty {
                    areaPath(positions: linePositions, bottom: layout.plotBottom)
                        .fill(
                            LinearGradient(
                                colors: [ink.opacity(0.10), ink.opacity(0.025)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    linePath(positions: linePositions)
                        .stroke(ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                    Text("최대 \(snapshot.maximumWeight, specifier: "%.1f")g")
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(secondary)
                        .position(x: 36, y: 8)
                        .accessibilityIdentifier("weightTrend.chart.maximum")

                    Text("최소 \(snapshot.minimumWeight, specifier: "%.1f")g")
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(secondary)
                        .position(x: 36, y: layout.plotBottom - 4)
                        .accessibilityIdentifier("weightTrend.chart.minimum")

                    if let selectedLocation {
                        Path { path in
                            path.move(to: CGPoint(x: selectedLocation.position.x, y: layout.topRuleY))
                            path.addLine(to: CGPoint(x: selectedLocation.position.x, y: layout.plotBottom))
                        }
                        .stroke(rule, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

                        Text("\(selectedLocation.point.selectedLabel) · \(selectedLocation.point.weight, specifier: "%.1f")g")
                            .font(.custom("Jua", size: 10, relativeTo: .caption))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .frame(height: 21)
                            .background(ink, in: Capsule())
                            .position(
                                x: min(max(selectedLocation.position.x - 28, 54), geometry.size.width - 54),
                                y: max(11, selectedLocation.position.y - 17)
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
                                            .fill(Color(weightTrendChartHex: 0xF4ECDD))
                                            .frame(width: 9, height: 9)
                                            .overlay(Circle().stroke(ink, lineWidth: 1))
                                    } else if location.point.id == last.point.id {
                                        Circle()
                                            .fill(ink)
                                            .frame(width: 7, height: 7)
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
                        ForEach(Array(snapshot.axisLabels.enumerated()), id: \.offset) { _, label in
                            Text(label)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(secondary)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(width: max(0, layout.plotRight - layout.plotLeft), height: 18)
                    .position(x: geometry.size.width / 2, y: geometry.size.height - 8)
                    .accessibilityIdentifier("weightTrend.chart.axis")
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("weightTrend.chart")
    }

    private func horizontalRule(at y: CGFloat, width: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 18, y: y))
            path.addLine(to: CGPoint(x: width - 18, y: y))
        }
        .stroke(rule.opacity(0.72), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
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

private struct WeightTrendChartLayout {
    let snapshot: WeightTrendSnapshot
    let size: CGSize

    var plotLeft: CGFloat { 22 }
    var plotRight: CGFloat { size.width - 22 }
    var topRuleY: CGFloat { 18 }
    var plotBottom: CGFloat { size.height - 28 }
    var bottomRuleY: CGFloat { plotBottom }

    var locations: [WeightTrendChartLocation] {
        guard !snapshot.points.isEmpty else { return [] }
        let valueRange = max(snapshot.maximumWeight - snapshot.minimumWeight, 1)
        let minimum = snapshot.minimumWeight - valueRange * 0.06
        let maximum = snapshot.maximumWeight + valueRange * 0.06
        let horizontalDistance = plotRight - plotLeft

        return snapshot.points.enumerated().map { index, point in
            let fraction = snapshot.points.count == 1 ? 0.5 : CGFloat(index) / CGFloat(snapshot.points.count - 1)
            let xFraction = CGFloat(point.xFraction ?? Double(fraction))
            let normalizedWeight = (point.weight - minimum) / max(maximum - minimum, 1)
            let y = plotBottom - CGFloat(normalizedWeight) * (plotBottom - topRuleY)
            return WeightTrendChartLocation(
                point: point,
                position: CGPoint(x: plotLeft + xFraction * horizontalDistance, y: y)
            )
        }
    }

    var linePositions: [CGPoint] {
        guard snapshot.period != .oneMonth else { return locations.map(\.position) }

        // Figma shows a continuous six-month trend, but only May, Sep, and Oct
        // have supplied weights. These intermediate coordinates are visual-only.
        let visualCurve: [(x: CGFloat, rise: CGFloat)] = [
            (0, 0.05), (0.2, 0.21), (0.4, 0.38), (0.6, 0.55), (0.8, 0.71), (1, 0.95)
        ]
        let plotHeight = plotBottom - topRuleY
        let horizontalDistance = plotRight - plotLeft
        return visualCurve.map { coordinate in
            CGPoint(
                x: plotLeft + coordinate.x * horizontalDistance,
                y: plotBottom - coordinate.rise * plotHeight
            )
        }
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
