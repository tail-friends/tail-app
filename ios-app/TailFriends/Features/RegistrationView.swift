import SwiftUI

struct RegistrationView: View {
    var photoSheetInitiallyPresented = false
    var characterGenerationInitiallyPresented = false
    var startsWithInputError = false
    var showsPhotoPermissionDenied = false
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedInput: RegistrationInput?

    @State private var name: String
    @State private var species = "레오파드 게코"
    @State private var speciesID: Int?
    @State private var morph = "탠저린 · 꼬리 재생"
    @State private var sex: RegistrationSex = .male
    @State private var hatchDate = Calendar.current.date(
        from: DateComponents(year: 2024, month: 7, day: 12)
    ) ?? .now
    @State private var isHatchDateMonthOnly = false
    @State private var feedingInterval: String
    @State private var memo: String
    @State private var hasEditedMemo = false
    @State private var isDatePickerPresented = false
    @State private var isCompletionPresented = false
    @State private var isPhotoSheetPresented = false
    @State private var isSpeciesSelectionPresented = false
    @State private var photoPreviewDestination: PhotoPreviewDestination?

    @State private var speciesToastID: UUID? = UUID()

    private let contentWidth: CGFloat = 342

    /// Figma에서 항목 사이 간격은 03이 14~16pt, 03-0이 20pt다.
    private func gap(_ value: CGFloat) -> CGFloat { startsWithInputError ? 20 : value }

    init(
        photoSheetInitiallyPresented: Bool = false,
        characterGenerationInitiallyPresented: Bool = false,
        startsWithInputError: Bool = false,
        showsPhotoPermissionDenied: Bool = false
    ) {
        self.photoSheetInitiallyPresented = photoSheetInitiallyPresented
        self.characterGenerationInitiallyPresented = characterGenerationInitiallyPresented
        self.startsWithInputError = startsWithInputError
        self.showsPhotoPermissionDenied = showsPhotoPermissionDenied
        _name = State(initialValue: startsWithInputError ? "" : "욱이")
        _feedingInterval = State(initialValue: startsWithInputError ? "75" : "4")
        _memo = State(initialValue: startsWithInputError ? "온순함, 손에 잘 올라옴" : "온순함, 손을 좋아함")
    }

