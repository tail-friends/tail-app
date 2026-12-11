import SwiftUI

struct CreatureDetailFeedingFormView: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isMemoFocused: Bool
    var onBack: (() -> Void)? = nil
    private let creatureAgeDescription: String

    @State private var selectedFood = "귀뚜라미"
    @State private var quantity = 50
    @State private var quantityBeforeRefusal = 50
    @State private var didNotEat = false
    @State private var memo = "잘 받아먹음"
    @State private var selectedDate = Calendar.current.date(from: DateComponents(year: 2025, month: 10, day: 20)) ?? .now
    @State private var isDatePickerPresented = false
    @State private var isCleaningRecordPresented: Bool
    @State private var isEnvironmentRecordPresented: Bool
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""
    @State private var recentRecords = CreatureRecord.previewRecords

    private let categories: [(title: String, image: String)] = [
        ("급여", "creature_detail_category_feeding"),
        ("탈피", "creature_detail_category_molting"),
        ("체중", "creature_detail_category_weight"),
        ("청소", "creature_detail_category_cleaning"),
        ("환경", "creature_detail_category_environment")
    ]
    private let foodOptions = ["귀뚜라미", "밀웜", "듀비아"]
    private let managementItems: [(title: String, image: String)] = [
        ("성장 앨범", "creature_detail_manage_camera"),
        ("합사 보기", "creature_detail_manage_home"),
        ("번식 기록", "creature_detail_manage_egg"),
        ("쿨링(휴면) 모드", "creature_detail_manage_thermo")
    ]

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
        _quantity = State(initialValue: startsWithRefusal ? 0 : 50)
        _memo = State(initialValue: startsWithRefusal ? "" : "잘 받아먹음")
    }

    var body: some View {
        ZStack {
            DetailPalette.canvas.ignoresSafeArea()

            Image("home_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroCard
                    creatureSummary
                    metricsCard
                    categoryPicker
                    feedingForm
                    weightChart
                    recentRecordSection
                    managementSection
                }
                .padding(.top, 0)
                .padding(.bottom, 28)
                .padding(.horizontal, 24)
                .frame(maxWidth: 390)
                .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("creatureDetail.scroll")
        }
        .preferredColorScheme(.light)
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

    private var heroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(DetailPalette.photoPlaceholder)

            Image("creature_detail_photo_placeholder")
                .resizable()
                .frame(width: 28, height: 24)
                .accessibilityHidden(true)

            HStack {
                Button {
                    if let onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(DetailPalette.primary)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("creatureDetail.back")

                Spacer()

                Button {
                    showNotice(title: "수정 미리보기", message: "친구 정보 수정은 준비 중이에요.")
                } label: {
                    Text("수정")
                        .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                        .foregroundStyle(DetailPalette.sand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetail.edit")
            }
            .frame(width: 318, height: 36)
            .position(x: 11 + 159, y: 11 + 18)

            speechBubble
                .padding(.leading, 175)
                .padding(.top, 73)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Button {
                showNotice(title: "테마 미리보기", message: "사육장 테마 선택은 준비 중이에요.")
            } label: {
                Text("사막 · 평소")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(DetailPalette.sand)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .opacity(0.45)
            .padding(.leading, 11)
            .padding(.top, 185)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.78), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.hero")
    }

    private var speechBubble: some View {
        Text("오늘 밥 먹는 날!")
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(DetailPalette.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(Capsule().fill(DetailPalette.bubbleGradient))
            }
            .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
            .shadow(color: DetailPalette.softShadow, radius: 8, x: 0, y: 3)
            .accessibilityIdentifier("creatureDetail.hero.speechBubble")
    }

    private var creatureSummary: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 5) {
                Text("욱이")
                    .font(.custom("Jua", size: 20, relativeTo: .title2))
                    .foregroundStyle(DetailPalette.primary)
                    .accessibilityAddTraits(.isHeader)

                Text("레오파드 게코 · 탠저린 · 수컷 · 생후 \(creatureAgeDescription)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(DetailPalette.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("creatureDetail.description")
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 48)
    }

    private var metricsCard: some View {
        HStack(spacing: 0) {
            metric(title: "다음 급여", value: "오늘", detail: "4일 주기", identifier: "feeding")
            metricDivider
            metric(title: "마지막 탈피", value: "12일 전", detail: "평균 21일", identifier: "molting")
            metricDivider
            metric(title: "체중", value: "53.4g", detail: "+1.4g", identifier: "weight")
        }
        .padding(.vertical, 15)
        .frame(height: 101)
                .background {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(DetailPalette.glassGradient)
                        }
                }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.85), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.metrics")
    }

    private var metricDivider: some View {
        Rectangle()
            .fill(DetailPalette.divider)
            .frame(width: 1, height: 42)
            .accessibilityHidden(true)
    }

    private func metric(title: String, value: String, detail: String, identifier: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(DetailPalette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Text(value)
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .foregroundStyle(identifier == "feeding" ? DetailPalette.warning : DetailPalette.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(DetailPalette.tertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("creatureDetail.metric.\(identifier)")
    }

    private var categoryPicker: some View {
        HStack(spacing: 2) {
            ForEach(categories, id: \.title) { category in
                Button {
                    if category.title == "청소" {
                        isMemoFocused = false
                        isCleaningRecordPresented = true
                        return
                    }
                    if category.title == "환경" {
                        isMemoFocused = false
                        isEnvironmentRecordPresented = true
                        return
                    }
                    guard category.title == "급여" else {
                        showNotice(title: "준비 중", message: "\(category.title) 기록은 준비 중이에요.")
                        return
                    }
                    isMemoFocused = false
                } label: {
                    VStack(spacing: 5) {
                        Image(category.image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 14, height: 14)
                            .accessibilityIdentifier("creatureDetail.category.icon.\(category.title)")
                        Text(category.title)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                    }
                    .foregroundStyle(category.title == "급여" ? DetailPalette.primary : DetailPalette.secondary)
                    .frame(maxWidth: .infinity, minHeight: 59)
                    .contentShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category.title)
                .accessibilityValue(category.title == "급여" ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("creatureDetail.category.\(category.title)")
            }
        }
        .padding(4)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(DetailPalette.glassGradient)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    }
                    .shadow(color: DetailPalette.softShadow, radius: 16, x: 0, y: 6)
            }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.categoryPicker")
    }

    private var feedingForm: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("급여 기록")
                    .font(.custom("Jua", size: 13, relativeTo: .headline))
                    .foregroundStyle(DetailPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("직전 기록으로 채웠어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(DetailPalette.tertiary)
            }
            .frame(height: 19)
            .padding(.top, 17)

            Button {
                isMemoFocused = false
                isDatePickerPresented = true
            } label: {
                HStack {
                    Text("날짜")
                        .font(.custom("Jua", size: 11, relativeTo: .subheadline))
                        .foregroundStyle(DetailPalette.secondary)
                    Spacer()
                    Text(dateLabel)
                        .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                        .foregroundStyle(DetailPalette.primary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(DetailPalette.tertiary)
                }
                .frame(height: 19)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("creatureDetail.date")
            .padding(.top, 14)

            VStack(alignment: .leading, spacing: 3) {
                Text("먹이 종류")
                    .font(.custom("Jua", size: 11, relativeTo: .subheadline))
                    .foregroundStyle(DetailPalette.secondary)

                HStack(spacing: 8) {
                    ForEach(foodOptions, id: \.self) { food in
                        let isSelected = food == selectedFood
                        Button {
                            isMemoFocused = false
                            selectedFood = food
                        } label: {
                            foodChip(food, selected: isSelected)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(food)
                        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                        .accessibilityIdentifier("creatureDetail.food.\(food)")
                    }
                }
            }
            .frame(height: 54, alignment: .topLeading)
            .padding(.top, 14)
            .opacity(didNotEat ? 0.4 : 1)

            HStack(spacing: 10) {
                Text("개수")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(DetailPalette.secondary)
                Spacer()
                countButton(symbol: "minus", label: "개수 줄이기", identifier: "creatureDetail.quantity.decrease", isDisabled: didNotEat) {
                    quantity = max(0, quantity - 1)
                }
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(quantity)")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .accessibilityIdentifier("creatureDetail.quantity.value")
                    Text("마리")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                }
                .foregroundStyle(DetailPalette.primary)
                .fixedSize()
                countButton(symbol: "plus", label: "개수 늘리기", identifier: "creatureDetail.quantity.increase", isDisabled: didNotEat) {
                    quantity += 1
                }
            }
            .padding(.horizontal, 0)
            .frame(maxWidth: .infinity)
            .frame(height: 28)
            .padding(.top, 14)
            .opacity(didNotEat ? 0.4 : 1)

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
                HStack(spacing: 10) {
                    Image(systemName: didNotEat ? "checkmark.square.fill" : "square")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(didNotEat ? DetailPalette.forest : DetailPalette.tertiary)
                    Text("안 먹음")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(DetailPalette.primary)
                    Spacer()
                }
                .frame(height: 19)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("안 먹음")
            .accessibilityValue(didNotEat ? "켬" : "끔")
            .accessibilityIdentifier("creatureDetail.notEaten")
            .padding(.top, 14)

            Text("안 먹음으로 저장하면 개수는 0이 되고 다음 급여일 계산에서 빠져요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(DetailPalette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(height: 14, alignment: .leading)
                .accessibilityIdentifier("creatureDetail.refusal.helper")
                .padding(.top, 14)

            ZStack(alignment: .leading) {
                TextField("메모 (선택)", text: $memo, axis: .vertical)
                    .lineLimit(1...4)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(DetailPalette.primary)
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
                                    .foregroundStyle(DetailPalette.secondary.opacity(0.72))
                                    .frame(width: 36, height: 36)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("메모 지우기")
                            .accessibilityIdentifier("creatureDetail.memo.clear")
                            .zIndex(1)
                        }
                    }
                    .padding(.horizontal, 13)
                    .background(.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(DetailPalette.line, lineWidth: 1)
                    }
            }
            .padding(.top, 14)

            HStack(spacing: 10) {
                Button {
                    isMemoFocused = false
                    resetForm()
                } label: {
                    Text("취소")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(DetailPalette.secondary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(DetailPalette.control, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetail.cancel")

                Button {
                    isMemoFocused = false
                    showNotice(title: "저장 미리보기", message: "입력한 기록은 이 화면 미리보기에서만 유지되며 실제로 저장되지 않습니다.")
                } label: {
                    Text("저장")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(DetailPalette.forest, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetail.save")
            }
            .padding(.top, 14)
        }
        .padding(.horizontal, 17)
        .padding(.bottom, 17)
        .frame(height: 375)
        .background(DetailPalette.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.feedingForm")
    }

    private func countButton(symbol: String, label: String, identifier: String, isDisabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(DetailPalette.primary)
                .frame(width: 28, height: 28)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }

    private func foodChip(_ food: String, selected: Bool) -> some View {
        Text(food)
            .font(.custom("Jua", size: 12, relativeTo: .subheadline))
            .foregroundStyle(selected ? DetailPalette.primary : DetailPalette.secondary)
            .padding(.horizontal, selected ? 12 : 14)
            .padding(.vertical, 7)
            .background {
                Capsule()
                    .fill(selected ? Color.white : .white.opacity(0.55))
                    .overlay {
                        if !selected {
                            Capsule().fill(DetailPalette.bubbleGradient)
                        }
                    }
            }
            .overlay(Capsule().strokeBorder(selected ? DetailPalette.line : .white, lineWidth: 1))
            .overlay(alignment: .top) {
                if !selected {
                    Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1).padding(.top, 1)
                }
            }
            .shadow(color: selected ? DetailPalette.shadow : .clear, radius: 4, x: 0, y: 2)
            .contentShape(Rectangle())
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

    private var weightChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("체중 변화")
                    .font(.custom("Jua", size: 13, relativeTo: .headline))
                    .foregroundStyle(DetailPalette.secondary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("최근 53.4g (+1.4g)")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(DetailPalette.secondary)
            }
            .frame(height: 19)

            ZStack(alignment: .topLeading) {
                Image("creature_detail_graph_upper_bound")
                    .resizable()
                    .frame(width: 304, height: 1)
                    .offset(y: 14)

                Image("creature_detail_graph_lower_bound")
                    .resizable()
                    .frame(width: 304, height: 1)
                    .offset(y: 104)

                Image("creature_detail_graph_curve")
                    .resizable()
                    .frame(width: 293.733, height: 85.8964)
                    .offset(x: 5.9, y: 13.6)

                Image("creature_detail_graph_endpoint_outline")
                    .resizable()
                    .frame(width: 16.69, height: 17)
                    .position(x: 298.9, y: 22.75)

                Image("creature_detail_graph_endpoint_dot")
                    .resizable()
                    .frame(width: 8.82581, height: 9)
                    .position(x: 298.9, y: 22.75)
            }
            .frame(width: 304, height: 120)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)

            HStack {
                Text("최소 41.0g · 5월")
                Spacer()
                Text("최대 53.4g · 10월 20일")
            }
            .font(.custom("Jua", size: 11, relativeTo: .caption2))
            .foregroundStyle(DetailPalette.tertiary)
            .frame(height: 14)
        }
        .padding(18)
        .frame(height: 211)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(DetailPalette.glassGradient)
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white, lineWidth: 1)
        }
        .shadow(color: DetailPalette.softShadow, radius: 16, x: 0, y: 6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("creatureDetail.weightChart")
    }

    private var recentRecordSection: some View {
        VStack(spacing: 20) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 13, relativeTo: .headline))
                    .foregroundStyle(DetailPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    showNotice(title: "최근 기록", message: "전체 기록 보기는 준비 중이에요.")
                } label: {
                    HStack(spacing: 4) {
                        Text("전체 보기")
                        Image(systemName: "chevron.right")
                    }
                    .font(.custom("Jua", size: 14, relativeTo: .caption))
                    .foregroundStyle(DetailPalette.secondary)
                    .frame(height: 24)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("creatureDetail.records.all")
            }
            .frame(height: 24)

            VStack(spacing: 0) {
                ForEach(recentRecords) { record in
                    HStack(spacing: 4) {
                        HStack(spacing: 14) {
                            Image(record.image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 16, height: 16)
                                .frame(width: 34, height: 34)
                                .background {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(DetailPalette.bubbleGradient)
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(.white, lineWidth: 1)
                                }
                                .accessibilityIdentifier("creatureDetail.record.icon.\(record.id)")
                            VStack(alignment: .leading, spacing: 3) {
                                Text(record.title)
                                    .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                                    .foregroundStyle(DetailPalette.primary)
                                    .accessibilityIdentifier("creatureDetail.record.title.\(record.id)")
                                Text(record.detail)
                                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                                    .foregroundStyle(DetailPalette.secondary)
                                    .accessibilityIdentifier("creatureDetail.record.detail.\(record.id)")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(record.date)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(DetailPalette.tertiary)
                        Button {
                            recentRecords.removeAll { $0.id == record.id }
                        } label: {
                            Image("creature_detail_recent_delete")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 10, height: 10)
                                .frame(width: 26, height: 26)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(record.title) 기록 삭제")
                        .accessibilityIdentifier("creatureDetail.record.delete.\(record.id)")
                    }
                    .padding(.leading, 16)
                    .padding(.trailing, 10)
                    .frame(height: 67)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("creatureDetail.record.row.\(record.id)")
                    if record.id != recentRecords.last?.id {
                        Divider().overlay(DetailPalette.line).padding(.leading, 32)
                    }
                }
            }
            .frame(height: 204)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(DetailPalette.glassGradient)
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white, lineWidth: 1)
            }
            .shadow(color: DetailPalette.softShadow, radius: 16, x: 0, y: 6)
        }
    }

    private var managementSection: some View {
        VStack(spacing: 20) {
            HStack {
                Text("관리")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(DetailPalette.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
            }
            .frame(height: 23)

            VStack(spacing: 0) {
                ForEach(Array(managementItems.enumerated()), id: \.offset) { item in
                    let index = item.offset
                    let title = item.element.title
                    let image = item.element.image
                    Button {
                        showNotice(title: "준비 중", message: "\(title)은 준비 중이에요.")
                    } label: {
                        HStack(spacing: 10) {
                            Image(image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18, height: 18)
                                .accessibilityIdentifier("creatureDetail.management.icon.\(index)")
                            Text(title)
                                .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                                .foregroundStyle(DetailPalette.primary)
                                .lineLimit(1)
                                .accessibilityIdentifier("creatureDetail.management.title.\(index)")
                            Spacer()
                            Text("준비 중")
                                .font(.custom("Jua", size: 10, relativeTo: .caption2))
                                .foregroundStyle(DetailPalette.secondary)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(DetailPalette.managementBadge, in: Capsule())
                                .accessibilityIdentifier("creatureDetail.management.badge.\(index)")
                            Image("creature_detail_manage_chevron")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 14, height: 14)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 48.75)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("creatureDetail.management.\(index)")
                    if index < 3 {
                        Divider().overlay(DetailPalette.line).padding(.leading, 14)
                    }
                }
            }
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(DetailPalette.glassGradient)
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white, lineWidth: 1)
            }
            .frame(height: 198)
            .shadow(color: DetailPalette.softShadow, radius: 16, x: 0, y: 6)
        }
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }

    private func resetForm() {
        selectedFood = "귀뚜라미"
        quantity = 50
        quantityBeforeRefusal = 50
        didNotEat = false
        memo = "잘 받아먹음"
        selectedDate = Calendar.current.date(from: DateComponents(year: 2025, month: 10, day: 20)) ?? .now
    }
}

