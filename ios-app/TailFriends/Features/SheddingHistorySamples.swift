import Foundation

struct SheddingHistoryEntry: Identifiable {
    let id: String
    let date: String
    let note: String?
    let status: Status

    enum Status: Equatable {
        case complete
        case partial

        var title: String {
            switch self {
            case .complete: "완전 탈피"
            case .partial: "부분 탈피"
            }
        }
    }
}

enum SheddingHistorySamples {
    static let averageCycle = "21일"
    static let nextEstimate = "10월 29일"
    static let yearlyCount = "9회"
    static let cycleDays = 12
    static let cycleLength = 21

    static let entries = [
        SheddingHistoryEntry(id: "october-08", date: "10월 8일", note: "발가락 확인 완료", status: .complete),
        SheddingHistoryEntry(id: "september-17", date: "9월 17일", note: "꼬리 끝 허물 제거", status: .partial),
        SheddingHistoryEntry(id: "august-26", date: "8월 26일", note: nil, status: .complete),
        SheddingHistoryEntry(id: "august-04", date: "8월 4일", note: nil, status: .complete)
    ]
}