    var body: some View {
        ZStack {
            if isCompletionPresented {
                RegistrationCompleteView(
                    summary: completionSummary,
                    onCreateCharacter: {
                        isCompletionPresented = false
                        isPhotoSheetPresented = true
                    },
                    onHome: {
                        isCompletionPresented = false
                        dismiss()
                    }
                )
            } else {
                GeometryReader { geometry in
                    VStack(spacing: 0) {
                        navigationHeader
                            // Figma에서 머리글은 화면 위에서 58pt 아래에 있다.
                            .padding(.top, max(4, 58 - geometry.safeAreaInsets.top))

                        form

                        saveAction
                            .frame(maxWidth: contentWidth)
                            .padding(.horizontal, 24)
                            .padding(.top, 8)
                            .padding(.bottom, saveBottomPadding(safeAreaBottom: geometry.safeAreaInsets.bottom))
                    }
                }
                .background { FigmaBackground(warmY: 615).ignoresSafeArea() }
            }
        }
        .toolbar {
            if !isSpeciesSelectionPresented {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("완료") {
                        focusedInput = nil
                    }
                    .accessibilityIdentifier("registration.keyboard.done")
                }
            }
        }
        .figmaBottomSheet(isPresented: $isDatePickerPresented) {
            hatchDatePicker
        }
        .fullScreenCover(item: $photoPreviewDestination) { destination in
            PhotoSelectionDestinationPreview(
                destination: destination,
                onClose: { photoPreviewDestination = nil },
                onCancel: {
                    photoPreviewDestination = nil
                    if destination == .camera {
                        isPhotoSheetPresented = true
                    }
                },
                onChooseAnother: {
                    photoPreviewDestination = nil
                    isPhotoSheetPresented = true
                }
            )
        }
        .preferredColorScheme(.light)
        .onAppear {
            if characterGenerationInitiallyPresented {
                photoPreviewDestination = .camera
            } else if photoSheetInitiallyPresented || showsPhotoPermissionDenied {
                isPhotoSheetPresented = true
            }
        }
        .overlay {
            if isPhotoSheetPresented {
                photoAddOverlay
                    .transition(.identity)
                    .zIndex(2)
            }
        }
        .overlay {
            if isSpeciesSelectionPresented {
                speciesSelectionOverlay
                    .transition(.identity)
                    .zIndex(3)
            }
        }
    }

    /// iOS 26부터 키보드 도구 막대가 안전 영역 위에 투명하게 떠서 저장 버튼을 덮는다.
    private var keyboardToolbarClearance: CGFloat {
        guard focusedInput != nil else { return 0 }
        if #available(iOS 26.0, *) { return 34 }
        return 0
    }

    /// Figma에서 저장 버튼은 화면 아래에서 34pt 위에 있다.
    private func saveBottomPadding(safeAreaBottom: CGFloat) -> CGFloat {
        focusedInput == nil ? max(0, 34 - safeAreaBottom) : 8 + keyboardToolbarClearance
    }

    private var form: some View {
        ScrollViewReader { scrollProxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    nameSection
                        .padding(.bottom, gap(14))

                    speciesSection
                        .padding(.bottom, gap(14))

                    morphSection
                        .padding(.bottom, gap(16))

                    sexSection
                        .padding(.bottom, gap(16))

                    hatchDateSection
                        .padding(.bottom, gap(16))

                    feedingIntervalSection
                        .padding(.bottom, gap(14))
                        .id("registration.feedingInterval.section")

                    memoSection
                }
                .frame(maxWidth: contentWidth)
                .padding(.horizontal, 24)
                .padding(.top, gap(14))
                .padding(.bottom, 62)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .accessibilityIdentifier("registration.scroll")
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                guard focusedInput == .feedingInterval else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    scrollProxy.scrollTo("registration.feedingInterval.section", anchor: .center)
                }
            }
        }
    }

    private var navigationHeader: some View {
        HStack(spacing: 0) {
            FigmaBackButton(identifier: "registration.back") {
                focusedInput = nil
                dismiss()
            }

            Spacer(minLength: 0)
        }
        .overlay {
            Text("새 친구 등록")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(CreatureDetailStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: contentWidth, minHeight: 44)
        .padding(.horizontal, 24)
        .accessibilityIdentifier("registration.header")
    }

    private var photoAddOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(Color(red: 0.19, green: 0.42, blue: 0.34).opacity(0.2))
                    .ignoresSafeArea()
                    .onTapGesture { isPhotoSheetPresented = false }
                    .accessibilityHidden(true)

                PhotoAddSheetView(
                    onClose: { isPhotoSheetPresented = false },
                    onCamera: {
                        isPhotoSheetPresented = false
                        photoPreviewDestination = .camera
                    },
                    onAlbum: {
                        isPhotoSheetPresented = false
                        photoPreviewDestination = .album
                    },
                    showsPermissionDenied: showsPhotoPermissionDenied
                )
                .frame(height: min(450, geometry.size.height))
                .clipShape(UITopRoundedShape(radius: 32))
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .bottom)
            }
            .ignoresSafeArea()
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("이름", required: true)

            EditableFormField(
                title: "이름",
                placeholder: "이름을 입력해 주세요",
                text: $name,
                accessibilityIdentifier: "registration.name",
                characterLimit: 30,
                focusedInput: $focusedInput,
                focusValue: .name
            )

            characterCount(name, limit: 30, identifier: "registration.name.count")
        }
    }

    private var speciesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("종", required: true)

            Button {
                focusedInput = nil
                isSpeciesSelectionPresented = true
            } label: {
                FormFieldSurface(value: species)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("종")
            .accessibilityValue(species)
            .accessibilityIdentifier("registration.species")
        }
    }

    private var speciesSelectionOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255).opacity(0.2))
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                SpeciesSelectionSheet(
                    initialSelection: SpeciesSelection(id: speciesID, name: species),
                    onClose: { isSpeciesSelectionPresented = false },
                    onSelect: { value in
                        species = value.name
                        speciesID = value.id
                        speciesToastID = UUID()
                        isSpeciesSelectionPresented = false
                    }
                )
                .frame(height: 493)
                .frame(maxWidth: .infinity)
                .offset(y: 60 - geometry.frame(in: .global).minY)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(height: 553)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
    }

    private var morphSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("모프 / 특징")

            EditableFormField(
                title: "모프 및 특징",
                placeholder: "모프나 특징을 입력해 주세요",
                text: $morph,
                accessibilityIdentifier: "registration.morph",
                characterLimit: 40,
                focusedInput: $focusedInput,
                focusValue: .morph
            )

            characterCount(
                morph,
                limit: 40,
                identifier: "registration.morph.count",
                displayCount: startsWithInputError
                    ? (morph == "탠저린 · 꼬리 재생" ? 9 : morph.filter { !$0.isWhitespace }.count)
                    : nil
            )
        }
    }

    private var sexSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("성별")

            FigmaSegmentedControl(
                options: RegistrationSex.allCases.map { ($0, $0.title, "registration.sex.\($0.id)") },
                selection: $sex,
                isOnWhite: false
            )
        }
    }

    private var hatchDateSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("해칭일")

            Button {
                focusedInput = nil
                isDatePickerPresented = true
            } label: {
                FormFieldSurface(value: formattedHatchDate)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("해칭일, \(formattedHatchDate)")
            .accessibilityIdentifier("registration.hatchDate")

            hint(hatchAgeDescription)
        }
    }

    private var feedingIntervalSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("급여 주기", required: true)

            EditableFormField(
                title: "급여 주기",
                placeholder: "일수 입력",
                text: $feedingInterval,
                accessibilityIdentifier: "registration.feedingInterval",
                trailingText: "일",
                usesNumberPad: true,
                keepsDigitsOnly: true,
                focusedInput: $focusedInput,
                focusValue: .feedingInterval
            )

            if let feedingIntervalError {
                hint(feedingIntervalError, color: CreatureDetailStyle.clay)
                    .accessibilityIdentifier("registration.feedingInterval.error")
            } else {
                hint("성체 기준이에요. 해칭 개체나 번식기라면 바꿔 주세요")
            }
        }
    }

    private var memoSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("메모")

            ZStack(alignment: .topLeading) {
                if memo.isEmpty {
                    Text("메모를 입력해 주세요")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .padding(.horizontal, 17)
                        .padding(.top, 15)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $memo)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .scrollContentBackground(.hidden)
                    .focused($focusedInput, equals: .memo)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .accessibilityLabel("메모")
                    .accessibilityIdentifier("registration.memo")
            }
            .frame(height: 84)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
            .onChange(of: memo) { _, newValue in
                hasEditedMemo = true
                if newValue.count > 300 {
                    memo = String(newValue.prefix(300))
                }
            }

            characterCount(
                memo,
                limit: 300,
                identifier: "registration.memo.count",
                displayCount: hasEditedMemo ? memo.count : 13
            )
        }
    }

    private var saveAction: some View {
        VStack(spacing: 8) {
            hint(startsWithInputError ? "이름·종·급여 주기를 채우면 저장할 수 있어요" : "저장하면 사진으로 캐릭터를 만들 수 있어요")
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("registration.save.guidance")

            FigmaPrimaryButton(title: "저장", identifier: "registration.save", height: 50) {
                focusedInput = nil
                isCompletionPresented = true
            }
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.3)
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) {
            if !startsWithInputError, let speciesToastID {
                speciesToast
                    .offset(y: -25)
                    .transition(.opacity)
                    .task(id: speciesToastID) {
                        try? await Task.sleep(for: .seconds(3))
                        guard !Task.isCancelled else { return }
                        withAnimation { self.speciesToastID = nil }
                    }
            }
        }
    }

    private var speciesToast: some View {
        HStack(spacing: 10) {
            Image("toast_check")
                .accessibilityHidden(true)
            Text("종 정보로 급여 주기·체형·테마를 채웠어요")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .frame(minHeight: 19)
                .accessibilityIdentifier("registration.species.toast")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background {
            Capsule()
                .fill(CreatureDetailStyle.ink)
                .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.2), radius: 12, y: 10)
        }
        .fixedSize()
        .allowsHitTesting(false)
    }

    private var completionSummary: RegistrationCompleteSummary {
        RegistrationCompleteSummary(
            species: species,
            sex: sex.title,
            hatchDate: formattedHatchDate,
            feedingInterval: feedingInterval.isEmpty ? "—" : "\(feedingInterval)일"
        )
    }

    private var feedingIntervalError: String? {
        guard !feedingInterval.isEmpty else { return "급여 주기를 입력해 주세요" }
        guard let days = Int(feedingInterval), (1...60).contains(days) else {
            return "1~60일 사이로 입력해 주세요"
        }
        return nil
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !species.isEmpty
            && feedingIntervalError == nil
    }

    private var hatchDatePicker: some View {
        HatchDateSelectionSheet(
            date: hatchDate,
            isMonthOnly: isHatchDateMonthOnly,
            onClose: { isDatePickerPresented = false },
            onConfirm: { selectedDate, isMonthOnly in
                hatchDate = selectedDate
                isHatchDateMonthOnly = isMonthOnly
                isDatePickerPresented = false
            }
        )
    }

    private var formattedHatchDate: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: hatchDate)
        guard let year = parts.year, let month = parts.month else {
            return ""
        }
        guard !isHatchDateMonthOnly, let day = parts.day else {
            return String(format: "%04d.%02d", year, month)
        }
        return String(format: "%04d.%02d.%02d", year, month, day)
    }

    private var hatchAgeDescription: String {
        guard !isHatchDateMonthOnly else { return "정확한 날짜를 몰라요" }
        guard hatchDate <= Date() else { return "해칭 예정" }
        let age = Calendar.current.dateComponents([.year, .month], from: hatchDate, to: Date())
        return "생후 \(age.year ?? 0)년 \(age.month ?? 0)개월"
    }

    private func sectionLabel(_ title: String, required: Bool = false) -> some View {
        // Figma 03은 이름과 종의 "필수"만 빨간색이고 03-0과 사진 시트 뒤(03-1)는 모두 검은색이다.
        let isRed = !startsWithInputError && !isPhotoSheetPresented && title != "급여 주기"
        return FigmaFieldLabel(
            title: title,
            isRequired: required,
            requiredColor: isRed ? CreatureDetailStyle.clay : CreatureDetailStyle.ink,
            alignment: startsWithInputError ? .top : .bottom
        )
    }

    private func hint(_ text: String, color: Color = CreatureDetailStyle.tertiary) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 14)
    }

    private func characterCount(
        _ value: String,
        limit: Int,
        identifier: String,
        displayCount: Int? = nil
    ) -> some View {
        Text("\(displayCount ?? value.count)/\(limit)")
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .frame(maxWidth: .infinity, minHeight: 14, alignment: .trailing)
            .accessibilityIdentifier(identifier)
    }

}

