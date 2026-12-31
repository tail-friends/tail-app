import SwiftUI

/// `figmaBottomSheet` 안에 놓는 청소·배변 기록(Figma 05-e).
struct CleaningWasteRecordSheetView: View {
    @FocusState private var isMemoFocused: Bool

    let onClose: () -> Void

    @State private var selectedScope: CleaningWasteScope = .partial
    @State private var selectedCondition: CleaningWasteCondition = .normal
    @State private var memo = "은신처 이끼 교체"
    @State private var isSaveNoticePresented = false

    var body: some View {
        FigmaSheetHeader(title: "청소 · 배변", subtitle: "욱이 · 10월 20일", idPrefix: "cleaningWaste") {
            isMemoFocused = false
            onClose()
        }

        VStack(alignment: .leading, spacing: 8) {
            caption("청소 범위")
                .accessibilityIdentifier("cleaningWaste.scope.label")
            FigmaSegmentedControl(
                options: CleaningWasteScope.allCases.map { ($0, $0.title, "cleaningWaste.scope.\($0.rawValue)") },
                selection: $selectedScope
            )
        }

        VStack(alignment: .leading, spacing: 8) {
            caption("배변 상태")
                .accessibilityIdentifier("cleaningWaste.condition.label")
            FigmaSegmentedControl(
                options: CleaningWasteCondition.allCases.map { ($0, $0.title, "cleaningWaste.condition.\($0.rawValue)") },
                selection: $selectedCondition
            )
            caption("묽은 변이 2번 연속이면 건강 경고를 띄워요", color: CreatureDetailStyle.tertiary)
                .accessibilityIdentifier("cleaningWaste.condition.helper")
        }

        memoField

        FigmaPrimaryButton(title: "저장", identifier: "cleaningWaste.save") {
            isMemoFocused = false
            isSaveNoticePresented = true
        }
        .onChange(of: selectedScope) { isMemoFocused = false }
        .onChange(of: selectedCondition) { isMemoFocused = false }
        .alert("저장 미리보기", isPresented: $isSaveNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("저장 기능은 아직 연결되지 않았어요. 입력한 청소·배변 정보는 실제로 저장되지 않아요.")
        }
    }

    private func caption(_ text: String, color: Color = CreatureDetailStyle.secondary) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(color)
            .frame(minHeight: 14)
    }

    private var memoField: some View {
        VStack(alignment: .leading, spacing: 6) {
            caption("메모")

            TextField("메모를 입력해 주세요", text: memoBinding, axis: .vertical)
                .lineLimit(1...3)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($isMemoFocused)
                .onSubmit { isMemoFocused = false }
                .onChange(of: memo) { _, value in
                    if value.count > 200 { memo = String(value.prefix(200)) }
                }
                .frame(minHeight: 19)
                .padding(.horizontal, 17)
                .padding(.vertical, 15)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64, isOnWhite: true)
                .accessibilityLabel("메모")
                .accessibilityIdentifier("cleaningWaste.memo")

            Text("\(memoDisplayCount)/200")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(maxWidth: .infinity, minHeight: 19, alignment: .trailing)
                .accessibilityIdentifier("cleaningWaste.memo.count")
        }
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
