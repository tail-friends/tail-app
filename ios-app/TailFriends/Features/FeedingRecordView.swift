import SwiftUI
import UIKit

struct FeedingRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isMemoFocused: Bool

    @State private var selectedRecordType: FeedingRecordType
    @State private var selectedFood = FeedingFood.cricket
    @State private var quantity = ProcessInfo.processInfo.arguments.contains("--preview-feeding-refusal") ? 0 : 5
    @State private var quantityBeforeRefusal = 5
    @State private var didNotEat = ProcessInfo.processInfo.arguments.contains("--preview-feeding-refusal")
    @State private var memo = "잘 받아먹음"
    @State private var moltStatus = MoltStatus.complete
    @State private var retainedAreas: Set<MoltRetainedArea> = [.toe, .tailTip]
    @State private var moltDate = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2026, month: 10, day: 20, hour: 9, minute: 12)
    ) ?? .now
    @State private var weightDate = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2026, month: 10, day: 20, hour: 9, minute: 12)
    ) ?? .now
    @State private var weightInput = "53.4"
    @State private var moltMemo = "발가락 허물은 미온수로 불려서 제거"
    @State private var isRecordDatePickerPresented = false
    @State private var isRecordCompletionPreviewVisible = false
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""
    @State private var sheetDragOffset: CGFloat = 0
    @State private var isSheetPresented = true
    @State private var isSheetClosing = false
    @State private var stableFullHeight: CGFloat?
    @State private var stableTopInset: CGFloat?
    @State private var stableBottomInset: CGFloat?
    @State private var keyboardFrameInScreen: CGRect?
    private let showsSaveFailure: Bool

    init(
        initialRecordIsWeight: Bool = ProcessInfo.processInfo.arguments.contains("--preview-weight-record"),
        initialRecordIsMolting: Bool = false,
        showsSaveFailure: Bool = false
    ) {
        self.showsSaveFailure = showsSaveFailure
        _selectedRecordType = State(
            initialValue: initialRecordIsMolting ? .molting : initialRecordIsWeight ? .weight : .feeding
        )
    }

    var body: some View {
        GeometryReader { geometry in
            let measuredTopInset = geometry.safeAreaInsets.top
            let measuredBottomInset = geometry.safeAreaInsets.bottom
            let measuredFullHeight = geometry.size.height + measuredTopInset + measuredBottomInset
            let fullHeight = stableFullHeight ?? measuredFullHeight
            let topInset = stableTopInset ?? measuredTopInset
            let bottomInset = stableBottomInset ?? measuredBottomInset
            let sheetTopOffset: CGFloat = selectedRecordType == .weight ? 173 : 293
            let sheetHeight = max(500, fullHeight - sheetTopOffset)

            ZStack(alignment: .bottom) {
                if isRecordCompletionPreviewVisible {
                    HomeView(
                        showsMoltSavePreview: true,
                        moltPreviewTopInset: topInset,
                        onMoltSavePreviewUndo: { isRecordCompletionPreviewVisible = false }
                    )
                } else {
                    homeBackdrop(topInset: topInset, size: CGSize(width: geometry.size.width, height: fullHeight))

                    if isSheetPresented {
                        sheet(
                            bottomInset: bottomInset,
                            dismissalDistance: fullHeight,
                            backdropTopInset: topInset,
                            backdropSize: CGSize(width: geometry.size.width, height: fullHeight),
                            backdropVerticalOffset: fullHeight - sheetHeight
                        )
                            .frame(height: sheetHeight)
                            .frame(maxWidth: .infinity)
                            .offset(y: sheetDragOffset)
                    }
                }
            }
            .frame(width: geometry.size.width, height: fullHeight)
            .offset(y: -topInset)
            .onAppear {
                if stableFullHeight == nil {
                    stableFullHeight = measuredFullHeight
                    stableTopInset = measuredTopInset
                    stableBottomInset = measuredBottomInset
                }
            }
            .onChange(of: didNotEat) { _, isNotEating in
                if isNotEating {
                    quantityBeforeRefusal = quantity > 0 ? quantity : quantityBeforeRefusal
                    quantity = 0
                } else {
                    quantity = quantityBeforeRefusal
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
                guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
                    return
                }

                keyboardFrameInScreen = keyboardFrame
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardFrameInScreen = nil
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") {
                    isMemoFocused = false
                }
                .accessibilityIdentifier("feeding.memo.done")
            }
        }
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
        .sheet(isPresented: $isRecordDatePickerPresented) {
            recordDatePicker
                .presentationDetents([.height(390)])
                .presentationDragIndicator(.visible)
        }
        .preferredColorScheme(.light)
    }

    private func homeBackdrop(topInset: CGFloat, size: CGSize) -> some View {
        ZStack(alignment: .top) {
            Image("home_background")
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Text("욱")
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(FeedingPalette.forest, in: Circle())
                        .overlay { Circle().strokeBorder(.white, lineWidth: 1) }
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("10월 20일 화요일")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(FeedingPalette.secondary)
                        Text("욱이의 하루")
                            .font(.custom("Jua", size: 20, relativeTo: .title2))
                            .foregroundStyle(FeedingPalette.forest)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "bell")
                        .font(.system(size: 16))
                        .foregroundStyle(FeedingPalette.forest)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 24)
                .padding(.top, topInset + 4)

                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("욱이")
                            .font(.custom("Jua", size: 18, relativeTo: .title3))
                            .foregroundStyle(FeedingPalette.primary)
                        Text("레오파드 게코 · 2살 3개월")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(FeedingPalette.secondary)
                    }

                    Spacer(minLength: 0)

                    Text("조금 출출해요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(FeedingPalette.primary)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 36)
                        .background(.white.opacity(0.55), in: Capsule())
                }
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 196, alignment: .topLeading)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(.white.opacity(0.86), lineWidth: 1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)

                Spacer(minLength: 0)
            }

            Color(feedingHex: 0x2F6B57)
                .opacity(0.18)
                .accessibilityHidden(true)
        }
        .frame(width: size.width, height: size.height)
        .accessibilityHidden(true)
    }

    private func sheet(
        bottomInset: CGFloat,
        dismissalDistance: CGFloat,
        backdropTopInset: CGFloat,
        backdropSize: CGSize,
        backdropVerticalOffset: CGFloat
    ) -> some View {
        VStack(spacing: 0) {
            dragHandle(dismissalDistance: dismissalDistance)

            sheetHeader {
                dismissSheet(distance: dismissalDistance)
            }
                .padding(.vertical, 20)

            ScrollViewReader { scrollProxy in
                GeometryReader { scrollGeometry in
                    let scrollFrame = scrollGeometry.frame(in: .global)
                    let keyboardInset = keyboardOverlap(with: scrollFrame)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            recordTypeControl
                            if selectedRecordType == .molting {
                                moltStatusSection
                                retainedAreasSection
                                moltDateRow
                                memoSection(text: $moltMemo, identifier: "feeding.molting.memo", usesGlassStyle: true)
                                    .id("feeding.memo.focus-target")
                            } else if selectedRecordType == .weight {
                                weightDisplay
                                weightKeypad
                                weightDateRow
                            } else {
                                foodSection
                                quantitySection
                                notEatenSection
                                memoSection(text: $memo, identifier: "feeding.memo", usesGlassStyle: true)
                                    .id("feeding.memo.focus-target")
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, selectedRecordType == .feeding ? max(12, scrollGeometry.size.height - keyboardInset) : 12)
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        Color.clear
                            .frame(height: keyboardInset)
                            .accessibilityHidden(true)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .accessibilityIdentifier("feeding.scroll")
                    .onChange(of: isMemoFocused) { _, isFocused in
                        guard isFocused else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            scrollProxy.scrollTo("feeding.memo.focus-target", anchor: .top)
                        }
                    }
                    .onChange(of: keyboardInset) { _, inset in
                        guard isMemoFocused, inset > 0 else { return }
                        DispatchQueue.main.async {
                            withAnimation(.easeOut(duration: 0.2)) {
                                scrollProxy.scrollTo("feeding.memo.focus-target", anchor: .top)
                            }
                        }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                        guard isMemoFocused else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            scrollProxy.scrollTo("feeding.memo.focus-target", anchor: .top)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            saveAction
                .overlay(alignment: .top) {
                    if showsSaveFailure {
                        FailureToast(
                            message: "저장하지 못했어요 · 연결을 확인하고 다시 눌러 주세요",
                            identifier: "feeding.saveFailureToast"
                        )
                        .offset(y: -46)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, max(12, bottomInset + 1))
        }
        .background {
            GeometryReader { backgroundGeometry in
                ZStack(alignment: .topLeading) {
                    homeBackdrop(topInset: backdropTopInset, size: backdropSize)
                        .blur(radius: 18)
                        .offset(y: -backdropVerticalOffset)

                    Group {
                        if selectedRecordType != .feeding {
                            Color.white
                        } else {
                            LinearGradient(
                                colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .frame(width: backgroundGeometry.size.width, height: backgroundGeometry.size.height)
                }
                .frame(
                    width: backgroundGeometry.size.width,
                    height: backgroundGeometry.size.height,
                    alignment: .topLeading
                )
                .clipped()
                .clipShape(UnevenRoundedRectangle(
                    topLeadingRadius: 32,
                    topTrailingRadius: 32,
                    style: .continuous
                ))
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private func keyboardOverlap(with viewFrame: CGRect) -> CGFloat {
        guard let keyboardFrameInScreen else { return 0 }
        let intersection = viewFrame.intersection(keyboardFrameInScreen)
        guard !intersection.isNull, intersection.height.isFinite else { return 0 }
        return max(0, intersection.height)
    }

    private func dragHandle(dismissalDistance: CGFloat) -> some View {
        Capsule()
            .fill(FeedingPalette.handle)
            .frame(width: 32, height: 4)
            .padding(.top, 13)
            .frame(maxWidth: .infinity)
            .frame(height: 17, alignment: .top)
            .overlay(alignment: .top) {
                Color.clear
                    .frame(width: 120, height: 44)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("기록 추가 화면 핸들")
                    .accessibilityIdentifier("feeding.sheet.handle")
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 8, coordinateSpace: .global)
                            .onChanged { value in
                                sheetDragOffset = max(0, value.translation.height)
                            }
                            .onEnded { value in
                                if value.translation.height >= 110 {
                                    dismissSheet(distance: dismissalDistance)
                                } else {
                                    withAnimation(.interactiveSpring(response: 0.32, dampingFraction: 0.86)) {
                                        sheetDragOffset = 0
                                    }
                                }
                            }
                    )
            }
    }

    private func dismissSheet(distance: CGFloat) {
        guard isSheetPresented, !isSheetClosing else { return }
        isSheetClosing = true
        isMemoFocused = false

        withAnimation(.easeInOut(duration: 0.28)) {
            sheetDragOffset = distance
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isSheetPresented = false
            dismiss()
        }
    }

    private func sheetHeader(onClose: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("기록 추가")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .frame(minHeight: 22)
                    .foregroundStyle(FeedingPalette.primary)
                    .accessibilityAddTraits(.isHeader)

                Text("욱이 · 10월 20일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .frame(minHeight: 14)
                    .foregroundStyle(FeedingPalette.tertiary)
            }

            Spacer(minLength: 0)

            Button {
                onClose()
            } label: {
                Image("icon_close_16")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.82), in: Circle())
                    .overlay { Circle().strokeBorder(.white, lineWidth: 1) }
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("feeding.close")
            .padding(-4)
        }
        .padding(.horizontal, 24)
    }

    private var recordTypeControl: some View {
        HStack(spacing: 0) {
            ForEach(FeedingRecordType.allCases) { type in
                let isSelected = selectedRecordType == type

                Button {
                    isMemoFocused = false
                    if type == .feeding {
                        selectedRecordType = .feeding
                    } else if type == .molting {
                        selectedRecordType = .molting
                    } else if type == .weight {
                        selectedRecordType = .weight
                    } else {
                        noticeTitle = "준비 중"
                        noticeMessage = "\(type.title) 기록은 준비 중이에요."
                        isNoticePresented = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(type.iconName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 15, height: 15)
                            .accessibilityHidden(true)
                        Text(type.title)
                            .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                    }
                    .foregroundStyle(isSelected ? FeedingPalette.primary : FeedingPalette.secondary)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background {
                        if isSelected {
                            selectedCapsule
                        }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(type.title)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("feeding.type.\(type.rawValue)")
            }
        }
        .padding(.horizontal, 4)
        .background { glassBackground(Capsule()) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feeding.typePicker")
    }

    private var selectedCapsule: some View {
        Capsule()
            .fill(.white)
            .overlay { Capsule().strokeBorder(Color(feedingHex: 0xE6E1D6).opacity(0.9), lineWidth: 1) }
            .shadow(color: FeedingPalette.moltShadow.opacity(0.06), radius: 1, x: 0, y: 1)
            .shadow(color: FeedingPalette.moltShadow.opacity(0.10), radius: 4, x: 0, y: 2)
    }

    private func glassBackground(_ shape: some InsettableShape) -> some View {
        shape
            .fill(LinearGradient(
                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .overlay { shape.strokeBorder(.white, lineWidth: 1) }
    }

    private var weightDisplay: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(weightInput.isEmpty ? "0" : weightInput)
                    .font(.custom("Jua", size: 40, relativeTo: .largeTitle))
                    .tracking(-1.2)
                    .foregroundStyle(FeedingPalette.primary)
                    .accessibilityIdentifier("feeding.weight.value")

                Text("g")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(FeedingPalette.secondary)
            }

            Text(weightHelperText)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(isWeightValid ? Color(feedingHex: 0x336B41) : FeedingPalette.tertiary)
                .accessibilityIdentifier("feeding.weight.helper")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 17)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feeding.weight.display")
    }

    private var weightKeypad: some View {
        let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [".", "0", "delete"]]
        return VStack(spacing: 6) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 6) {
                    ForEach(row, id: \.self) { key in
                        weightKey(key)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feeding.weight.keypad")
    }

    private func weightKey(_ key: String) -> some View {
        Button {
            applyWeightKey(key)
        } label: {
            Group {
                if key == "delete" {
                    Image(systemName: "delete.left")
                        .font(.system(size: 16, weight: .regular))
                } else {
                    Text(key)
                        .font(.custom("Jua", size: 18, relativeTo: .title3))
                }
            }
            .foregroundStyle(FeedingPalette.primary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(key == "delete" ? "삭제" : key == "." ? "소수점" : key)
        .accessibilityIdentifier("feeding.weight.key.\(key == "delete" ? "delete" : key == "." ? "decimal" : key)")
    }

    private var isWeightValid: Bool {
        guard let value = Double(weightInput) else { return false }
        return value > 0 && value <= 999.9 && !weightInput.hasSuffix(".")
    }

    private var weightHelperText: String {
        guard isWeightValid, let value = Double(weightInput) else { return "체중을 입력해 주세요" }
        let difference = value - 52.0
        let formattedDifference = String(format: "%+.1f", locale: Locale(identifier: "en_US_POSIX"), difference)
        return "지난 측정보다 \(formattedDifference)g · 10월 13일 52.0g"
    }

    private func applyWeightKey(_ key: String) {
        if key == "delete" {
            guard !weightInput.isEmpty else { return }
            weightInput.removeLast()
            return
        }

        if key == "." {
            guard !weightInput.contains("."), weightInput.count < 5 else { return }
            weightInput = weightInput.isEmpty ? "0." : weightInput + "."
            return
        }

        guard key.count == 1, key.first?.isNumber == true else { return }
        let integerPart = weightInput.split(separator: ".", omittingEmptySubsequences: false).first ?? ""
        let fractionalPart = weightInput.split(separator: ".", omittingEmptySubsequences: false).dropFirst().first
        if weightInput.contains(".") {
            guard (fractionalPart?.count ?? 0) < 1, weightInput.count < 5 else { return }
        } else {
            guard integerPart.count < 3 else { return }
        }

        if weightInput == "0" {
            weightInput = key == "0" ? "0" : key
        } else {
            weightInput += key
        }
    }

    private var weightDateRow: some View {
        Button {
            isRecordDatePickerPresented = true
        } label: {
            HStack {
                Text("측정 시각")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(FeedingPalette.secondary)

                Spacer(minLength: 8)

                Text(weightDateLabel)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(FeedingPalette.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(FeedingPalette.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 49)
            .contentShape(Rectangle())
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("측정 시각, \(weightDateLabel), 변경")
        .accessibilityIdentifier("feeding.weight.date")
    }

    private var weightDateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "M월 d일 a h:mm"
        return formatter.string(from: weightDate)
    }

    private var moltStatusSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("탈피 상태")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .frame(minHeight: 14)
                .foregroundStyle(FeedingPalette.secondary)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 8) {
                ForEach(MoltStatus.allCases) { status in
                    let isSelected = moltStatus == status
                    Button {
                        moltStatus = status
                    } label: {
                        Text(status.title)
                            .font(.custom("Jua", size: isSelected ? 13 : 11, relativeTo: .subheadline))
                            .foregroundStyle(isSelected ? FeedingPalette.primary : FeedingPalette.tertiary)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 30)
                            .background(isSelected ? Color.white : Color(feedingHex: 0xF1EFEA), in: Capsule())
                            .overlay {
                                if isSelected {
                                    Capsule().strokeBorder(Color(feedingHex: 0xE6E1D6), lineWidth: 1)
                                }
                            }
                            .shadow(color: isSelected ? FeedingPalette.moltShadow.opacity(0.06) : .clear, radius: 2, x: 0, y: 1)
                            .shadow(color: isSelected ? FeedingPalette.moltShadow.opacity(0.10) : .clear, radius: 8, x: 0, y: 2)
                            .frame(minHeight: 44)
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -7)
                    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("feeding.molting.status.\(status.rawValue)")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var retainedAreasSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("남은 허물 확인 (부분 탈피 시)")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .frame(minHeight: 14)
                .foregroundStyle(FeedingPalette.secondary)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 8) {
                ForEach(MoltRetainedArea.allCases) { area in
                    let isSelected = retainedAreas.contains(area)
                    Button {
                        toggleRetainedArea(area)
                    } label: {
                        Text(area.title)
                            .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                            .foregroundStyle(isSelected ? FeedingPalette.primary : FeedingPalette.tertiary)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 30)
                            .background(isSelected ? Color.white : Color(feedingHex: 0xF1EFEA), in: Capsule())
                            .overlay {
                                if isSelected {
                                    Capsule().strokeBorder(Color(feedingHex: 0xE6E1D6), lineWidth: 1)
                                }
                            }
                            .shadow(color: isSelected ? FeedingPalette.moltShadow.opacity(0.06) : .clear, radius: 2, x: 0, y: 1)
                            .shadow(color: isSelected ? FeedingPalette.moltShadow.opacity(0.10) : .clear, radius: 8, x: 0, y: 2)
                            .frame(minHeight: 44)
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -7)
                    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("feeding.molting.area.\(area.rawValue)")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func toggleRetainedArea(_ area: MoltRetainedArea) {
        if retainedAreas.contains(area) {
            retainedAreas.remove(area)
        } else if area == .none {
            retainedAreas = [.none]
        } else {
            retainedAreas.remove(.none)
            retainedAreas.insert(area)
        }
    }

    private var moltDateRow: some View {
        Button {
            isMemoFocused = false
            isRecordDatePickerPresented = true
        } label: {
            HStack {
                Text("날짜")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(FeedingPalette.secondary)

                Spacer(minLength: 8)

                Text(moltDateLabel)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(FeedingPalette.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(FeedingPalette.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 49)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.92), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("날짜, \(moltDateLabel), 변경")
        .accessibilityIdentifier("feeding.molting.date")
    }

    private var moltDateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "M월 d일 a h:mm"
        return formatter.string(from: moltDate)
    }

    private var recordDatePicker: some View {
        VStack(spacing: 10) {
            HStack {
                Text(selectedRecordType == .weight ? "측정 시각" : "날짜와 시간")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(FeedingPalette.primary)
                Spacer()
                Button("완료") { isRecordDatePickerPresented = false }
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .accessibilityIdentifier(selectedRecordType == .weight ? "feeding.weight.date.done" : "feeding.molting.date.done")
            }
            .padding(.horizontal, 20)

            DatePicker("날짜와 시간", selection: selectedRecordDate, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.wheel)
                .labelsHidden()
                .tint(FeedingPalette.forest)
                .accessibilityIdentifier(selectedRecordType == .weight ? "feeding.weight.datePicker" : "feeding.molting.datePicker")
                .padding(.horizontal, 8)
        }
        .padding(.top, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FeedingPalette.sheet.ignoresSafeArea())
    }

    private var selectedRecordDate: Binding<Date> {
        Binding(
            get: { selectedRecordType == .weight ? weightDate : moltDate },
            set: { newDate in
                if selectedRecordType == .weight {
                    weightDate = newDate
                } else {
                    moltDate = newDate
                }
            }
        )
    }

    private var foodSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("먹이")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .frame(minHeight: 14)
                .foregroundStyle(FeedingPalette.secondary)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 8) {
                ForEach(FeedingFood.allCases) { food in
                    let isSelected = selectedFood == food

                    Button {
                        isMemoFocused = false
                        selectedFood = food
                    } label: {
                        Text(food.title)
                            .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                            .foregroundStyle(isSelected ? FeedingPalette.primary : FeedingPalette.secondary)
                            .padding(.horizontal, isSelected ? 13 : 15)
                            .frame(minHeight: 30)
                            .background {
                                if isSelected {
                                    selectedCapsule
                                } else {
                                    glassBackground(Capsule())
                                }
                            }
                            .frame(minWidth: 45, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, -7)
                    .accessibilityLabel(food.title)
                    .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                    .accessibilityIdentifier("feeding.food.\(food.rawValue)")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(didNotEat)
        .opacity(didNotEat ? 0.4 : 1)
    }

    private var quantitySection: some View {
        HStack(spacing: 14) {
            Text("수량")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(FeedingPalette.primary)

            Spacer(minLength: 0)

            Button {
                quantity = max(0, quantity - 1)
            } label: {
                Image("feeding_quantity_minus")
                    .resizable()
                    .frame(width: 12, height: 12)
                    .frame(width: 30, height: 30)
                    .background(.white, in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(-7)
            .accessibilityLabel("수량 줄이기")
            .accessibilityIdentifier("feeding.quantity.decrease")

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(quantity)")
                    .font(.custom("Jua", size: 16, relativeTo: .body))
                    .tracking(-0.3)
                    .accessibilityIdentifier("feeding.quantity.value")
                Text("마리")
                    .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                    .foregroundStyle(FeedingPalette.secondary)
            }
            .foregroundStyle(FeedingPalette.primary)
            .fixedSize()

            Button {
                quantity += 1
            } label: {
                Image("feeding_quantity_plus")
                    .resizable()
                    .frame(width: 12, height: 12)
                    .frame(width: 30, height: 30)
                    .background(.white, in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(-7)
            .accessibilityLabel("수량 늘리기")
            .accessibilityIdentifier("feeding.quantity.increase")
        }
        .padding(.leading, 19)
        .padding(.trailing, 11)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background { glassBackground(RoundedRectangle(cornerRadius: 22, style: .continuous)) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("feeding.quantity")
        .disabled(didNotEat)
        .opacity(didNotEat ? 0.4 : 1)
    }

    private var notEatenSection: some View {
        Button {
            isMemoFocused = false
            didNotEat.toggle()
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("안 먹음")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .frame(minHeight: 19)
                        .foregroundStyle(FeedingPalette.primary)
                    Text(didNotEat ? "안 먹음으로 기록하면 수량은 0으로 저장돼요" : "체크하면 다음 급여일 계산에서 빠져요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(FeedingPalette.tertiary)
                        .frame(minHeight: 14)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("feeding.refusal.helper")
                }

                Spacer(minLength: 0)

                Image(didNotEat ? "batch_feeding_confirmation_switch_on" : "batch_feeding_confirmation_switch_off")
                    .resizable()
                    .frame(width: 40, height: 24)
                    .accessibilityHidden(true)
            }
            .padding(.leading, 19)
            .padding(.trailing, 13)
            .frame(maxWidth: .infinity, minHeight: 59)
            .background { glassBackground(RoundedRectangle(cornerRadius: 22, style: .continuous)) }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("안 먹음")
        .accessibilityValue(didNotEat ? "켬" : "끔")
        .accessibilityAddTraits(didNotEat ? .isSelected : [])
        .accessibilityIdentifier("feeding.notEaten")
    }

    private func memoSection(text: Binding<String>, identifier: String, usesGlassStyle: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("메모")
                .font(.custom("Jua", size: usesGlassStyle ? 12 : 11, relativeTo: .caption))
                .frame(minHeight: 16)
                .foregroundStyle(FeedingPalette.secondary)
                .accessibilityAddTraits(.isHeader)

            TextField("메모를 입력해 주세요", text: text, axis: .vertical)
                .lineLimit(1...4)
                .font(.custom("Jua", size: usesGlassStyle ? 13 : 14, relativeTo: .body))
                .foregroundStyle(FeedingPalette.primary)
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($isMemoFocused)
                .onSubmit { isMemoFocused = false }
                .accessibilityLabel("메모")
                .accessibilityIdentifier(identifier)
                .onChange(of: text.wrappedValue) { _, newValue in
                    if newValue.count > 300 {
                        text.wrappedValue = String(newValue.prefix(300))
                    }
                }
                .padding(.trailing, isMemoFocused && !text.wrappedValue.isEmpty ? 44 : 0)
                .frame(maxWidth: .infinity, minHeight: usesGlassStyle ? 48 : 54)
                .overlay(alignment: .trailing) {
                    if isMemoFocused && !text.wrappedValue.isEmpty {
                        Button {
                            text.wrappedValue = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(FeedingPalette.secondary.opacity(0.72))
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("메모 지우기")
                        .accessibilityIdentifier("\(identifier).clear")
                        .zIndex(1)
                    }
                }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: usesGlassStyle ? 48 : 54)
            .background {
                if usesGlassStyle {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(LinearGradient(
                                    colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(.white.opacity(0.92), lineWidth: 1)
                        }
                } else {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white.opacity(0.94))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(.white, lineWidth: 1)
                        }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var saveAction: some View {
        Button {
            isMemoFocused = false
            if selectedRecordType == .molting || selectedRecordType == .weight || didNotEat {
                isRecordCompletionPreviewVisible = true
            } else {
                noticeTitle = "저장 미리보기"
                noticeMessage = "입력한 기록은 이 미리보기에서만 유지되며 실제로 저장되지 않습니다."
                isNoticePresented = true
            }
        } label: {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(FeedingPalette.forest, in: Capsule())
                .shadow(color: Color(feedingHex: 0x14120F).opacity(0.18), radius: 10, x: 0, y: 8)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(selectedRecordType == .weight && !isWeightValid)
        .accessibilityIdentifier("feeding.save")
    }
}

private enum FeedingRecordType: String, CaseIterable, Identifiable {
    case feeding
    case molting
    case weight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feeding: "급여"
        case .molting: "탈피"
        case .weight: "체중"
        }
    }

    var symbol: String {
        switch self {
        case .feeding: "ladybug.fill"
        case .molting: "square.3.layers.3d"
        case .weight: "scalemass.fill"
        }
    }

    var iconName: String {
        switch self {
        case .feeding: "icon/feed"
        case .molting: "icon/shed"
        case .weight: "icon/weight"
        }
    }
}

private enum MoltStatus: String, CaseIterable, Identifiable {
    case complete
    case partial
    case blueStage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .complete: "완전 탈피"
        case .partial: "부분 탈피"
        case .blueStage: "블루 단계"
        }
    }
}

private enum MoltRetainedArea: String, CaseIterable, Identifiable, Hashable {
    case toe
    case tailTip
    case eye
    case none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .toe: "발가락"
        case .tailTip: "꼬리 끝"
        case .eye: "눈"
        case .none: "없음"
        }
    }
}

private enum FeedingFood: String, CaseIterable, Identifiable {
    case cricket
    case mealworm
    case dubia
    case superworm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cricket: "귀뚜라미"
        case .mealworm: "밀웜"
        case .dubia: "두비아"
        case .superworm: "슈퍼웜"
        }
    }
}

private enum FeedingPalette {
    static let sheet = Color(feedingHex: 0xFAF7F0)
    static let primary = Color(feedingHex: 0x2B2A26)
    static let secondary = Color(feedingHex: 0x6B675E)
    static let tertiary = Color(feedingHex: 0x736E65)
    static let forest = Color(feedingHex: 0x2F6B57)
    static let card = Color.white.opacity(0.82)
    static let controlTrack = Color.white.opacity(0.42)
    static let unselectedChip = Color.white.opacity(0.54)
    static let toggleTrack = Color(feedingHex: 0xE3DED3)
    static let handle = Color(feedingHex: 0xE4DED2)
    static let shadow = Color(feedingHex: 0x3D3329).opacity(0.14)
    static let moltShadow = Color(feedingHex: 0x3D2E1F)
}

private extension Color {
    init(feedingHex hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
