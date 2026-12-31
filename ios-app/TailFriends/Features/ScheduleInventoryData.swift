import SwiftUI

enum ScheduleInventoryTab: String, CaseIterable, Identifiable {
    case recurring = "반복 일정"
    case foodInventory = "먹이 재고"

    var id: String { rawValue }
}

enum ScheduleInventoryTrailingStyle {
    case warningBadge
    case successBadge
    case warningText
    case regularText
}

struct ScheduleInventoryRowData: Identifiable {
    let id: String
    let title: String
    let detail: String
    let trailingText: String
    let trailingStyle: ScheduleInventoryTrailingStyle
}

enum ScheduleInventoryExamples {
    static let schedules = [
        ScheduleInventoryRowData(
            id: "calciumDusting",
            title: "칼슘 더스팅",
            detail: "욱이 · 하루 · 매주 월·목",
            trailingText: "오늘",
            trailingStyle: .warningBadge
        ),
        ScheduleInventoryRowData(
            id: "multivitamin",
            title: "멀티비타민",
            detail: "욱이 · 매주 토",
            trailingText: "D-4",
            trailingStyle: .successBadge
        ),
        ScheduleInventoryRowData(
            id: "uvbLamp",
            title: "UVB 램프 교체",
            detail: "치토 · 180일마다",
            trailingText: "D-42",
            trailingStyle: .successBadge
        ),
        ScheduleInventoryRowData(
            id: "substrate",
            title: "바닥재 전체 교체",
            detail: "공통 · 30일마다",
            trailingText: "D-9",
            trailingStyle: .successBadge
        )
    ]

    static let inventory = [
        ScheduleInventoryRowData(
            id: "crickets",
            title: "귀뚜라미",
            detail: "기준 수량 30마리 아래예요",
            trailingText: "20마리 남음",
            trailingStyle: .warningText
        ),
        ScheduleInventoryRowData(
            id: "mealworms",
            title: "밀웜",
            detail: "급여 기록 때 자동 차감",
            trailingText: "140마리",
            trailingStyle: .regularText
        ),
        ScheduleInventoryRowData(
            id: "frozenMouse",
            title: "냉동 마우스 (S)",
            detail: "급여 기록 때 자동 차감",
            trailingText: "6마리",
            trailingStyle: .regularText
        )
    ]
}
