import SwiftUI

struct ScheduleInventoryListCard: View {
    let rows: [ScheduleInventoryRowData]
    let sectionID: String

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                if row.id != rows.first?.id {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }
                rowContent(row)
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private func rowContent(_ row: ScheduleInventoryRowData) -> some View {
        HStack(spacing: 12) {
            FigmaRowText(
                title: row.title,
                detail: row.detail,
                titleIdentifier: "scheduleInventory.\(sectionID).\(row.id).title",
                detailIdentifier: "scheduleInventory.\(sectionID).\(row.id).detail"
            )
            trailingLabel(for: row)
                .accessibilityIdentifier("scheduleInventory.\(sectionID).\(row.id).status")
        }
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private func trailingLabel(for row: ScheduleInventoryRowData) -> some View {
        switch row.trailingStyle {
        case .warningBadge:
            FigmaStatusBadge(title: row.trailingText, tone: .warning)
        case .successBadge:
            FigmaStatusBadge(title: row.trailingText, tone: .success)
        case .warningText:
            Text(row.trailingText)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.warning)
        case .regularText:
            Text(row.trailingText)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
        }
    }
}
