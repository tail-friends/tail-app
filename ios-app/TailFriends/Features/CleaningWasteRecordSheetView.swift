import SwiftUI

struct CleaningWasteRecordSheetView: View {
    @FocusState private var isMemoFocused: Bool

    let onClose: () -> Void

    @State private var selectedScope: CleaningWasteScope = .partial
    @State private var selectedCondition: CleaningWasteCondition = .normal
    @State private var memo = "은신처 이끼 교체"
    @State private var isSaveNoticePresented = false

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(red: 0.89, green: 0.86, blue: 0.81))
                .frame(width: 32, height: 4)
                .accessibilityHidden(true)

            header
                .padding(.top, 20)

            VStack(alignment: .leading, spacing: 0) {
                scopePicker
                conditionPicker
                    .padding(.top, 20)
                memoField
                    .padding(.top, 20)
            }
            .padding(.top, 20)

            Spacer(minLength: 0)

            saveButton
                .padding(.bottom, 34)
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .preferredColorScheme(.light)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("완료") { isMemoFocused = false }
                    .accessibilityIdentifier("cleaningWaste.memo.done")
            }
        }
        .alert("저장 미리보기", isPresented: $isSaveNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("저장 기능은 아직 연결되지 않았어요. 입력한 청소·배변 정보는 실제로 저장되지 않아요.")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(spacing: 0) {
                Text("청소 · 배변")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(CleaningWastePalette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("cleaningWaste.title")

                Text("욱이 · 10월 20일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CleaningWastePalette.secondary)
                    .accessibilityIdentifier("cleaningWaste.subtitle")
            }

            Spacer()

            Button {
                isMemoFocused = false
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(CleaningWastePalette.ink)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.72), in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("cleaningWaste.close")
        }
        .frame(maxWidth: .infinity)
    }

    private var scopePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("청소 범위")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CleaningWastePalette.secondary)
                .accessibilityIdentifier("cleaningWaste.scope.label")

            HStack(spacing: 0) {
                ForEach(CleaningWasteScope.allCases) { scope in
                    selectionButton(
                        title: scope.title,
                        isSelected: selectedScope == scope,
                        identifier: "cleaningWaste.scope.\(scope.rawValue)"
                    ) {
                        selectedScope = scope
                        isMemoFocused = false
                    }
                }
            }
            .padding(3)
            .background {
                ZStack {
                    Capsule().fill(.ultraThinMaterial)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                    Capsule().strokeBorder(.white, lineWidth: 1)
                }
            }
        }
    }

    private var conditionPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("배변 상태")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CleaningWastePalette.secondary)
                .accessibilityIdentifier("cleaningWaste.condition.label")

            HStack(spacing: 0) {
                ForEach(CleaningWasteCondition.allCases) { condition in
                    selectionButton(
                        title: condition.title,
                        isSelected: selectedCondition == condition,
                        identifier: "cleaningWaste.condition.\(condition.rawValue)"
                    ) {
                        selectedCondition = condition
                        isMemoFocused = false
                    }
                }
            }
            .padding(3)
            .background {
                ZStack {
                    Capsule().fill(.ultraThinMaterial)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                    Capsule().strokeBorder(.white, lineWidth: 1)
                }
            }

            Text("묽은 변이 2번 연속이면 건강 경고를 띄워요")
                .font(.custom("Jua", size: 10, relativeTo: .caption2))
                .foregroundStyle(CleaningWastePalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 0)
                .accessibilityIdentifier("cleaningWaste.condition.helper")
        }
    }

    private var memoField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("메모")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CleaningWastePalette.secondary)

            TextField("메모를 입력해 주세요", text: memoBinding, axis: .vertical)
                .lineLimit(1...3)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(CleaningWastePalette.ink)
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($isMemoFocused)
                .onSubmit { isMemoFocused = false }
                .onChange(of: memo) { _, value in
                    if value.count > 200 { memo = String(value.prefix(200)) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, minHeight: 47, alignment: .topLeading)
                .background {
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
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(.white.opacity(0.88), lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .accessibilityLabel("메모")
                .accessibilityIdentifier("cleaningWaste.memo")

            Text("\(memoDisplayCount)/200")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .foregroundStyle(CleaningWastePalette.tertiary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityIdentifier("cleaningWaste.memo.count")
        }
    }

    private var saveButton: some View {
        Button {
            isMemoFocused = false
            isSaveNoticePresented = true
        } label: {
            Text("저장")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(CleaningWastePalette.green, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("cleaningWaste.save")
    }

    private var memoDisplayCount: Int {
        memo == "은신처 이끼 교체" ? 8 : memo.count
    }

    private var memoBinding: Binding<String> {
        Binding(
            get: { memo },
            set: { memo = String($0.prefix(200)) }
        )
    }

    private func selectionButton(
        title: String,
        isSelected: Bool,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(isSelected ? CleaningWastePalette.ink : CleaningWastePalette.secondary)
                .frame(maxWidth: .infinity, minHeight: 32)
                .background(isSelected ? .white : CleaningWastePalette.control, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(isSelected ? CleaningWastePalette.line : .clear, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .shadow(color: isSelected ? CleaningWastePalette.shadow : .clear, radius: 3, x: 0, y: 2)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }
}

private enum CleaningWasteScope: String, CaseIterable, Identifiable {
    case partial
    case full

    var id: String { rawValue }

    var title: String {
        switch self {
        case .partial: "부분 · 배설물 치우기"
        case .full: "전체 · 바닥재 교체"
        }
    }
}

private enum CleaningWasteCondition: String, CaseIterable, Identifiable {
    case normal
    case soft
    case none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal: "정상"
        case .soft: "묽음"
        case .none: "없음"
        }
    }
}

private enum CleaningWastePalette {
    static let ink = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x26 / 255)
    static let secondary = Color(red: 0x6B / 255, green: 0x67 / 255, blue: 0x5E / 255)
    static let tertiary = Color(red: 0x8B / 255, green: 0x85 / 255, blue: 0x7A / 255)
    static let green = Color(red: 0x2F / 255, green: 0x6B / 255, blue: 0x57 / 255)
    static let line = Color(red: 0xE7 / 255, green: 0xE1 / 255, blue: 0xD6 / 255)
    static let control = Color(red: 0xF7 / 255, green: 0xF4 / 255, blue: 0xEE / 255)
    static let shadow = Color(red: 0x3D / 255, green: 0x33 / 255, blue: 0x29 / 255).opacity(0.08)
}
