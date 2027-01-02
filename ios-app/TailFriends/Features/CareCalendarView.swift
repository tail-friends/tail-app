import SwiftUI

struct CareCalendarView: View {
    let onBack: () -> Void

    @State private var displayedMonth: Date
    @State private var selectedDate: Date

    private let locale = Locale(identifier: "ko_KR")

    init(onBack: @escaping () -> Void) {
        self.onBack = onBack
        let referenceDate = CareCalendarRecord.sampleDate
        _selectedDate = State(initialValue: referenceDate)
        _displayedMonth = State(initialValue: Self.calendar.dateInterval(of: .month, for: referenceDate)!.start)
    }

    fileprivate static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ko_KR")
        calendar.firstWeekday = 1
        return calendar
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = Self.calendar
        formatter.timeZone = Self.calendar.timeZone
        formatter.dateFormat = "yyyy년 M월"
        return formatter.string(from: displayedMonth)
    }

    private var selectedDateTitle: String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = Self.calendar
        formatter.timeZone = Self.calendar.timeZone
        formatter.dateFormat = "M월 d일 EEEE"
        return formatter.string(from: selectedDate)
    }

    private var monthDays: [Int?] {
        guard
            let monthInterval = Self.calendar.dateInterval(of: .month, for: displayedMonth),
            let dayRange = Self.calendar.range(of: .day, in: .month, for: displayedMonth)
        else {
            return []
        }

        let leadingDays = Self.calendar.component(.weekday, from: monthInterval.start) - 1
        return Array(repeating: nil, count: leadingDays) + dayRange.map(Optional.some)
    }

    private var recordsForSelectedDate: [CareCalendarRecord] {
        CareCalendarRecord.samples.filter {
            Self.calendar.isDate($0.date, inSameDayAs: selectedDate)
        }
    }

    /// 달력을 주 단위로 나누고 마지막 주의 빈 칸을 채운다.
    private var weeks: [[Int?]] {
        let days = monthDays
        return stride(from: 0, to: days.count, by: 7).map { start in
            let week = Array(days[start..<min(start + 7, days.count)])
            return week + Array(repeating: nil, count: 7 - week.count)
        }
    }

    /// 예시 기록이 있는 달은 Figma의 오늘(10월 20일)을, 다른 달은 실제 오늘을 기준으로 삼는다.
    private var today: Date {
        Self.calendar.isDate(displayedMonth, equalTo: CareCalendarRecord.sampleDate, toGranularity: .month)
            ? CareCalendarRecord.sampleDate
            : Self.calendar.startOfDay(for: Date())
    }

    var body: some View {
        FigmaScreen(title: "", idPrefix: "careCalendar", onBack: onBack) {
            monthControls
            Spacer(minLength: 0)
            todayButton
        } content: {
            monthCard

            HStack(spacing: 12) {
                ForEach(CareCalendarCategory.allCases) { category in
                    CareLegendItem(title: category.title, color: category.color, isOutlined: category == .planned)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("careCalendar.legend")

            Text(selectedDateTitle)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .accessibilityIdentifier("careCalendar.selectedDate")

            recordList
        } bottom: {}
    }

    private var monthControls: some View {
        HStack(spacing: 6) {
            monthButton("care_calendar_previous", label: "이전 달", identifier: "careCalendar.month.previous", offset: -1)

            Text(monthTitle)
                .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .fixedSize()
                .accessibilityIdentifier("careCalendar.month")

            monthButton("my_profile_chevron", label: "다음 달", identifier: "careCalendar.month.next", offset: 1)
        }
    }

    private func monthButton(_ asset: String, label: String, identifier: String, offset: Int) -> some View {
        Button { changeMonth(by: offset) } label: {
            Image(asset)
                .frame(width: 14, height: 14)
                .contentShape(Rectangle().inset(by: -15))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private var todayButton: some View {
        Button(action: selectToday) {
            Text("오늘")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                .contentShape(Rectangle().inset(by: -6))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("careCalendar.today")
    }

    private var monthCard: some View {
        VStack(spacing: 4) {
            HStack(spacing: 0) {
                ForEach(["일", "월", "화", "수", "목", "금", "토"], id: \.self) { weekday in
                    Text(weekday)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .frame(maxWidth: .infinity, minHeight: 14)
                }
            }
            .padding(.bottom, 6)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("일요일부터 토요일까지")

            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(week.enumerated()), id: \.offset) { _, day in
                        if let day {
                            dayButton(day)
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity)
                                .frame(height: 26)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 17)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("careCalendar.monthCard")
    }

    private func dayButton(_ day: Int) -> some View {
        let date = dateInDisplayedMonth(day)
        let isSelected = Self.calendar.isDate(date, inSameDayAs: selectedDate)
        let isFuture = date > today
        let markers = CareCalendarRecord.categories(for: date)

        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 3) {
                Text(verbatim: "\(day)")
                    .font(.custom("Jua", size: isFuture ? 11 : 13, relativeTo: .caption))
                    .tracking(isFuture ? 0 : -0.1)
                    .foregroundStyle(isFuture ? CreatureDetailStyle.tertiary : CreatureDetailStyle.ink)
                    .frame(minHeight: isFuture ? 14 : 19)

                HStack(spacing: 2) {
                    ForEach(markers, id: \.self) { category in
                        Circle()
                            .strokeBorder(category.color, lineWidth: category == .planned ? 1 : 2)
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .padding(.vertical, isSelected ? 7 : 6)
            .frame(maxWidth: .infinity)
            .background {
                if isSelected { Color.clear.figmaSelectedSurface(in: RoundedRectangle(cornerRadius: 12)) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day)일")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("careCalendar.day.\(day)")
    }

    @ViewBuilder
    private var recordList: some View {
        if recordsForSelectedDate.isEmpty {
            Text("등록된 기록이 없어요")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(maxWidth: .infinity, minHeight: 62)
                .accessibilityIdentifier("careCalendar.emptyRecords")
        } else {
            VStack(spacing: 0) {
                ForEach(recordsForSelectedDate) { record in
                    if record.id != recordsForSelectedDate.first?.id {
                        CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                    }
                    CreatureRecordRow(
                        asset: record.assetName,
                        title: record.title,
                        detail: record.detail,
                        time: record.time,
                        titleIdentifier: "careCalendar.record.\(record.id).title",
                        detailIdentifier: "careCalendar.record.\(record.id).detail"
                    )
                }
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 5)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("careCalendar.records")
        }
    }

    private func dateInDisplayedMonth(_ day: Int) -> Date {
        Self.calendar.date(byAdding: .day, value: day - 1, to: displayedMonth) ?? displayedMonth
    }

    private func changeMonth(by offset: Int) {
        guard let updatedMonth = Self.calendar.date(byAdding: .month, value: offset, to: displayedMonth),
              let monthInterval = Self.calendar.dateInterval(of: .month, for: updatedMonth),
              let dayRange = Self.calendar.range(of: .day, in: .month, for: updatedMonth)
        else {
            return
        }

        let selectedDay = Self.calendar.component(.day, from: selectedDate)
        displayedMonth = monthInterval.start
        selectedDate = dateInDisplayedMonth(min(selectedDay, dayRange.count))
    }

    private func selectToday() {
        let today = Self.calendar.startOfDay(for: Date())
        displayedMonth = Self.calendar.dateInterval(of: .month, for: today)?.start ?? today
        selectedDate = today
    }
}

private enum CareCalendarCategory: String, CaseIterable, Hashable, Identifiable {
    case feeding
    case weight
    case shedding
    case planned

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feeding: "급여"
        case .weight: "체중"
        case .shedding: "탈피"
        case .planned: "예정"
        }
    }

    var color: Color {
        switch self {
        case .feeding: CreatureDetailStyle.ink
        case .weight: CareRecordStyle.weight
        case .shedding: CreatureDetailStyle.green
        case .planned: CreatureDetailStyle.green
        }
    }
}

private struct CareCalendarRecord: Identifiable {
    let id: String
    let date: Date
    let category: CareCalendarCategory
    let title: String
    let detail: String
    let time: String
    let assetName: String

    static let sampleDate = CareCalendarView.calendar.date(from: DateComponents(year: 2026, month: 10, day: 20))!

    static let samples: [CareCalendarRecord] = {
        let date = sampleDate
        return [
            CareCalendarRecord(
                id: "weight",
                date: date,
                category: .weight,
                title: "체중",
                detail: "53.4g · +1.4g",
                time: "09:12",
                assetName: "icon/weight"
            ),
            CareCalendarRecord(
                id: "feeding",
                date: date,
                category: .feeding,
                title: "급여",
                detail: "귀뚜라미 5마리 · 칼슘",
                time: "09:05",
                assetName: "icon/feed"
            )
        ]
    }()

    static func categories(for date: Date) -> [CareCalendarCategory] {
        let calendar = CareCalendarView.calendar
        guard calendar.component(.year, from: date) == 2026,
              calendar.component(.month, from: date) == 10
        else {
            return []
        }

        let sample: [Int: [CareCalendarCategory]] = [
            3: [.feeding],
            6: [.feeding, .weight],
            8: [.shedding, .feeding],
            10: [.feeding],
            13: [.weight],
            14: [.feeding],
            17: [.feeding],
            20: [.feeding, .weight],
            22: [.planned]
        ]
        return sample[calendar.component(.day, from: date)] ?? []
    }
}
