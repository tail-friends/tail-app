import SwiftUI

struct CreatureDetailFeedingFormView: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isMemoFocused: Bool
    var onBack: (() -> Void)? = nil
    private let creatureAgeDescription: String

    @State private var selectedFood = "귀뚜라미"
    @State private var quantity = 5
    @State private var quantityBeforeRefusal = 5
    @State private var didNotEat = false
    @State private var memo = ""
    @State private var selectedDate = Calendar.current.date(from: DateComponents(year: 2025, month: 10, day: 20)) ?? .now
    @State private var isDatePickerPresented = false
    @State private var isCleaningRecordPresented: Bool
    @State private var isEnvironmentRecordPresented: Bool
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""
    @State private var recentRecords = CreatureDetailRecord.samples

    private let foodOptions = ["귀뚜라미", "밀웜", "듀비아"]
    private let id = "creatureDetail"

    init(
        onBack: (() -> Void)? = nil,
        startsWithCleaningRecord: Bool = false,
        startsWithEnvironmentRecord: Bool = false,
        startsWithRefusal: Bool = false
    ) {
        self.onBack = onBack
        creatureAgeDescription = startsWithRefusal ? "2년 3개월" : "1년 7개월"
        _isCleaningRecordPresented = State(initialValue: startsWithCleaningRecord)
        _isEnvironmentRecordPresented = State(initialValue: startsWithEnvironmentRecord)
        _didNotEat = State(initialValue: startsWithRefusal)
        _quantity = State(initialValue: startsWithRefusal ? 0 : 5)
    }

    var body: some View {
        CreatureDetailScaffold(
            identifier: "\(id).scroll", figmaHeight: didNotEat ? 1751 : 1721, warmY: 896
        ) {
            CreatureDetailHabitatCard(
                identifier: "\(id).hero",
                idPrefix: id,
                bubble: "오늘 밥 먹는 날!",
                onBack: { if let onBack { onBack() } else { dismiss() } },
                onEdit: { showNotice(title: "수정 미리보기", message: "친구 정보 수정은 준비 중이에요.") },
                onTheme: { showNotice(title: "테마 미리보기", message: "사육장 테마 선택은 준비 중이에요.") }
            )
            CreatureDetailIdentity(idPrefix: id, age: creatureAgeDescription)
            CreatureDetailSummary(identifier: "\(id).metrics", metrics: [
                .init(
                    id: "\(id).metric.feeding", title: "다음 급여", value: "오늘", detail: "4일 주기",
                    color: CreatureDetailStyle.warning
                ),
                .init(id: "\(id).metric.molting", title: "마지막 탈피", value: "12일 전", detail: "평균 21일"),
                .init(id: "\(id).metric.weight", title: "체중", value: "53.4g", detail: "+1.4g")
            ])
            CreatureDetailCategories(
                identifier: "\(id).categoryPicker", idPrefix: id, selected: "급여", onSelect: selectCategory
            )
            feedingForm
            CreatureDetailWeightChart(
                identifier: "\(id).weightChart",
                values: ("최근 53.4g (+1.4g)", "최소 41.0g · 5월", "최대 53.4g · 10월 20일")
            )
            CreatureDetailSectionHeader(title: "최근 기록", showAllIdentifier: "\(id).records.all") {
                showNotice(title: "최근 기록", message: "전체 기록 보기는 준비 중이에요.")
            }
            CreatureDetailRecords(idPrefix: id, records: recentRecords) { recordID in
                recentRecords.removeAll { $0.id == recordID }
            }
            CreatureDetailSectionHeader(title: "관리")
            CreatureDetailManagement(idPrefix: id) { showNotice(title: "준비 중", message: "\($0)은 준비 중이에요.") }
        }
        .preferredColorScheme(.light)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // iOS 26부터 키보드 '완료' 버튼이 화면 위에 떠서 메모 지우기 버튼을 가린다.
            if #available(iOS 26, *), isMemoFocused {
                Color.clear.frame(height: 52)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { isMemoFocused = false }
                    .accessibilityIdentifier("creatureDetail.memo.done")
            }
        }
        .sheet(isPresented: $isDatePickerPresented) {
            datePickerSheet
                .presentationDetents([.height(430)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isCleaningRecordPresented) {
            CleaningWasteRecordSheetView {
                isCleaningRecordPresented = false
            }
            .presentationDetents([.height(478)])
            .presentationCornerRadius(32)
            .presentationDragIndicator(.hidden)
            .presentationBackground(.white)
        }
        .sheet(isPresented: $isEnvironmentRecordPresented) {
            EnvironmentRecordSheetView {
                isEnvironmentRecordPresented = false
            }
            .presentationDetents([.height(360)])
            .presentationCornerRadius(32)
            .presentationDragIndicator(.hidden)
            .presentationBackground(.white)
        }
        .animation(.easeInOut(duration: 0.2), value: isCleaningRecordPresented)
        .animation(.easeInOut(duration: 0.2), value: isEnvironmentRecordPresented)
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
    }

    private func selectCategory(_ category: String) {
        isMemoFocused = false
        switch category {
        case "급여": break
        case "청소": isCleaningRecordPresented = true
        case "환경": isEnvironmentRecordPresented = true
        default: showNotice(title: "준비 중", message: "\(category) 기록은 준비 중이에요.")
        }
    }

    private var feedingForm: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                formText("급여 기록", color: CreatureDetailStyle.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("직전 기록으로 채웠어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
            }

            Button {
                isMemoFocused = false
                isDatePickerPresented = true
            } label: {
                HStack(spacing: 4) {
                    formText("날짜", color: CreatureDetailStyle.secondary)
                    Spacer()
                    formText(dateLabel, color: CreatureDetailStyle.ink)
                    Image("creature_detail_manage_chevron").accessibilityHidden(true)
                }
                .contentShape(Rectangle().inset(by: -7))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("creatureDetail.date")

            foodPicker
                .opacity(didNotEat ? 0.4 : 1)
            quantityRow
                .opacity(didNotEat ? 0.4 : 1)
            refusalToggle

            if didNotEat {
                Text("안 먹음으로 저장하면 개수는 0이 되고 다음 급여일 계산에서 빠져요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("creatureDetail.refusal.helper")
            }

            memoField
            formButtons
        }
        .padding(17)
        .figmaSelectedSurface(in: CreatureDetailStyle.card, shadowY: 4, shadowBlur: 14, shadowOpacity: 0.12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.feedingForm")
    }

    private func formText(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(color)
            .frame(minHeight: 19)
    }

    private var foodPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("먹이 종류")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 14)
            HStack(spacing: 8) {
                ForEach(foodOptions, id: \.self) { food in
                    let isSelected = food == selectedFood
                    Button {
                        isMemoFocused = false
                        selectedFood = food
                    } label: {
                        foodChip(food, isSelected: isSelected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(food)
                    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                    .accessibilityIdentifier("creatureDetail.food.\(food)")
                }
            }
        }
    }

    @ViewBuilder
    private func foodChip(_ food: String, isSelected: Bool) -> some View {
        if isSelected {
            Text(food)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 16)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .figmaSelectedSurface(in: Capsule())
        } else {
            CreatureDetailPill(title: food, color: CreatureDetailStyle.secondary, isOnWhite: true)
        }
    }

    private var quantityRow: some View {
        HStack(spacing: 12) {
            formText("개수", color: CreatureDetailStyle.secondary)
            Spacer()
            countButton("−", label: "개수 줄이기", identifier: "creatureDetail.quantity.decrease") {
                quantity = max(0, quantity - 1)
            }
            HStack(spacing: 0) {
                formText("\(quantity)", color: CreatureDetailStyle.ink)
                    .accessibilityIdentifier("creatureDetail.quantity.value")
                formText("마리", color: CreatureDetailStyle.ink)
            }
            .fixedSize()
            countButton("+", label: "개수 늘리기", identifier: "creatureDetail.quantity.increase") {
                quantity += 1
            }
        }
    }

    private func countButton(
        _ symbol: String, label: String, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            formText(symbol, color: CreatureDetailStyle.ink)
                .frame(width: 28, height: 28)
                .figmaGlass(in: Circle(), from: 0.94, to: 0.64, isOnWhite: true)
                .contentShape(Rectangle().inset(by: -7))
        }
        .buttonStyle(.plain)
        .disabled(didNotEat)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private var refusalToggle: some View {
        Button {
            isMemoFocused = false
            if didNotEat {
                didNotEat = false
                quantity = max(1, quantityBeforeRefusal)
            } else {
                quantityBeforeRefusal = max(1, quantity)
                quantity = 0
                didNotEat = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(didNotEat ? "creature_detail_checkbox_on" : "creature_detail_checkbox_off")
                formText("안 먹음", color: CreatureDetailStyle.ink)
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle().inset(by: -7))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("안 먹음")
        .accessibilityValue(didNotEat ? "켬" : "끔")
        .accessibilityIdentifier("creatureDetail.notEaten")
    }

    private var memoField: some View {
        TextField(
            "메모 (선택)",
            text: $memo,
            prompt: Text("메모 (선택)").foregroundStyle(CreatureDetailStyle.tertiary),
            axis: .vertical
        )
        .lineLimit(1...4)
        .font(.custom("Jua", size: 11, relativeTo: .caption))
        .foregroundStyle(CreatureDetailStyle.ink)
        .textInputAutocapitalization(.never)
        .submitLabel(.done)
        .focused($isMemoFocused)
        .onSubmit { isMemoFocused = false }
        .accessibilityLabel("메모")
        .accessibilityIdentifier("creatureDetail.memo")
        .onChange(of: memo) { _, value in
            if value.count > 300 { memo = String(value.prefix(300)) }
        }
        .padding(.trailing, isMemoFocused && !memo.isEmpty ? 44 : 0)
        .frame(maxWidth: .infinity, minHeight: 42)
        .overlay(alignment: .trailing) {
            if isMemoFocused && !memo.isEmpty {
                Button {
                    memo = ""
                    isMemoFocused = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(CreatureDetailStyle.secondary.opacity(0.72))
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("메모 지우기")
                .accessibilityIdentifier("creatureDetail.memo.clear")
                .zIndex(1)
            }
        }
        .padding(.horizontal, 15)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64, isOnWhite: true)
    }

    private var formButtons: some View {
        HStack(spacing: 8) {
            Button {
                isMemoFocused = false
                resetForm()
            } label: {
                formButtonLabel("취소", color: CreatureDetailStyle.ink)
                    .figmaGlass(in: Capsule(), from: 0.7, to: 0.35, isOnWhite: true)
            }
            .accessibilityIdentifier("creatureDetail.cancel")

            Button {
                isMemoFocused = false
                showNotice(title: "저장 미리보기", message: "입력한 기록은 이 화면 미리보기에서만 유지되며 실제로 저장되지 않습니다.")
            } label: {
                formButtonLabel("저장", color: .white)
                    .background(DetailPalette.forest, in: Capsule())
                    .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, x: 0, y: 8)
            }
            .accessibilityIdentifier("creatureDetail.save")
        }
        .buttonStyle(.plain)
    }

    private func formButtonLabel(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .tracking(-0.2)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .contentShape(Capsule())
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일"
        let previewDate = Calendar.current.date(from: DateComponents(year: 2025, month: 10, day: 20)) ?? .now
        return Calendar.current.isDate(selectedDate, inSameDayAs: previewDate)
            ? "오늘 · 10월 20일"
            : formatter.string(from: selectedDate)
    }

    private var datePickerSheet: some View {
        VStack(spacing: 12) {
            HStack {
                Text("날짜 선택")
                    .font(.custom("Jua", size: 17, relativeTo: .headline))
                    .foregroundStyle(DetailPalette.primary)
                Spacer()
                Button("완료") { isDatePickerPresented = false }
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .accessibilityIdentifier("creatureDetail.date.done")
            }
            .padding(.horizontal, 20)
            DatePicker("날짜", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(DetailPalette.forest)
                .padding(.horizontal, 12)
        }
        .padding(.top, 20)
        .background(DetailPalette.canvas.ignoresSafeArea())
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }

    private func resetForm() {
        selectedFood = "귀뚜라미"
        quantity = 5
        quantityBeforeRefusal = 5
        didNotEat = false
        memo = ""
        selectedDate = Calendar.current.date(from: DateComponents(year: 2025, month: 10, day: 20)) ?? .now
    }
}

private enum DetailPalette {
    static let canvas = Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255)
    static let primary = CreatureDetailStyle.ink
    static let forest = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
}
