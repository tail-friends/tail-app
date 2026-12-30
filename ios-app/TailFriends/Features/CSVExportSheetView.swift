import SwiftUI

struct CSVExportPreviewHost: View {
    @State private var showsExportSheet = true

    var body: some View {
        ZStack {
            DataPhotosSettingsView()

            if showsExportSheet {
                CSVExportSheetView {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showsExportSheet = false
                    }
                }
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }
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
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color(red: 47.0 / 255.0, green: 107.0 / 255.0, blue: 87.0 / 255.0)
                    .opacity(0.2)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onDismiss)
                    .accessibilityHidden(true)

                sheetContent
                    .frame(maxWidth: .infinity)
                    .frame(height: min(532, geometry.size.height))
                    .background {
                        sheetShape
                            .fill(.ultraThinMaterial.opacity(0.55))
                            .overlay {
                                LinearGradient(
                                    colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .clipShape(sheetShape)
                            }
                    }
                    .clipShape(sheetShape)
                    .overlay {
                        sheetShape
                            .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    }
                    .shadow(
                        color: Color(red: 61.0 / 255.0, green: 46.0 / 255.0, blue: 31.0 / 255.0)
                            .opacity(0.12),
                        radius: 18,
                        x: 0,
                        y: -5
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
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

    private var sheetShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: 32,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: 0,
            topTrailingRadius: 32,
            style: .continuous
        )
    }

    private var sheetContent: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(red: 230.0 / 255.0, green: 225.0 / 255.0, blue: 214.0 / 255.0))
                .frame(width: 32, height: 4)
                .padding(.top, 12)
                .accessibilityHidden(true)

            header
                .padding(.top, 16)

            periodSelector
                .padding(.top, 18)

            dateFields
                .padding(.top, 20)

            categories
                .padding(.top, 22)

            Text("기록 214개 · 7마리")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CSVExportPalette.secondary)
                .accessibilityIdentifier("csvExport.sampleRecordCount")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)

            Spacer(minLength: 0)

            Button {
                showsPreviewNotice = true
            } label: {
                Text("내보내기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(CSVExportPalette.primary, in: Capsule())
                    .shadow(color: .black.opacity(0.16), radius: 8, x: 0, y: 5)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("csvExport.export")
            .padding(.top, 18)
            .padding(.bottom, 35)
        }
        .padding(.horizontal, 24)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("CSV로 내보내기")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(CSVExportPalette.title)
                    .accessibilityIdentifier("csvExport.title")
                Text("선택한 기간의 모든 기록")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CSVExportPalette.secondary)
            }

            Spacer(minLength: 8)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CSVExportPalette.title)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.72), in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .frame(minWidth: 44, minHeight: 44)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("csvExport.close")
        }
        .frame(height: 44)
    }

    private var periodSelector: some View {
        HStack(spacing: 8) {
            ForEach(PeriodPreset.allCases) { preset in
                Button {
                    selectedPreset = preset
                } label: {
                    Text(preset.rawValue)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(selectedPreset == preset ? Color.white : CSVExportPalette.secondary)
                        .padding(.horizontal, 14)
                        .frame(height: 33)
                        .background {
                            Capsule()
                                .fill(selectedPreset == preset ? CSVExportPalette.primary : .white.opacity(0.68))
                        }
                        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("csvExport.period.\(preset.id)")
                .accessibilityAddTraits(selectedPreset == preset ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                    .foregroundStyle(CSVExportPalette.secondary)
                Text(Self.formatDate(value))
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(CSVExportPalette.title)
                    .accessibilityIdentifier(target == .start ? "csvExport.startDate.value" : "csvExport.endDate.value")
            }
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .padding(.horizontal, 16)
            .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(target == .start ? "csvExport.startDate" : "csvExport.endDate")
    }

    private var categories: some View {
        VStack(spacing: 0) {
            categoryRow(
                "급여·탈피·체중",
                isOn: $includesFeedingSheddingWeight,
                identifier: "csvExport.category.feedingSheddingWeight"
            )
            divider
            categoryRow(
                "청소·배변·메모",
                isOn: $includesCleaningWasteMemo,
                identifier: "csvExport.category.cleaningWasteMemo"
            )
            divider
            categoryRow(
                "온습도",
                isOn: $includesTemperatureHumidity,
                identifier: "csvExport.category.temperatureHumidity"
            )
        }
    }

    private func categoryRow(_ title: String, isOn: Binding<Bool>, identifier: String) -> some View {
        HStack {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(CSVExportPalette.title)
            Spacer(minLength: 8)
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .tint(CSVExportPalette.primary)
                .scaleEffect(0.8)
                .frame(width: 44, height: 44)
                .accessibilityLabel(title)
                .accessibilityIdentifier(identifier)
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private var divider: some View {
        Rectangle()
            .fill(CSVExportPalette.divider)
            .frame(height: 1)
            .accessibilityHidden(true)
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
        .tint(CSVExportPalette.primary)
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

private enum CSVExportPalette {
    static let title = Color(red: 43.0 / 255.0, green: 42.0 / 255.0, blue: 38.0 / 255.0)
    static let secondary = Color(red: 107.0 / 255.0, green: 103.0 / 255.0, blue: 94.0 / 255.0)
    static let divider = Color(red: 230.0 / 255.0, green: 225.0 / 255.0, blue: 214.0 / 255.0)
    static let primary = Color(red: 47.0 / 255.0, green: 107.0 / 255.0, blue: 87.0 / 255.0)
}