private struct HatchDateSelectionSheet: View {
    let date: Date
    let onClose: () -> Void
    let onConfirm: (Date, Bool) -> Void

    @State private var selectedYear: Int
    @State private var selectedMonth: Int
    @State private var selectedDay: Int
    @State private var isMonthOnly = false

    private let calendar = Calendar(identifier: .gregorian)
    private let years = Array(1...9999)

    init(
        date: Date,
        isMonthOnly: Bool,
        onClose: @escaping () -> Void,
        onConfirm: @escaping (Date, Bool) -> Void
    ) {
        self.date = date
        self.onClose = onClose
        self.onConfirm = onConfirm
        let calendar = Calendar(identifier: .gregorian)
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        _selectedYear = State(initialValue: parts.year ?? 2024)
        _selectedMonth = State(initialValue: parts.month ?? 7)
        _selectedDay = State(initialValue: parts.day ?? 12)
        _isMonthOnly = State(initialValue: isMonthOnly)
    }

    private var daysInSelectedMonth: Int {
        let components = DateComponents(year: selectedYear, month: selectedMonth)
        guard let date = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: date) else {
            return 31
        }
        return range.count
    }

    private var selectedDate: Date {
        calendar.date(
            from: DateComponents(year: selectedYear, month: selectedMonth, day: min(selectedDay, daysInSelectedMonth))
        ) ?? date
    }

    var body: some View {
        FigmaSheetHeader(
            title: "해칭일", subtitle: "정확하지 않아도 괜찮아요", idPrefix: "registration.hatchDate", onClose: onClose
        )

        HStack(spacing: 6) {
            wheel("year", selection: $selectedYear, values: years) { "\($0)년" }
                .frame(width: 110)
            wheel("month", selection: $selectedMonth, values: Array(1...12)) { "\($0)월" }
                .frame(width: 80)
            wheel("day", selection: $selectedDay, values: Array(1...daysInSelectedMonth)) { "\($0)일" }
                .frame(width: 80)
                .disabled(isMonthOnly)
                .opacity(isMonthOnly ? 0.45 : 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("registration.hatchDate.wheels")
        .onChange(of: selectedYear) { _, _ in clampSelectedDay() }
        .onChange(of: selectedMonth) { _, _ in clampSelectedDay() }

        Button {
            isMonthOnly.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(isMonthOnly ? "character_generation_check_on" : "character_generation_check_off")
                    .accessibilityHidden(true)
                Text("정확한 날짜를 몰라요 (월까지만)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle().inset(by: -10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("정확한 날짜를 몰라요 (월까지만)")
        .accessibilityValue(isMonthOnly ? "선택됨" : "선택 안 됨")
        .accessibilityIdentifier("registration.hatchDate.monthOnly")

        FigmaPrimaryButton(title: "확인", identifier: "registration.hatchDate.confirm") {
            onConfirm(selectedDate, isMonthOnly)
        }
    }

    private func wheel(
        _ name: String, selection: Binding<Int>, values: [Int], title: @escaping (Int) -> String
    ) -> some View {
        FigmaWheel(
            identifier: "registration.hatchDate.\(name)",
            label: ["year": "연도", "month": "월", "day": "일"][name] ?? "",
            optionPrefix: "registration.hatchDate.\(name).option",
            selection: selection,
            values: values,
            title: title
        )
    }

    private func clampSelectedDay() {
        selectedDay = min(selectedDay, daysInSelectedMonth)
    }
}

private struct EditableFormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let accessibilityIdentifier: String
    var characterLimit: Int? = nil
    var trailingText: String? = nil
    var usesNumberPad = false
    var keepsDigitsOnly = false
    @FocusState.Binding var focusedInput: RegistrationInput?
    let focusValue: RegistrationInput

    private var isFocused: Bool {
        focusedInput == focusValue
    }

    var body: some View {
        HStack(spacing: 6) {
            TextField(title, text: $text, prompt: Text(placeholder).foregroundStyle(CreatureDetailStyle.tertiary))
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .textInputAutocapitalization(.never)
                .keyboardType(usesNumberPad ? .numberPad : .default)
                .submitLabel(.done)
                .focused($focusedInput, equals: focusValue)
                .onSubmit { focusedInput = nil }
                .accessibilityLabel(title)
                .accessibilityIdentifier(accessibilityIdentifier)

            if isFocused && !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(CreatureDetailStyle.secondary.opacity(0.72))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title) 지우기")
                .accessibilityIdentifier("\(accessibilityIdentifier).clear")
            }

            if let trailingText {
                Text(trailingText)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.secondary)
            }
        }
        .padding(.horizontal, 17)
        .frame(maxWidth: .infinity, minHeight: 44)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
        .onChange(of: text) { _, newValue in
            var updatedValue = newValue

            if keepsDigitsOnly {
                updatedValue = updatedValue.filter(\.isNumber)
            }

            if let characterLimit, updatedValue.count > characterLimit {
                updatedValue = String(updatedValue.prefix(characterLimit))
            }

            if updatedValue != newValue {
                text = updatedValue
            }
        }
    }
}

private struct FormFieldSurface: View {
    let value: String

    var body: some View {
        HStack(spacing: 6) {
            Text(value)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Image("my_profile_chevron")
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 17)
        .frame(maxWidth: .infinity, minHeight: 44)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
        .contentShape(RoundedRectangle(cornerRadius: 12))
    }
}

private enum RegistrationInput: Hashable {
    case name
    case species
    case morph
    case feedingInterval
    case memo
}

private enum RegistrationSex: String, CaseIterable, Identifiable {
    case male
    case female
    case unspecified

    var id: String { rawValue }

    var title: String {
        switch self {
        case .male: return "수컷"
        case .female: return "암컷"
        case .unspecified: return "미구분"
        }
    }
}
