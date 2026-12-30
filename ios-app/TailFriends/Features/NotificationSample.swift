import Foundation

struct NotificationSample: Identifiable {
    let id: String
    let iconName: String
    let title: String
    let subtitle: String
    let timestamp: String
    let isUnread: Bool

    func accessibilityLabel(isRead: Bool) -> String {
        "\(title), \(subtitle), \(timestamp), \(isRead ? "읽음" : "읽지 않음")"
    }

    static let today = [
        NotificationSample(
            id: "feeding",
            iconName: "notification_feed",
            title: "욱이 급여할 시간이에요",
            subtitle: "마지막 급여 후 4일이 지났어요",
            timestamp: "오전 9:00",
            isUnread: true
        ),
        NotificationSample(
            id: "shedding",
            iconName: "notification_shed",
            title: "치토 탈피 예정일이 다가와요",
            subtitle: "습도를 평소보다 높여 주세요",
            timestamp: "오전 8:30",
            isUnread: true
        ),
        NotificationSample(
            id: "weight",
            iconName: "notification_weight",
            title: "레오 체중을 재 볼까요?",
            subtitle: "마지막 측정 후 7일 지났어요",
            timestamp: "오전 8:00",
            isUnread: false
        )
    ]

    static let thisWeek = [
        NotificationSample(
            id: "growth",
            iconName: "notification_egg",
            title: "욱이 캐릭터가 한 단계 자랐어요",
            subtitle: "기록 30회 달성",
            timestamp: "10월 18일",
            isUnread: false
        ),
        NotificationSample(
            id: "saved-feeding",
            iconName: "notification_feed",
            title: "루비 급여 기록이 저장됐어요",
            subtitle: "냉동 마우스 1마리",
            timestamp: "10월 17일",
            isUnread: false
        )
    ]
}
