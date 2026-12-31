import SwiftUI

struct CSVExportPreviewHost: View {
    @State private var showsExportSheet = true

    var body: some View {
        DataPhotosSettingsView()
            .figmaBottomSheet(isPresented: $showsExportSheet, isGlass: true) {
                CSVExportSheetView { showsExportSheet = false }
            }
            .preferredColorScheme(.light)
    }
}

private struct CSVExportSheetView: View {
    private enum DateTarget: String, Identifiable, Equatable {
        case start
        case end

        var id: String { rawValue }

        var title: String {
            switch self {
            case .start: "시작 날짜"
            case .end: "종료 날짜"
            }
        }
    }

    private enum PeriodPreset: String, CaseIterable, Identifiable, Equatable {
        case recentMonth = "최근 1개월"
        case threeMonths = "3개월"
        case year = "올해"
        case custom = "직접 선택"

        var id: String { rawValue }
    }

    @State private var selectedPreset: PeriodPreset = .threeMonths
    @State private var startDate = Self.sampleDate(year: 2026, month: 7, day: 21)
    @State private var endDate = Self.sampleDate(year: 2026, month: 10, day: 20)
    @State private var includesFeedingSheddingWeight = true
    @State private var includesCleaningWasteMemo = true
    @State private var includesTemperatureHumidity = false
    @State private var dateTarget: DateTarget?
    @State private var showsPreviewNotice = false

    let onDismiss: () -> Void

    private static let sampleDateLimit = sampleDate(year: 2026, month: 10, day: 20)

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            FigmaSheetHeader(
                title: "CSV로 내보내기", subtitle: "선택한 기간의 모든 기록",
                idPrefix: "csvExport", isLoose: true, onClose: onDismiss
            )
            periodSelector
            dateFields
            categories
            Text("기록 214개 · 7마리")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 16)
                .accessibilityIdentifier("csvExport.sampleRecordCount")
            FigmaPrimaryButton(title: "내보내기", identifier: "csvExport.export", height: 50) {
                showsPreviewNotice = true
            }
        }
        .alert("미리보기", isPresented: $showsPreviewNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("디자인 미리보기로 실제 CSV 파일을 생성하지 않습니다.")
        }
        .sheet(item: $dateTarget) { target in
            datePickerSheet(for: target)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var periodSelector: some View {
        HStack(spacing: 8) {
            ForEach(PeriodPreset.allCases) { preset in
                Button { selectedPreset = preset } label: {
                    FigmaAccentPill(title: preset.rawValue, isSelected: selectedPreset == preset)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("csvExport.period.\(preset.id)")
                .accessibilityAddTraits(selectedPreset == preset ? .isSelected : [])
            }
        }
    }

    private var dateFields: some View {
        HStack(spacing: 8) {
            dateField(title: "시작", value: startDate, target: .start)
            dateField(title: "종료", value: endDate, target: .end)
        }
    }

    private func dateField(title: String, value: Date, target: DateTarget) -> some View {
        Button {
            selectedPreset = .custom
            dateTarget = target
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 16)
                Text(Self.formatDate(value))
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 18)
                    .accessibilityIdentifier(target == .start ? "csvExport.startDate.value" : "csvExport.endDate.value")
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 14), from: 0.94, to: 0.64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(target == .start ? "csvExport.startDate" : "csvExport.endDate")
    }

    private var categories: some View {
        VStack(spacing: 0) {
            categoryRow("급여·탈피·체중", isOn: $includesFeedingSheddingWeight, identifier: "csvExport.category.feedingSheddingWeight")
            divider
            categoryRow("청소·배변·메모", isOn: $includesCleaningWasteMemo, identifier: "csvExport.category.cleaningWasteMemo")
            divider
            categoryRow("온습도", isOn: $includesTemperatureHumidity, identifier: "csvExport.category.temperatureHumidity")
        }
    }

    private func categoryRow(_ title: String, isOn: Binding<Bool>, identifier: String) -> some View {
        HStack {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .accessibilityHidden(true)
            Spacer(minLength: 8)
            FigmaSwitch(title: title, isOn: isOn, identifier: identifier)
        }
        .padding(.vertical, 14)
    }

    private var divider: some View {
        CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
    }

    private func datePickerSheet(for target: DateTarget) -> some View {
        NavigationStack {
            VStack {
                DatePicker(
                    target.title,
                    selection: dateBinding(for: target),
                    in: target == .start ? Date.distantPast...endDate : startDate...Self.sampleDateLimit,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()
                Spacer(minLength: 0)
            }
            .navigationTitle(target.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") { dateTarget = nil }
                }
            }
        }
        .tint(CreatureDetailStyle.green)
    }

    private func dateBinding(for target: DateTarget) -> Binding<Date> {
        switch target {
        case .start:
            Binding(
                get: { startDate },
                set: { startDate = min($0, endDate) }
            )
        case .end:
            Binding(
                get: { endDate },
                set: { endDate = max($0, startDate) }
            )
        }
    }

    private static func sampleDate(year: Int, month: Int, day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? .now
    }

    private static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: date)
    }
}
