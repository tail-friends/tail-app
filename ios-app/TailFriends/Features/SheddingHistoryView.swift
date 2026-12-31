import SwiftUI

struct SheddingHistoryView: View {
    let onBack: () -> Void
    let onRecordShedding: () -> Void

    var body: some View {
        FigmaScreen(title: "탈피", idPrefix: "sheddingHistory", spacing: 20, onBack: onBack) {
            EmptyView()
        } content: {
            summary
            currentCycle
            historyHeading
            history
        } bottom: {
            FigmaGlassButton(title: "탈피 기록하기", identifier: "sheddingHistory.recordShedding", action: onRecordShedding)
        }
    }

    private var summary: some View {
        HStack(spacing: 8) {
            summaryCard(title: "평균 주기", value: SheddingHistorySamples.averageCycle, identifier: "averageCycle")
            summaryCard(title: "다음 예상", value: SheddingHistorySamples.nextEstimate, identifier: "nextEstimate")
            summaryCard(title: "올해", value: SheddingHistorySamples.yearlyCount, identifier: "yearlyCount")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sheddingHistory.summary")
    }

    private func summaryCard(title: String, value: String, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .lineLimit(1)
                .frame(minHeight: 15.4)

            Text(value)
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 20.8)
                .accessibilityIdentifier("sheddingHistory.summary.\(identifier)")
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 12))
    }

    private var currentCycle: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("이번 주기")
                    .foregroundStyle(CreatureDetailStyle.secondary)
                Spacer()
                Text("\(SheddingHistorySamples.cycleDays) / \(SheddingHistorySamples.cycleLength)일")
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("sheddingHistory.cycle.value")
            }
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .frame(minHeight: 19)

            HStack(spacing: 3) {
                ForEach(0..<SheddingHistorySamples.cycleLength, id: \.self) { index in
                    Capsule()
                        .fill(index < SheddingHistorySamples.cycleDays ? CreatureDetailStyle.ink : CreatureDetailStyle.line)
                        .frame(maxWidth: .infinity)
                        .frame(height: 6)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel("탈피 주기 진행")
            .accessibilityValue("21일 중 12일")

            Text("눈이 뿌옇게 변하면 탈피가 가까워진 신호예요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 14)
        }
        .padding(19)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sheddingHistory.cycle")
    }

    private var historyHeading: some View {
        Text("지난 탈피")
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: 16)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("sheddingHistory.records.title")
    }

    private var history: some View {
        FigmaListCard(items: SheddingHistorySamples.entries) { entry in
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(entry.date)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(minHeight: 19)
                    if let note = entry.note {
                        Text(note)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(CreatureDetailStyle.tertiary)
                            .lineLimit(1)
                            .frame(minHeight: 14)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Text(entry.status.title)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(entry.status == .partial ? CreatureDetailStyle.warning : CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        entry.status == .partial
                            ? Color(red: 251 / 255, green: 235 / 255, blue: 211 / 255)
                            : CreatureDetailStyle.badge,
                        in: Capsule()
                    )
                    .accessibilityIdentifier("sheddingHistory.record.\(entry.id).status")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("sheddingHistory.record.\(entry.id)")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sheddingHistory.records")
    }
}