private struct CreatureRecord: Identifiable {
    let id: String
    let image: String
    let title: String
    let detail: String
    let date: String

    static let previewRecords = [
        CreatureRecord(id: "weight-1020", image: "creature_detail_recent_weight", title: "체중", detail: "53.4g · +1.4g", date: "10.20"),
        CreatureRecord(id: "feeding-1016", image: "creature_detail_recent_feeding", title: "급여", detail: "귀뚜라미 5마리", date: "10.16"),
        CreatureRecord(id: "weight-1013", image: "creature_detail_recent_weight", title: "체중", detail: "52.0g · +0.5g", date: "10.13")
    ]
}

private enum DetailPalette {
    static let canvas = Color(detailHex: 0xFAF7F0)
    static let primary = Color(detailHex: 0x2B2A26)
    static let secondary = Color(detailHex: 0x6B675E)
    static let tertiary = Color(detailHex: 0x8B857A)
    static let sand = Color(detailHex: 0x555149)
    static let forest = Color(detailHex: 0x2F6B57)
    static let warning = Color(detailHex: 0x96570C)
    static let photoPlaceholder = Color(detailHex: 0xE4DDD3)
    static let glassGradient = LinearGradient(
        colors: [.white.opacity(0.78), .white.opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let bubbleGradient = LinearGradient(
        colors: [.white.opacity(0.94), .white.opacity(0.64)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let card = Color.white.opacity(0.82)
    static let control = Color.white.opacity(0.68)
    static let line = Color(detailHex: 0xE7E1D6)
    static let managementBadge = Color(detailHex: 0xF3EFE6)
    static let divider = Color(detailHex: 0xE7E1D6).opacity(0.8)
    static let clay = Color(detailHex: 0xB78E71)
    static let shadow = Color(detailHex: 0x3D3329).opacity(0.1)
    static let softShadow = Color(detailHex: 0x3D3329).opacity(0.08)
}

private extension Color {
    init(detailHex hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
