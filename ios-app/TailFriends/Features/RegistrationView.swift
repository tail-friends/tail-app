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

    private let contentWidth: CGFloat = 342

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
                RegistrationPalette.background
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    navigationHeader

                    ScrollViewReader { scrollProxy in
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                nameSection
                                    .padding(.bottom, 22)

                                speciesSection
                                    .padding(.bottom, 22)

                                morphSection
                                    .padding(.bottom, 22)

                                sexSection
                                    .padding(.bottom, 22)

                                hatchDateSection
                                    .padding(.bottom, 22)

                                feedingIntervalSection
                                    .padding(.bottom, 22)
                                    .id("registration.feedingInterval.section")

                                memoSection
                            }
                            .frame(maxWidth: contentWidth)
                            .padding(.horizontal, 24)
                            .padding(.top, 8)
                            .padding(.bottom, 80)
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
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isCompletionPresented {
                saveAction
                    .frame(maxWidth: contentWidth)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 8 + keyboardToolbarClearance)
                    .frame(maxWidth: .infinity)
                    .background {
                        LinearGradient(
                            colors: [
                                RegistrationPalette.backgroundTop,
                                RegistrationPalette.backgroundBottom
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea(edges: .bottom)
                    }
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
        .sheet(isPresented: $isDatePickerPresented) {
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

    private var navigationHeader: some View {
        HStack(spacing: 0) {
            Button {
                focusedInput = nil
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(RegistrationPalette.primary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로")
            .accessibilityIdentifier("registration.back")

            Spacer(minLength: 0)
        }
        .overlay {
            Text("새 친구 등록")
                .font(.custom("Jua", size: 15, relativeTo: .headline))
                .foregroundStyle(RegistrationPalette.primary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, 24)
        .padding(.top, 2)
        .frame(maxWidth: .infinity, minHeight: 48)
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
        VStack(alignment: .leading, spacing: 8) {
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
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("종", required: true)

            Button {
                focusedInput = nil
                isSpeciesSelectionPresented = true
            } label: {
                HStack(spacing: 6) {
                    Text(species)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(RegistrationPalette.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image("health_care_list_chevron_right")
                        .resizable()
                        .frame(width: 14, height: 14)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .frame(height: 44)
                .background(.white.opacity(0.62), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white, lineWidth: 1))
                .contentShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("종")
            .accessibilityValue(species)
            .accessibilityIdentifier("registration.species")

            if !startsWithInputError {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10, weight: .medium))
                        .accessibilityHidden(true)

                    Text("종별 사육 계획으로 급여 주기·체형·테마를 채웠어요")
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(RegistrationPalette.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(RegistrationPalette.note, in: Capsule())
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 2)
            }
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
        VStack(alignment: .leading, spacing: 8) {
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
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("성별")

            HStack(spacing: 4) {
                ForEach(RegistrationSex.allCases) { option in
                    sexOption(option)
                }
            }
            .padding(4)
            .background(RegistrationPalette.controlTrack, in: Capsule())
        }
    }

    private var hatchDateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("해칭일")

            Button {
                focusedInput = nil
                isDatePickerPresented = true
            } label: {
                FormFieldSurface(
                    value: formattedHatchDate,
                    trailingSymbol: "chevron.right"
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("해칭일, \(formattedHatchDate)")
            .accessibilityIdentifier("registration.hatchDate")

            Text(hatchAgeDescription)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(RegistrationPalette.secondary)
                .padding(.top, 1)
        }
    }

    private var feedingIntervalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                Text(feedingIntervalError)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(RegistrationPalette.required)
                    .accessibilityIdentifier("registration.feedingInterval.error")
            } else {
                Text("성체 기준이에요. 해칭 개체나 번식기라면 바꿔 주세요")
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(RegistrationPalette.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 1)
            }
        }
    }

    private var memoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("메모")

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(RegistrationPalette.field)
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(RegistrationPalette.fieldBorder, lineWidth: 1)
                    }

                if memo.isEmpty {
                    Text("메모를 입력해 주세요")
                        .font(.custom("Jua", size: 12, relativeTo: .body))
                        .foregroundStyle(RegistrationPalette.secondary.opacity(0.72))
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $memo)
                    .font(.custom("Jua", size: 12, relativeTo: .body))
                    .foregroundStyle(RegistrationPalette.primary)
                    .scrollContentBackground(.hidden)
                    .focused($focusedInput, equals: .memo)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .accessibilityLabel("메모")
                    .accessibilityIdentifier("registration.memo")
            }
            .frame(minHeight: 92)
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
        VStack(spacing: 6) {
            Text(startsWithInputError ? "이름·종·급여 주기를 채우면 저장할 수 있어요" : "저장하면 사진으로 캐릭터를 만들 수 있어요")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(RegistrationPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("registration.save.guidance")

            Button {
                focusedInput = nil
                isCompletionPresented = true
            } label: {
                Text("저장")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(RegistrationPalette.action, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.62)
            .accessibilityIdentifier("registration.save")
        }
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
        .presentationDetents([.height(484)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(32)
        .presentationBackground(.white.opacity(0.96))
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
        HStack(spacing: 4) {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                .foregroundStyle(RegistrationPalette.primary)

            if required {
                Text("필수")
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(RegistrationPalette.required)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func characterCount(
        _ value: String,
        limit: Int,
        identifier: String,
        displayCount: Int? = nil
    ) -> some View {
        Text("\(displayCount ?? value.count)/\(limit)")
            .font(.custom("Jua", size: 10, relativeTo: .caption))
            .foregroundStyle(RegistrationPalette.secondary)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, -2)
            .accessibilityIdentifier(identifier)
    }

    private func sexOption(_ option: RegistrationSex) -> some View {
        let isSelected = sex == option

        return Button {
            sex = option
        } label: {
            Text(option.title)
                .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                .foregroundStyle(isSelected ? RegistrationPalette.primary : RegistrationPalette.secondary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(RegistrationPalette.selected)
                            .shadow(color: RegistrationPalette.shadow, radius: 3, x: 0, y: 2)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("성별 \(option.title)")
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("registration.sex.\(option.id)")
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
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(registrationHex: 0xE6E1D6))
                .frame(width: 40, height: 4)
                .padding(.top, 14)

            header
                .padding(.top, 22)

            HStack(spacing: 4) {
                HatchDateWheel(identifier: "registration.hatchDate.year", selection: $selectedYear, values: years) {
                    "\($0)년"
                }
                .frame(width: 110)

                HatchDateWheel(identifier: "registration.hatchDate.month", selection: $selectedMonth, values: Array(1...12)) {
                    "\($0)월"
                }
                .frame(width: 80)

                HatchDateWheel(identifier: "registration.hatchDate.day", selection: $selectedDay, values: Array(1...daysInSelectedMonth)) {
                    "\($0)일"
                }
                .frame(width: 80)
                .disabled(isMonthOnly)
                .opacity(isMonthOnly ? 0.45 : 1)
            }
            .frame(height: 275)
            .padding(.top, 12)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("registration.hatchDate.wheels")

            Button {
                isMonthOnly.toggle()
            } label: {
                HStack(spacing: 8) {
                    Image(isMonthOnly ? "character_generation_check_on" : "character_generation_check_off")
                        .resizable()
                        .frame(width: 18, height: 18)
                        .accessibilityHidden(true)
                    Text("정확한 날짜를 몰라요 (월까지만)")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(RegistrationPalette.secondary)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("정확한 날짜를 몰라요 (월까지만)")
            .accessibilityValue(isMonthOnly ? "선택됨" : "선택 안 됨")
            .accessibilityIdentifier("registration.hatchDate.monthOnly")
            .padding(.top, 8)

            Button {
                onConfirm(selectedDate, isMonthOnly)
            } label: {
                Text("확인")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(RegistrationPalette.action, in: Capsule())
                    .shadow(color: RegistrationPalette.shadow, radius: 5, x: 0, y: 4)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("registration.hatchDate.confirm")
            .padding(.top, 9)
        }
        .padding(.horizontal, 16)
        .padding(.top, 22)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white.opacity(0.96))
        .onChange(of: selectedYear) { _, _ in clampSelectedDay() }
        .onChange(of: selectedMonth) { _, _ in clampSelectedDay() }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("해칭일")
                    .font(.custom("Jua", size: 14, relativeTo: .headline))
                    .foregroundStyle(RegistrationPalette.primary)
                Text("정확하지 않아도 괜찮아요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(RegistrationPalette.secondary)
            }
            Spacer(minLength: 0)
            Button(action: onClose) {
                Image("character_generation_close")
                    .resizable()
                    .frame(width: 18, height: 18)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("registration.hatchDate.close")
        }
        .frame(height: 44)
    }

    private func clampSelectedDay() {
        selectedDay = min(selectedDay, daysInSelectedMonth)
    }
}

private struct HatchDateWheel<Value: Hashable>: View {
    let identifier: String
    @Binding var selection: Value
    let values: [Value]
    let title: (Value) -> String

    private var selectedIndex: Int {
        values.firstIndex(of: selection) ?? 0
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.97))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color(registrationHex: 0xE6E1D6).opacity(0.9), lineWidth: 1)
                }
                .shadow(color: Color(registrationHex: 0x3D2E1F).opacity(0.1), radius: 6, x: 0, y: 3)
                .frame(height: 41)
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                ForEach(-2...2, id: \.self) { offset in
                    let index = selectedIndex + offset
                    if values.indices.contains(index) {
                        let value = values[index]
                        Button {
                            selection = value
                        } label: {
                            Text(title(value))
                                .font(.custom("Jua", size: 13, relativeTo: .caption))
                                .foregroundStyle(rowColor(at: offset))
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(title(value))
                        .accessibilityValue(value == selection ? "선택됨" : "선택 안 됨")
                        .accessibilityAddTraits(value == selection ? .isSelected : [])
                        .accessibilityIdentifier(optionIdentifier(for: value))
                    } else {
                        Color.clear
                            .frame(height: 48)
                            .accessibilityHidden(true)
                    }
                }
            }
            .frame(height: 240)
        }
        .frame(height: 275)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    let steps = Int((-value.translation.height / 48).rounded())
                    moveSelection(by: steps)
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(identifier)
        .accessibilityValue(title(selection))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: moveSelection(by: 1)
            case .decrement: moveSelection(by: -1)
            @unknown default: break
            }
        }
    }

    private func rowColor(at offset: Int) -> Color {
        if offset == 0 { return RegistrationPalette.primary }
        if abs(offset) == 1 { return RegistrationPalette.secondary.opacity(0.72) }
        return RegistrationPalette.secondary.opacity(0.42)
    }

    private func moveSelection(by steps: Int) {
        guard steps != 0 else { return }
        let nextIndex = min(max(selectedIndex + steps, values.startIndex), values.index(before: values.endIndex))
        selection = values[nextIndex]
    }

    private func optionIdentifier(for value: Value) -> String {
        "\(identifier).option.\(String(describing: value))"
    }
}

private struct EditableFormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let accessibilityIdentifier: String
    var characterLimit: Int? = nil
    var trailingSymbol: String? = nil
    var trailingText: String? = nil
    var usesNumberPad = false
    var keepsDigitsOnly = false
    @FocusState.Binding var focusedInput: RegistrationInput?
    let focusValue: RegistrationInput

    private var isFocused: Bool {
        focusedInput == focusValue
    }

    var body: some View {
        HStack(spacing: 10) {
            TextField(title, text: $text, prompt: Text(placeholder))
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(RegistrationPalette.primary)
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
                        .foregroundStyle(RegistrationPalette.secondary.opacity(0.72))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title) 지우기")
                .accessibilityIdentifier("\(accessibilityIdentifier).clear")
            }

            if let trailingText {
                Text(trailingText)
                    .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                    .foregroundStyle(RegistrationPalette.secondary)
            }

            if let trailingSymbol {
                Image(systemName: trailingSymbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(RegistrationPalette.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 50)
        .background(RegistrationPalette.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(RegistrationPalette.fieldBorder, lineWidth: 1)
        }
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
    var trailingSymbol: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            Text(value)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(RegistrationPalette.primary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            if let trailingSymbol {
                Image(systemName: trailingSymbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(RegistrationPalette.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 50)
        .background(RegistrationPalette.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(RegistrationPalette.fieldBorder, lineWidth: 1)
        }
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

private enum RegistrationPalette {
    static let background = LinearGradient(
        colors: [backgroundTop, backgroundBottom],
        startPoint: .top,
        endPoint: .bottom
    )
    static let backgroundTop = Color(registrationHex: 0xF8F5F0)
    static let backgroundBottom = Color(registrationHex: 0xE8EAE3)
    static let primary = Color(registrationHex: 0x1E1C1A)
    static let secondary = Color(registrationHex: 0x6C665D)
    static let required = Color(registrationHex: 0xB0705F)
    static let field = Color.white.opacity(0.84)
    static let fieldBorder = Color.white.opacity(0.96)
    static let note = Color.white.opacity(0.75)
    static let controlTrack = Color.white.opacity(0.55)
    static let selected = Color.white.opacity(0.94)
    static let action = Color(registrationHex: 0x2F6B57)
    static let shadow = Color(registrationHex: 0x3D3329).opacity(0.12)
}

private extension Color {
    init(registrationHex hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
