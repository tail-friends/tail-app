import SwiftUI

struct BatchRecordSelectionView: View {
    private let onCancel: () -> Void

    @State private var selectedRows = BatchRecordSelectionRow.initialSelection
    @State private var noticeMessage: String?

    init(onCancel: @escaping () -> Void = {}) {
        self.onCancel = onCancel
    }

    var body: some View {
        TodayTasksScaffold(idPrefix: "batchRecord", warmY: 570) {
            Button(action: onCancel) {
                Text("취소")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 16)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .figmaSelectedSurface(in: Capsule())
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("batchRecord.cancel")
        } content: {
            section(title: "지난 급여", rows: [.leo])
            section(title: "오늘 급여", rows: [.wook, .haru])
            section(title: "오늘 일정", rows: [.calcium, .uvb])
            section(title: "건강 경고", rows: [.chito])
            section(title: "완료", rows: [.sera])
        } bar: {
            batchBar
        }
        .alert("예시 미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private func section(title: String, rows: [BatchRecordSelectionRow]) -> some View {
        TodayTasksSection(title: title, count: "\(rows.count)", idPrefix: "batchRecord") {
            TodayTasksCard {
                ForEach(rows) { row in
                    if row.id != rows.first?.id { TodayTasksDivider() }

                    if let initial = row.avatarInitial {
                        staticRow(row, initial: initial)
                    } else {
                        selectableRow(row)
                    }
                }
            }
        }
    }

    private func selectableRow(_ row: BatchRecordSelectionRow) -> some View {
        let isSelected = selectedRows.contains(row.id)

        return Button { toggle(row.id) } label: {
            HStack(spacing: 12) {
                Image(isSelected ? "consent_checkbox_on" : "consent_checkbox_off")
                FigmaRowText(title: row.name, detail: row.detail)
                if let badge = row.badge { FigmaStatusBadge(title: badge.title, tone: badge.tone) }
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(row.name), \(row.detail)")
        .accessibilityValue(isSelected ? "선택됨" : "선택되지 않음")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("batchRecord.row.\(row.id.rawValue)")
    }

    /// 선택할 수 없는 건강 경고와 완료 행.
    private func staticRow(_ row: BatchRecordSelectionRow, initial: String) -> some View {
        HStack(spacing: 12) {
            FigmaPetAvatar(initial: initial, isPlain: row.badge == nil)
            FigmaRowText(title: row.name, detail: row.detail)
            if let badge = row.badge {
                FigmaStatusBadge(title: badge.title, tone: badge.tone)
            } else {
                Image("consent_checkbox_on")
            }
        }
        .padding(.vertical, 14)
        .opacity(row.badge == nil ? 0.55 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("batchRecord.row.\(row.id.rawValue)")
    }

    private var batchBar: some View {
        HStack(spacing: 10) {
            Text("\(selectedRows.count)마리 선택")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(.white)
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
        .padding(.vertical, 8)
        .background(CreatureDetailStyle.green, in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("batchRecord.batchBar")
    }

    private func actionButton(_ title: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.white, in: Capsule())
                .contentShape(Capsule().inset(by: -6))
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
    var badge: (title: String, tone: FigmaStatusBadge.Tone)? = nil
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

    static let initialSelection: Set<ID> = [.leo, .wook, .haru]
}
