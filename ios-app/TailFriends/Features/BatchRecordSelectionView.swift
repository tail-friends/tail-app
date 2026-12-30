import SwiftUI

struct BatchRecordSelectionView: View {
    private let onCancel: () -> Void

    @State private var selectedRows = BatchRecordSelectionRow.initialSelection
    @State private var noticeMessage: String?

    init(onCancel: @escaping () -> Void = {}) {
        self.onCancel = onCancel
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                BatchRecordSelectionPalette.canvas
                    .ignoresSafeArea()

                Image("batch_record_selection_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header

                        section(title: "지난 급여", count: "1") {
                            BatchRecordSelectionRowView(row: .leo, isSelected: selectedRows.contains(.leo)) {
                                toggle(.leo)
                            }
                        }

                        section(title: "오늘 급여", count: "2") {
                            selectableRows([.wook, .haru])
                        }

                        section(title: "오늘 일정", count: "2") {
                            selectableRows([.calcium, .uvb])
                        }

                        section(title: "건강 경고", count: "1") {
                            BatchRecordSelectionStaticRowView(row: .chito)
                        }

                        section(title: "완료", count: "1") {
                            BatchRecordSelectionStaticRowView(row: .sera)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 0)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    batchBar
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                        .padding(.bottom, 6)
                        .background {
                            LinearGradient(
                                colors: [BatchRecordSelectionPalette.canvas.opacity(0), BatchRecordSelectionPalette.canvas.opacity(0.94)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .ignoresSafeArea()
                        }
                }
            }
        }
        .preferredColorScheme(.light)
        .alert("예시 미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(BatchRecordSelectionPalette.tertiary)
                    .accessibilityIdentifier("batchRecord.date")

                Text("오늘 할 일")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(BatchRecordSelectionPalette.ink)
                    .accessibilityIdentifier("batchRecord.title")
            }

            Spacer(minLength: 8)

            Button(action: onCancel) {
                Text("취소")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(BatchRecordSelectionPalette.ink)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(.white.opacity(0.92), in: Capsule())
                    .overlay(Capsule().strokeBorder(BatchRecordSelectionPalette.separator.opacity(0.9), lineWidth: 1))
                    .shadow(color: Color(red: 61 / 255.0, green: 46 / 255.0, blue: 31 / 255.0).opacity(0.1), radius: 4, x: 0, y: 2)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .frame(minWidth: 44, minHeight: 44)
            .accessibilityIdentifier("batchRecord.cancel")
        }
        .frame(height: 34)
    }

    private func section<Content: View>(
        title: String,
        count: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 16) {
            HStack(alignment: .center) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(BatchRecordSelectionPalette.secondary)

                Spacer()

                Text(count)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(BatchRecordSelectionPalette.tertiary)
                    .accessibilityIdentifier("batchRecord.sectionCount.\(title)")
            }
            .padding(.top, 4)
            .frame(height: 23)

