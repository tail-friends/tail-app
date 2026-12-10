import SwiftUI

struct ScheduleInventorySegmentedControl: View {
    @Binding var selection: ScheduleInventoryTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ScheduleInventoryTab.allCases) { tab in
                let isSelected = selection == tab
                Button {
                    selection = tab
                } label: {
                    Text(tab.rawValue)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(isSelected ? ScheduleInventoryPalette.ink : ScheduleInventoryPalette.tertiary)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(.white)
                                    .overlay(Capsule().stroke(ScheduleInventoryPalette.border.opacity(0.9), lineWidth: 1))
                                    .shadow(color: ScheduleInventoryPalette.ink.opacity(0.08), radius: 4, x: 0, y: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("scheduleInventory.tab.\(tab == .recurring ? "recurring" : "inventory")")
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
            }
        }
        .padding(3)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule()
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
        }
        .overlay(Capsule().stroke(.white.opacity(0.95), lineWidth: 1))
        .frame(height: 44)
    }
}

struct ScheduleInventoryListCard: View {
    let rows: [ScheduleInventoryRowData]
    let sectionID: String

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                rowContent(row)

                if index < rows.count - 1 {
                    Rectangle()
                        .fill(ScheduleInventoryPalette.border.opacity(0.75))
                        .frame(height: 0.5)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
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
                .stroke(.white.opacity(0.94), lineWidth: 1)
        }
        .shadow(color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(0.08), radius: 18, x: 0, y: 8)
    }

    private func rowContent(_ row: ScheduleInventoryRowData) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(ScheduleInventoryPalette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("scheduleInventory.\(sectionID).\(row.id).title")

                Text(row.detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption2))
                    .foregroundStyle(ScheduleInventoryPalette.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("scheduleInventory.\(sectionID).\(row.id).detail")
            }

            Spacer(minLength: 8)
            trailingLabel(for: row)
                .accessibilityIdentifier("scheduleInventory.\(sectionID).\(row.id).status")
        }
        .frame(minHeight: 63)
    }

    @ViewBuilder
    private func trailingLabel(for row: ScheduleInventoryRowData) -> some View {
        switch row.trailingStyle {
        case .warningBadge:
            badge(row.trailingText, foreground: ScheduleInventoryPalette.warning, background: ScheduleInventoryPalette.warningBackground)
        case .successBadge:
            badge(row.trailingText, foreground: ScheduleInventoryPalette.success, background: ScheduleInventoryPalette.successBackground)
        case .warningText:
            Text(row.trailingText)
                .font(.custom("Jua", size: 11, relativeTo: .caption2))
                .foregroundStyle(ScheduleInventoryPalette.warning)
        case .regularText:
            Text(row.trailingText)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(ScheduleInventoryPalette.ink)
        }
    }

    private func badge(_ text: String, foreground: Color, background: Color) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption2))
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
    }
}
