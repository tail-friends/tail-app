import SwiftUI

/// `figmaBottomSheet` 안에 놓는 급여 주기 설정(Figma 05-5).
struct FeedingCycleSettingsView: View {
    let onClose: () -> Void
    let onSave: () -> Void
    let isTimePickerPresented: Bool
    let onReminderTimeTap: () -> Void
    @Binding var reminderTime: Date

    @State private var cycleDays = 4

    var body: some View {
        FigmaSheetHeader(
            title: "급여 주기", subtitle: "주기에 맞춰 급여 알림을 보내드려요", idPrefix: "cycleSettings", onClose: onClose
        )

        FigmaWheel(
            identifier: "cycleSettings.wheel",
            label: "급여 주기",
            optionPrefix: "cycleSettings.day",
            selection: $cycleDays,
            values: Array(1...21),
            rowHeight: 39,
            reach: 3
        ) { "\($0)일마다" }
        .frame(width: 180)

        VStack(spacing: 0) {
            Button(action: onReminderTimeTap) {
                HStack(spacing: 4) {
                    rowText("알림 시간", color: CreatureDetailStyle.secondary)
                    Spacer()
                    rowText(reminderTimeLabel, color: CreatureDetailStyle.ink)
                    Image("creature_detail_manage_chevron").accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle().inset(by: -1))
            }
            .buttonStyle(.plain)
            .accessibilityValue(isTimePickerPresented ? "시간 선택 열림" : "시간 선택 닫힘")
            .accessibilityIdentifier("cycleSettings.reminderTime")

            CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)

            HStack {
                rowText("다음 급여", color: CreatureDetailStyle.secondary)
                Spacer()
                rowText(nextFeedingLabel, color: CreatureDetailStyle.ink)
                    .accessibilityIdentifier("cycleSettings.nextFeeding")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .padding(1)
        .figmaGlass(in: CreatureDetailStyle.card, isOnWhite: true)

        FigmaPrimaryButton(title: "저장", identifier: "cycleSettings.save", action: onSave)
    }

    private func rowText(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(color)
            .frame(minHeight: 19)
    }

    private var nextFeedingLabel: String {
        let base = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 10, day: 20)) ?? .now
        let date = Calendar(identifier: .gregorian).date(byAdding: .day, value: cycleDays, to: base) ?? base
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "ko_KR"); formatter.calendar = Calendar(identifier: .gregorian); formatter.dateFormat = "M월 d일 (E)"
        return formatter.string(from: date)
    }

    private var reminderTimeLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: reminderTime)
    }
}
