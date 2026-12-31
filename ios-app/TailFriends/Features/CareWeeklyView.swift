import SwiftUI

struct CareWeeklyView: View {
    let onTodayTap: () -> Void
    let onCalendarTap: () -> Void

    @State private var selectedDate = 20

    private let days = CareWeeklyDay.week

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                FigmaBackground()

                ScrollView(showsIndicators: false) {
                    content
                        .frame(width: 342)
                        .padding(.top, 62)
                        .padding(.bottom, 96)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            CareTopControls(
                isWeekSelected: true,
                todayIdentifier: "careWeekly.period.today",
                weekIdentifier: "careWeekly.period.week",
                calendarIdentifier: "careWeekly.calendar",
                onToday: onTodayTap,
                onCalendar: onCalendarTap
            )

            // Figma 줄 높이 26에 맞춘 간격.
            Text("이번 주 욱이는\n잘 지냈어요")
                .font(.custom("Jua", size: 19))
                .tracking(-0.4)
                .lineSpacing(7)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(height: 52)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("careWeekly.headline")

            Text("10월 14일 – 10월 20일")
                .font(.custom("Jua", size: 11))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(height: 14)
                .accessibilityIdentifier("careWeekly.dateRange")

            weeklyCalendar

            HStack(spacing: 8) {
                summaryCard(title: "급여", value: "3", unit: "회", identifier: "feeding")
                summaryCard(title: "체중", value: "+1.4", unit: "g", identifier: "weight")
                summaryCard(title: "탈피", value: "0", unit: "회", identifier: "shedding")
            }

            sheddingNotice
        }
    }

    private var weeklyCalendar: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 0) {
                rowLabels
                ForEach(days, content: dayColumn)
            }

            HStack {
                Text("기록한 날 4일 / 7일")
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .accessibilityIdentifier("careWeekly.recordedDays")
                Spacer(minLength: 6)
                Text("탈피 예정 · 10월 29일")
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("careWeekly.nextShedding")
            }
            .font(.custom("Jua", size: 11))
            .frame(height: 15)
        }
        .padding(19)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("careWeekly.calendarGrid")
    }

    private var rowLabels: some View {
        VStack(alignment: .leading, spacing: 2) {
            Color.clear.frame(width: 48, height: 36)
            ForEach(["급여", "체중", "탈피"], id: \.self) { title in
                Text(title).frame(height: 30)
            }
        }
        .font(.custom("Jua", size: 11))
        .foregroundStyle(CreatureDetailStyle.tertiary)
        .accessibilityHidden(true)
    }

    private func dayColumn(_ day: CareWeeklyDay) -> some View {
        let isSelected = selectedDate == day.date

        return Button {
            selectedDate = day.date
        } label: {
            VStack(spacing: 2) {
                VStack(spacing: 1) {
                    Text(day.weekday)
                        .font(.custom("Jua", size: 10))
                        .frame(height: 14)
                    Text(verbatim: "\(day.date)")
                        .font(.custom("Jua", size: 12))
                        .frame(height: 16)
                }
                .foregroundStyle(isSelected ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
                .frame(width: 36, height: 36)

                careDot(day.hasFeeding)
                careDot(day.hasWeight)
                careDot(false)
            }
            .background(alignment: .topLeading) {
                if isSelected { selectedColumn.offset(y: -4) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day.weekday)요일 \(day.date)일")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("careWeekly.day.\(day.date)")
    }

    private var selectedColumn: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(LinearGradient(
                colors: [.white.opacity(0.95), .white.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .overlay {
                RoundedRectangle(cornerRadius: 14).strokeBorder(CreatureDetailStyle.line.opacity(0.9), lineWidth: 1)
            }
            .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(0.1), radius: 4, y: 2)
            .frame(width: 34, height: 138)
    }

    private func careDot(_ isRecorded: Bool) -> some View {
        Circle()
            .fill(isRecorded ? CreatureDetailStyle.ink : Color(red: 211 / 255, green: 204 / 255, blue: 190 / 255).opacity(0.55))
            .frame(width: isRecorded ? 12 : 6, height: isRecorded ? 12 : 6)
            .shadow(color: .black.opacity(isRecorded ? 0.15 : 0), radius: 1, y: 1)
            .frame(width: 36, height: 30)
            .accessibilityHidden(true)
    }

    private func summaryCard(title: String, value: String, unit: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(height: 14)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.custom("Jua", size: 16))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                Text(unit)
                    .font(.custom("Jua", size: 12))
                    .foregroundStyle(CreatureDetailStyle.secondary)
            }
            .frame(height: 22)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("careWeekly.summary.\(identifier)")
    }

    private var sheddingNotice: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("다음 주쯤 탈피가 예상돼요")
                .font(.custom("Jua", size: 13))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .frame(height: 19)
            Text("습식 은신처를 준비하고 습도를 60%로 맞춰 주세요")
                .font(.custom("Jua", size: 11))
                .foregroundStyle(Color(red: 215 / 255, green: 230 / 255, blue: 220 / 255))
                .frame(height: 14)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CreatureDetailStyle.green, in: CreatureDetailStyle.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("careWeekly.sheddingNotice")
    }
}

private struct CareWeeklyDay: Identifiable {
    let weekday: String
    let date: Int
    let hasFeeding: Bool
    let hasWeight: Bool

    var id: Int { date }

    static let week = [
        CareWeeklyDay(weekday: "수", date: 14, hasFeeding: true, hasWeight: false),
        CareWeeklyDay(weekday: "목", date: 15, hasFeeding: false, hasWeight: true),
        CareWeeklyDay(weekday: "금", date: 16, hasFeeding: true, hasWeight: false),
        CareWeeklyDay(weekday: "토", date: 17, hasFeeding: false, hasWeight: false),
        CareWeeklyDay(weekday: "일", date: 18, hasFeeding: false, hasWeight: false),
        CareWeeklyDay(weekday: "월", date: 19, hasFeeding: false, hasWeight: false),
        CareWeeklyDay(weekday: "화", date: 20, hasFeeding: true, hasWeight: true)
    ]
}
