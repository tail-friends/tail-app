import SwiftUI

struct CreatureEditPreviewView: View {
    let onBack: () -> Void
    let onCharacterEdit: () -> Void
    let onSave: () -> Void
    let onDeleteConfirmed: () -> Void

    @FocusState private var focusedInput: Input?
    @State private var name = "욱이"
    @State private var species = "레오파드 게코"
    @State private var speciesID: Int?
    @State private var morph = "탠저린 · 꼬리 재생"
    @State private var sex: Sex = .male
    @State private var hatchDate = Calendar.current.date(
        from: DateComponents(year: 2024, month: 7, day: 12)
    ) ?? .now
    @State private var feedingInterval = "4"
    @State private var memo = "온순함, 손에 잘 올라옴"
    @State private var showsDeleteConfirmation = false
    @State private var showsSpeciesPicker = false
    @State private var showsDatePicker = false

    private let ink = Color(creatureEditHex: 0x2B2A26)
    private let secondary = Color(creatureEditHex: 0x6B675E)
    private let tertiary = Color(creatureEditHex: 0x736E65)
    private let forest = Color(creatureEditHex: 0x2F6B57)
    private let clay = Color(creatureEditHex: 0xB23B30)
    private let fieldHeight: CGFloat = 44
    private let memoScrollID = "creatureEdit.memo.field"
    private let deleteScrollID = "creatureEdit.delete.area"

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { scrollProxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        navigationHeader
                        characterCard
                        nameField
                        speciesField
                        morphField
                        sexField
                        hatchDateField
                        feedingIntervalField
                        memoField
                            .id(memoScrollID)
                        deleteArea
                            .id(deleteScrollID)
                    }
                    .padding(.horizontal, 24)
                    // Figma에서 머리글은 화면 위에서 58pt 아래에 있다.
                    .padding(.top, max(4, 58 - geometry.safeAreaInsets.top))
                    .padding(.bottom, 26)
                    .frame(maxWidth: 390)
                    .frame(maxWidth: .infinity)
                    .background {
                        FigmaBackground(warmY: 682.5, figmaHeight: 1159)
                            .padding(.top, -geometry.safeAreaInsets.top)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .accessibilityIdentifier("creatureEdit.scroll")
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                    scrollMemoAboveSave(scrollProxy)
                }
                .onChange(of: focusedInput) { _, _ in scrollMemoAboveSave(scrollProxy) }
                .onChange(of: showsDeleteConfirmation) { _, isShown in
                    guard isShown else { return }
                    withAnimation(.easeOut(duration: 0.2)) {
                        scrollProxy.scrollTo(deleteScrollID, anchor: .bottom)
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    saveButton
                        .frame(maxWidth: 342)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, saveBottomPadding(safeAreaBottom: geometry.safeAreaInsets.bottom))
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .background(Color(creatureEditHex: 0xFAF7F0).ignoresSafeArea())
        .preferredColorScheme(.light)
        .sheet(isPresented: $showsSpeciesPicker) {
            SpeciesSelectionSheet(
                initialSelection: SpeciesSelection(id: speciesID, name: species),
                onClose: { showsSpeciesPicker = false },
                onSelect: { value in
                    species = value.name
                    speciesID = value.id
                    showsSpeciesPicker = false
                }
            )
            .presentationDetents([.height(SpeciesSelectionSheet.contentHeight - 34)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(32)
            .presentationBackground(.white.opacity(0.98))
        }
        .sheet(isPresented: $showsDatePicker) {
            datePickerSheet
                .presentationDetents([.height(390)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.white.opacity(0.98))
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { dismissKeyboard() }
                    .accessibilityIdentifier("creatureEdit.keyboard.done")
            }
        }
    }

    /// 메모 칸 전체가 저장 버튼 위에 보이도록 올린다.
    private func scrollMemoAboveSave(_ proxy: ScrollViewProxy) {
        guard focusedInput == .memo else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(memoScrollID, anchor: .bottom)
        }
    }

    /// Figma에서 저장 버튼은 화면 아래에서 24pt 위에 있다.
    private func saveBottomPadding(safeAreaBottom: CGFloat) -> CGFloat {
        focusedInput == nil ? max(-10, 24 - safeAreaBottom) : 8 + keyboardToolbarClearance
    }

    /// iOS 26부터 키보드 도구 막대가 안전 영역 위에 투명하게 떠서 저장 버튼을 덮는다.
    private var keyboardToolbarClearance: CGFloat {
        guard focusedInput != nil else { return 0 }
        if #available(iOS 26.0, *) { return 34 }
        return 0
    }

    private var navigationHeader: some View {
        ZStack {
            Text("정보 수정")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("creatureEdit.title")

            HStack {
                FigmaBackButton(identifier: "creatureEdit.back", action: onBack)
                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private var characterCard: some View {
        HStack(spacing: 14) {
            Text("욱")
                .font(.custom("Jua", size: 15, relativeTo: .subheadline))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(forest, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .accessibilityLabel("캐릭터 욱")

            VStack(alignment: .leading, spacing: 2) {
                Text("캐릭터")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(tertiary)
                    .frame(minHeight: 14)
                Text("게코 · 점박이")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(ink)
                    .frame(minHeight: 19)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onCharacterEdit) {
                CreatureDetailPill(title: "캐릭터 수정", color: secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("creatureEdit.characterEdit")
        }
        .padding(17)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private var nameField: some View {
        editableField(title: "이름", required: true, count: name.count, limit: 30) {
            TextField("", text: $name)
                .focused($focusedInput, equals: .name)
                .accessibilityLabel("이름")
                .accessibilityIdentifier("creatureEdit.name")
                .onChange(of: name) { _, value in
                    if value.count > 30 { name = String(value.prefix(30)) }
                }
        }
    }

    private var speciesField: some View {
        field(title: "종", required: true) {
            Button { showsSpeciesPicker = true } label: {
                HStack(spacing: 6) {
                    Text(species)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image("my_profile_chevron")
                }
                .padding(.horizontal, 17)
                .frame(height: fieldHeight)
                .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)
                .contentShape(fieldShape)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("종, \(species)")
            .accessibilityIdentifier("creatureEdit.species")
        }
    }

    private var morphField: some View {
        editableField(title: "모프 / 특징", count: morphCount, limit: 40) {
            TextField("", text: $morph)
                .focused($focusedInput, equals: .morph)
                .accessibilityLabel("모프 / 특징")
                .accessibilityIdentifier("creatureEdit.morph")
                .onChange(of: morph) { _, value in
                    if value.count > 40 { morph = String(value.prefix(40)) }
                }
        }
    }

    private var sexField: some View {
        field(title: "성별") {
            FigmaSegmentedControl(
                options: Sex.allCases.map { ($0, $0.title, "creatureEdit.sex.\($0.rawValue)") },
                selection: $sex,
                isOnWhite: false
            )
        }
    }

    private var hatchDateField: some View {
        field(title: "해칭일") {
            Button { showsDatePicker = true } label: {
                HStack(spacing: 6) {
                    Text(formattedDate)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image("my_profile_chevron")
                }
                .padding(.horizontal, 17)
                .frame(height: fieldHeight)
                .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)
                .contentShape(fieldShape)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("해칭일, \(formattedDate)")
            .accessibilityIdentifier("creatureEdit.hatchDate")

            Text(ageDescription)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("creatureEdit.age")
        }
    }

    private var feedingIntervalField: some View {
        field(title: "급여 주기", required: true) {
            HStack(spacing: 6) {
                TextField("", text: $feedingInterval)
                    .focused($focusedInput, equals: .feedingInterval)
                    .keyboardType(.numberPad)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(ink)
                    .accessibilityLabel("급여 주기")
                    .accessibilityIdentifier("creatureEdit.feedingInterval")
                    .onChange(of: feedingInterval) { _, value in
                        let digits = String(value.filter(\.isNumber).prefix(3))
                        if digits != value { feedingInterval = digits }
                    }
                Text("일")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(secondary)
            }
            .padding(.horizontal, 17)
            .frame(height: fieldHeight)
            .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)

            Text("성체 기준이에요. 해칭 개체나 번식기라면 바꿔 주세요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(tertiary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 14)
        }
    }

    private var memoField: some View {
        field(title: "메모") {
            ZStack(alignment: .topLeading) {
                TextEditor(text: $memo)
                    .focused($focusedInput, equals: .memo)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(ink)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .accessibilityLabel("메모")
                    .accessibilityIdentifier("creatureEdit.memo")
                    .onChange(of: memo) { _, value in
                        if value.count > 300 { memo = String(value.prefix(300)) }
                    }
            }
            .frame(height: 84)
            .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)

            HStack {
                Spacer()
                Text("\(memo.count)/300")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("creatureEdit.memo.count")
            }
        }
    }

    private var deleteArea: some View {
        ZStack {
            Button {
                showsDeleteConfirmation = true
            } label: {
                Text("이 친구 삭제")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(clay)
                    .frame(maxWidth: .infinity, minHeight: 35)
                    .contentShape(Rectangle().inset(by: -5))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("creatureEdit.delete")
            .opacity(showsDeleteConfirmation ? 0 : 1)
            .accessibilityHidden(showsDeleteConfirmation)
            .allowsHitTesting(!showsDeleteConfirmation)

            if showsDeleteConfirmation {
                deleteConfirmationCard
            }
        }
    }

    private var deleteConfirmationCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("욱이와 기록 32개를 지울까요?")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(ink)
                .frame(minHeight: 19)
                .accessibilityIdentifier("creatureEdit.delete.title")
            Text("사진과 일정도 함께 지워지고 되돌릴 수 없어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(secondary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("creatureEdit.delete.message")

            HStack(spacing: 8) {
                Button { showsDeleteConfirmation = false } label: {
                    Text("취소")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.2)
                        .foregroundStyle(ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .figmaGlass(in: Capsule(), from: 0.7, to: 0.35)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureEdit.delete.cancel")

                Button(action: onDeleteConfirmed) {
                    Text("삭제")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.2)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            Capsule()
                                .fill(CreatureDetailStyle.danger)
                                .overlay { Capsule().strokeBorder(CreatureDetailStyle.line, lineWidth: 1) }
                                .shadow(color: Color(creatureEditHex: 0x804D40).opacity(0.1), radius: 4, y: 2)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureEdit.delete.confirm")
            }
            .padding(.top, 10)
        }
        .padding(17)
        .figmaAmberGlass(shadowOpacity: 0.06)
    }

    private var saveButton: some View {
        FigmaPrimaryButton(title: "저장", identifier: "creatureEdit.save", height: 50, action: onSave)
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.45)
    }

    private var datePickerSheet: some View {
        VStack(spacing: 12) {
            HStack {
                Text("해칭일")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(ink)
                Spacer()
                Button("완료") { showsDatePicker = false }
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(forest)
                    .accessibilityIdentifier("creatureEdit.date.done")
            }
            .padding(.horizontal, 24)
            DatePicker("해칭일", selection: $hatchDate, in: ...Date.now, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(forest)
                .padding(.horizontal, 12)
                .accessibilityIdentifier("creatureEdit.date.picker")
        }
        .padding(.top, 20)
        .padding(.bottom, 12)
    }

    private let fieldShape = RoundedRectangle(cornerRadius: 12)

    private var formattedDate: String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: hatchDate)
        return String(format: "%04d.%02d.%02d", components.year ?? 2024, components.month ?? 7, components.day ?? 12)
    }

    private var ageDescription: String {
        let referenceDate = Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 20)) ?? .now
        let components = Calendar.current.dateComponents([.year, .month], from: hatchDate, to: referenceDate)
        return "생후 \(max(0, components.year ?? 0))년 \(max(0, components.month ?? 0))개월"
    }

    private var morphCount: Int {
        morph == "탠저린 · 꼬리 재생" ? 9 : morph.count
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !species.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && (Int(feedingInterval) ?? 0) > 0
    }

    private func field<Content: View>(
        title: String,
        required: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 3) {
                // Figma에서 필수 항목 이름만 12pt다.
                Text(title)
                    .font(.custom("Jua", size: required ? 12 : 11, relativeTo: .caption))
                    .foregroundStyle(secondary)
                    .frame(minHeight: required ? 16 : 14)
                if required {
                    Text("필수")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .tracking(-0.1)
                        .foregroundStyle(ink)
                        .frame(minHeight: 14)
                }
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func editableField<Content: View>(
        title: String,
        required: Bool = false,
        count: Int,
        limit: Int,
        @ViewBuilder content: () -> Content
    ) -> some View {
        field(title: title, required: required) {
            content()
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(ink)
                .padding(.horizontal, 17)
                .frame(height: fieldHeight)
                .figmaGlass(in: fieldShape, from: 0.94, to: 0.64)

            HStack {
                Spacer()
                Text("\(count)/\(limit)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("creatureEdit.\(title == "이름" ? "name" : "morph").count")
            }
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private enum Input: Hashable {
        case name
        case morph
        case feedingInterval
        case memo
    }

    private enum Sex: String, CaseIterable, Identifiable {
        case male = "male"
        case female = "female"
        case unknown = "unknown"

        var id: String { rawValue }

        var title: String {
            switch self {
            case .male: "수컷"
            case .female: "암컷"
            case .unknown: "미구분"
            }
        }
    }
}

private extension Color {
    init(creatureEditHex hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
