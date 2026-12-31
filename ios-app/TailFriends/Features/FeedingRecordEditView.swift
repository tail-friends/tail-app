import SwiftUI

struct FeedingRecordEditData {
    var date: Date
    var food: String
    var quantity: Int
    var didNotEat: Bool
    var memo: String

    var listDetail: String {
        let amount = didNotEat ? "안 먹음" : "\(quantity)마리"
        let feeding = didNotEat ? "\(food) · \(amount)" : "\(food) \(amount)"
        let note = memo.trimmingCharacters(in: .whitespacesAndNewlines)
        return note.isEmpty ? feeding : "\(feeding) · \(note)"
    }
}

struct FeedingRecordEditView: View {
    let initialData: FeedingRecordEditData
    let onBack: () -> Void
    let onSave: (FeedingRecordEditData) -> Void

    @FocusState private var isMemoFocused: Bool
    @State private var selectedDate: Date
    @State private var selectedFood: String
    @State private var quantity: Int
    @State private var didNotEat: Bool
    @State private var memo: String
    @State private var isDatePickerPresented = false

    private let foodOptions = ["귀뚜라미", "밀웜", "듀비아"]

    init(
        initialData: FeedingRecordEditData,
        onBack: @escaping () -> Void,
        onSave: @escaping (FeedingRecordEditData) -> Void
    ) {
        self.initialData = initialData
        self.onBack = onBack
        self.onSave = onSave
        _selectedDate = State(initialValue: initialData.date)
        _selectedFood = State(initialValue: initialData.food)
        _quantity = State(initialValue: initialData.quantity)
        _didNotEat = State(initialValue: initialData.didNotEat)
        _memo = State(initialValue: initialData.memo)
    }

    var body: some View {
        ZStack {
            FigmaBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.horizontal, 24)
                    .padding(.top, 11)
                    .frame(maxWidth: 390)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        recordTypePill
                        formCard

                        Text("저장하면 다음 급여일과 경고를 다시 계산해요")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(CreatureDetailStyle.tertiary)
                            .frame(minHeight: 14)
                            .accessibilityIdentifier("feedingEdit.helper")
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 84)
                    .frame(maxWidth: 390)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .overlay(alignment: .bottom) {
            saveButton
                .padding(.horizontal, 24)
                .frame(maxWidth: 390)
        }
        .preferredColorScheme(.light)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { isMemoFocused = false }
                    .accessibilityIdentifier("feedingEdit.memo.done")
            }
        }
        .sheet(isPresented: $isDatePickerPresented) {
            datePickerSheet
                .presentationDetents([.height(430)])
                .presentationDragIndicator(.visible)
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("기록 수정")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .tracking(-0.2)
                .foregroundStyle(CreatureDetailStyle.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("feedingEdit.title")

            FigmaBackButton(identifier: "feedingEdit.back", action: onBack)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 44)
    }

    private var recordTypePill: some View {
        HStack(spacing: 8) {
            Image("creature_detail_recent_feeding")
                .accessibilityHidden(true)
            formText("급여", color: CreatureDetailStyle.ink)
            Text("· 기록 종류는 바꿀 수 없어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 13)
        .figmaGlass(in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("feedingEdit.recordType")
    }

    private func formText(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(color)
            .frame(minHeight: 19)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                isMemoFocused = false
                isDatePickerPresented = true
            } label: {
                HStack {
                    formText("날짜", color: CreatureDetailStyle.secondary)
                    Spacer()
                    formText(dateLabel, color: CreatureDetailStyle.ink)
                }
                .contentShape(Rectangle().inset(by: -7))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("날짜, \(dateLabel)")
            .accessibilityIdentifier("feedingEdit.date")

            VStack(alignment: .leading, spacing: 8) {
                Text("먹이 종류")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)

                HStack(spacing: 8) {
                    ForEach(foodOptions, id: \.self) { food in
                        let isSelected = selectedFood == food

                        Button {
                            isMemoFocused = false
                            selectedFood = food
                        } label: {
                            FigmaChoicePill(title: food, isSelected: isSelected)
                                .contentShape(Rectangle().inset(by: -6))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(food)
                        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .accessibilityIdentifier("feedingEdit.food.\(food)")
                    }
                }
            }

            quantityControl

            Button {
                isMemoFocused = false
                didNotEat.toggle()
            } label: {
                HStack(spacing: 8) {
                    Image(didNotEat ? "batch_record_selection_selected" : "batch_record_selection_unselected")
                        .accessibilityHidden(true)
                    formText("안 먹음", color: CreatureDetailStyle.ink)
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle().inset(by: -7))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("안 먹음")
            .accessibilityValue(didNotEat ? "켬" : "끔")
            .accessibilityIdentifier("feedingEdit.notEaten")

            TextField("메모를 입력해 주세요", text: $memo, axis: .vertical)
                .lineLimit(1...2)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($isMemoFocused)
                .onSubmit { isMemoFocused = false }
                .accessibilityLabel("메모")
                .accessibilityIdentifier("feedingEdit.memo")
                .frame(minHeight: 19)
                .padding(.horizontal, 15)
                .padding(.vertical, 14)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
                .onChange(of: memo) { _, value in
                    if value.count > 300 { memo = String(value.prefix(300)) }
                }
        }
        .padding(19)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feedingEdit.form")
    }

    private var quantityControl: some View {
        HStack(spacing: 14) {
            formText("개수", color: CreatureDetailStyle.secondary)
            Spacer()

            quantityButton("feeding_quantity_minus", label: "개수 줄이기", identifier: "feedingEdit.quantity.decrease") {
                quantity = max(0, quantity - 1)
            }

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(quantity)")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("feedingEdit.quantity.value")
                Text("마리")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
            }
            .fixedSize()

            quantityButton("feeding_quantity_plus", label: "개수 늘리기", identifier: "feedingEdit.quantity.increase") {
                quantity += 1
            }
        }
    }

    private func quantityButton(
        _ asset: String, label: String, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(asset)
                .frame(width: 30, height: 30)
                .background(.white, in: Circle())
                .contentShape(Rectangle().inset(by: -7))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private var saveButton: some View {
        Button {
            isMemoFocused = false
            onSave(
                FeedingRecordEditData(
                    date: selectedDate,
                    food: selectedFood,
                    quantity: quantity,
                    didNotEat: didNotEat,
                    memo: memo
                )
            )
        } label: {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background {
                    Capsule()
                        .fill(EditPalette.forest)
                        .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, y: 8)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("feedingEdit.save")
    }

    private var datePickerSheet: some View {
        VStack(spacing: 12) {
            HStack {
                Text("날짜 선택")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(CreatureDetailStyle.ink)

                Spacer()

                Button("완료") { isDatePickerPresented = false }
                    .font(.custom("Jua", size: 12, relativeTo: .body))
                    .accessibilityIdentifier("feedingEdit.date.done")
            }
            .padding(.horizontal, 20)

            DatePicker("날짜", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(EditPalette.forest)
                .accessibilityIdentifier("feedingEdit.datePicker")
                .padding(.horizontal, 12)
        }
        .padding(.top, 20)
        .background(EditPalette.canvas.ignoresSafeArea())
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "M월 d일 (E)"
        return formatter.string(from: selectedDate)
    }
}

private enum EditPalette {
    static let canvas = Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255)
    static let forest = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
}
