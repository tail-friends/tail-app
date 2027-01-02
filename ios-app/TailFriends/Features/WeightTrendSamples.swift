import Foundation

enum WeightTrendPeriod: String, CaseIterable, Identifiable {
    case oneMonth
    case sixMonths
    case oneYear
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .oneMonth: "1M"
        case .sixMonths: "6M"
        case .oneYear: "1Y"
        case .all: "전체"
        }
    }

    var durationTitle: String {
        switch self {
        case .oneMonth: "1개월"
        case .sixMonths: "6개월"
        case .oneYear: "1년"
        case .all: "전체 기간"
        }
    }
}

struct WeightTrendPoint: Identifiable, Equatable {
    let id: String
    let axisLabel: String
    let selectedLabel: String
    let weight: Double
    let xFraction: Double?

    init(
        id: String,
        axisLabel: String,
        selectedLabel: String,
        weight: Double,
        xFraction: Double? = nil
    ) {
        self.id = id
        self.axisLabel = axisLabel
        self.selectedLabel = selectedLabel
        self.weight = weight
        self.xFraction = xFraction
    }

    var formattedWeight: String {
        String(format: "%.1f", weight)
    }
}

struct WeightTrendRecord: Identifiable, Equatable {
    let id: String
    let dateLabel: String
    let weight: Double
    let change: Double

    var formattedWeight: String {
        String(format: "%.1fg", weight)
    }

    var formattedChange: String {
        String(format: "%+.1f", change)
    }
}

struct WeightTrendSnapshot: Equatable {
    let period: WeightTrendPeriod
    let axisLabels: [String]
    let points: [WeightTrendPoint]
    let records: [WeightTrendRecord]
    let selectedPointID: String

    var latestWeight: Double {
        points.last?.weight ?? 0
    }

    var change: Double {
        guard let first = points.first, let last = points.last else { return 0 }
        return last.weight - first.weight
    }

    var minimumWeight: Double {
        points.map(\.weight).min() ?? 0
    }

    var maximumWeight: Double {
        points.map(\.weight).max() ?? 0
    }

    var selectedPoint: WeightTrendPoint? {
        points.first { $0.id == selectedPointID }
    }

    var summary: String {
        if period == .sixMonths {
            return "6개월 동안 +12.4g · 건강한 증가 범위예요"
        }

        if period == .oneMonth {
            let formattedChange = String(format: "%+.1f", change)
            return "1개월 동안 \(formattedChange)g 변화"
        }

        return "기록된 6개월 · +12.4g 변화"
    }
}

enum WeightTrendSamples {
    static let defaultPeriod: WeightTrendPeriod = .sixMonths

    static func snapshot(for period: WeightTrendPeriod) -> WeightTrendSnapshot {
        switch period {
        case .oneMonth:
            WeightTrendSnapshot(
                period: period,
                axisLabels: ["9월", "10월"],
                points: [
                    .init(id: "month-0929", axisLabel: "9월", selectedLabel: "9월 29일", weight: 50.1),
                    .init(id: "month-1006", axisLabel: "", selectedLabel: "10월 6일", weight: 51.0),
                    .init(id: "month-1013", axisLabel: "", selectedLabel: "10월 13일", weight: 52.0),
                    .init(id: "month-1020", axisLabel: "10월", selectedLabel: "10월 20일", weight: 53.4)
                ],
                records: [
                    .init(id: "month-record-1020", dateLabel: "10월 20일", weight: 53.4, change: 1.4),
                    .init(id: "month-record-1013", dateLabel: "10월 13일", weight: 52.0, change: 1.0),
                    .init(id: "month-record-1006", dateLabel: "10월 6일", weight: 51.0, change: 0.9),
                    .init(id: "month-record-0929", dateLabel: "9월 29일", weight: 50.1, change: 0.6)
                ],
                selectedPointID: "month-1013"
            )
        case .sixMonths:
            WeightTrendSnapshot(
                period: period,
                axisLabels: ["5월", "6월", "7월", "8월", "9월", "10월"],
                points: [
                    .init(id: "six-0520", axisLabel: "5월", selectedLabel: "5월", weight: 41.0, xFraction: 0),
                    .init(id: "six-0929", axisLabel: "9월", selectedLabel: "9월", weight: 50.1, xFraction: 0.8147),
                    .init(id: "six-1020", axisLabel: "10월", selectedLabel: "10월", weight: 53.4, xFraction: 1)
                ],
                records: [
                    .init(id: "six-record-1020", dateLabel: "10월 20일", weight: 53.4, change: 1.4),
                    .init(id: "six-record-1013", dateLabel: "10월 13일", weight: 52.0, change: 1.0),
                    .init(id: "six-record-1006", dateLabel: "10월 6일", weight: 51.0, change: 0.9),
                    .init(id: "six-record-0929", dateLabel: "9월 29일", weight: 50.1, change: 0.6)
                ],
                selectedPointID: "six-0929"
            )
        case .oneYear:
            WeightTrendSnapshot(
                period: period,
                axisLabels: ["5월", "6월", "7월", "8월", "9월", "10월"],
                points: sixMonthPoints,
                records: sixMonthRecords,
                selectedPointID: "six-0929"
            )
        case .all:
            WeightTrendSnapshot(
                period: period,
                axisLabels: ["5월", "6월", "7월", "8월", "9월", "10월"],
                points: sixMonthPoints,
                records: sixMonthRecords,
                selectedPointID: "six-0929"
            )
        }
    }

    private static let sixMonthPoints = [
        WeightTrendPoint(id: "six-0520", axisLabel: "5월", selectedLabel: "5월", weight: 41.0, xFraction: 0),
        WeightTrendPoint(id: "six-0929", axisLabel: "9월", selectedLabel: "9월", weight: 50.1, xFraction: 0.8147),
        WeightTrendPoint(id: "six-1020", axisLabel: "10월", selectedLabel: "10월", weight: 53.4, xFraction: 1)
    ]

    private static let sixMonthRecords = [
        WeightTrendRecord(id: "six-record-1020", dateLabel: "10월 20일", weight: 53.4, change: 1.4),
        WeightTrendRecord(id: "six-record-1013", dateLabel: "10월 13일", weight: 52.0, change: 1.0),
        WeightTrendRecord(id: "six-record-1006", dateLabel: "10월 6일", weight: 51.0, change: 0.9),
        WeightTrendRecord(id: "six-record-0929", dateLabel: "9월 29일", weight: 50.1, change: 0.6)
    ]
}