            VStack(spacing: 0, content: content)
                .padding(.horizontal, 16)
                .padding(.vertical, 2)
                .background {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 22)
                                .fill(LinearGradient(
                                    colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                        }
                }
                .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .shadow(color: BatchRecordSelectionPalette.shadow.opacity(0.08), radius: 16, x: 0, y: 12)
        }
    }

    @ViewBuilder
    private func selectableRows(_ rows: [BatchRecordSelectionRow.ID]) -> some View {
        ForEach(rows.indices, id: \.self) { index in
            let id = rows[index]
            if let row = BatchRecordSelectionRow.samples[id] {
                if index > 0 {
                    separator
                }
                BatchRecordSelectionRowView(row: row, isSelected: selectedRows.contains(id)) {
                    toggle(id)
                }
            }
        }
    }

    private var separator: some View {
        Rectangle()
            .fill(BatchRecordSelectionPalette.separator)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private var batchBar: some View {
        HStack(spacing: 10) {
            Text("\(selectedRows.count)마리 선택")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .tracking(-0.2)
                .accessibilityIdentifier("batchRecord.selectedCount")

            Spacer(minLength: 0)

            actionButton("급여 완료", id: "feedingAction") {
                noticeMessage = "급여 완료 동작은 예시 화면에서 실제 기록을 만들지 않아요."
            }

            actionButton("청소", id: "cleaningAction") {
                noticeMessage = "청소 동작은 예시 화면에서 실제 기록을 만들지 않아요."
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .frame(height: 54)
        .background(BatchRecordSelectionPalette.forest, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchRecord.batchBar")
    }

    private func actionButton(_ title: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(BatchRecordSelectionPalette.ink)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(.white, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("batchRecord.\(id)")
    }

    private func toggle(_ id: BatchRecordSelectionRow.ID) {
        if selectedRows.contains(id) {
            selectedRows.remove(id)
        } else {
            selectedRows.insert(id)
        }
    }
}

private struct BatchRecordSelectionRowView: View {
    let row: BatchRecordSelectionRow
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(isSelected ? "batch_record_selection_selected" : "batch_record_selection_unselected")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)

                rowText

                Spacer(minLength: 8)

                if let badge = row.badge {
                    BatchRecordSelectionBadge(title: badge.title, tone: badge.tone)
                }
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(row.name), \(row.detail)")
        .accessibilityValue(isSelected ? "선택됨" : "선택되지 않음")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("batchRecord.row.\(row.id.rawValue)")
    }

    private var rowText: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(row.name)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(BatchRecordSelectionPalette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(row.detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(BatchRecordSelectionPalette.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct BatchRecordSelectionStaticRowView: View {
    let row: BatchRecordSelectionRow

    var body: some View {
        HStack(spacing: 12) {
            Text(row.avatarInitial ?? "")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(row.id == .sera ? BatchRecordSelectionPalette.tertiary : .white)
                .frame(width: 36, height: 36)
                .background(row.id == .sera ? Color.white.opacity(0.86) : BatchRecordSelectionPalette.forest, in: Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(row.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(BatchRecordSelectionPalette.ink)

                Text(row.detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(BatchRecordSelectionPalette.tertiary)
            }

            Spacer(minLength: 8)

            if let badge = row.badge {
                BatchRecordSelectionBadge(title: badge.title, tone: badge.tone)
            } else {
                Image("batch_record_selection_selected")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 64)
        .opacity(row.id == .sera ? 0.55 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("batchRecord.row.\(row.id.rawValue)")
    }
}

private struct BatchRecordSelectionBadge: View {
    let title: String
    let tone: BatchRecordSelectionBadgeTone

    var body: some View {
        Text(title)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(tone.foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tone.background, in: Capsule())
    }
}

private enum BatchRecordSelectionBadgeTone {
    case warning
    case danger

    var foreground: Color {
        switch self {
        case .warning: Color(red: 150 / 255.0, green: 87 / 255.0, blue: 12 / 255.0)
        case .danger: Color(red: 178 / 255.0, green: 59 / 255.0, blue: 48 / 255.0)
        }
    }

    var background: Color {
        switch self {
        case .warning: Color(red: 251 / 255.0, green: 235 / 255.0, blue: 211 / 255.0)
        case .danger: Color(red: 251 / 255.0, green: 227 / 255.0, blue: 223 / 255.0)
        }
    }
}

private struct BatchRecordSelectionRow: Identifiable {
    enum ID: String, Hashable {
        case leo
        case wook
        case haru
        case calcium
        case uvb
        case chito
        case sera
    }

    let id: ID
    let name: String
    let detail: String
    var badge: (title: String, tone: BatchRecordSelectionBadgeTone)? = nil
    var avatarInitial: String? = nil

    static let leo = BatchRecordSelectionRow(
        id: .leo,
        name: "레오",
        detail: "크레스티드 게코 · 귀뚜라미 4마리",
        badge: ("2일 지남", .danger)
    )
    static let wook = BatchRecordSelectionRow(
        id: .wook,
        name: "욱이",
        detail: "레오파드 게코 · 귀뚜라미 5마리",
        badge: ("오늘 급여", .warning)
    )
    static let haru = BatchRecordSelectionRow(
        id: .haru,
        name: "하루",
        detail: "펫테일 게코 · 밀웜 3마리",
        badge: ("오늘 급여", .warning)
    )
    static let calcium = BatchRecordSelectionRow(
        id: .calcium,
        name: "칼슘 더스팅",
        detail: "욱이 · 하루 · 매주 월·목"
    )
    static let uvb = BatchRecordSelectionRow(
        id: .uvb,
        name: "UVB 램프 점검",
        detail: "치토 · 180일마다"
    )
    static let chito = BatchRecordSelectionRow(
        id: .chito,
        name: "치토",
        detail: "최근 30일 체중 12% 감소",
        badge: ("확인 필요", .danger),
        avatarInitial: "치"
    )
    static let sera = BatchRecordSelectionRow(
        id: .sera,
        name: "세라",
        detail: "급여 · 냉동 마우스 1마리",
        avatarInitial: "세"
    )

    static let samples: [ID: BatchRecordSelectionRow] = [
        .leo: leo,
        .wook: wook,
        .haru: haru,
        .calcium: calcium,
        .uvb: uvb,
        .chito: chito,
        .sera: sera
    ]

    static let initialSelection: Set<ID> = [.leo, .wook, .haru]
}

private enum BatchRecordSelectionPalette {
    static let canvas = Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let tertiary = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let forest = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let separator = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
    static let shadow = Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0)
}
