import SwiftUI

struct WeightTrendView: View {
    let onBack: () -> Void
    let onRecordWeight: () -> Void

    @State private var selectedPeriod = WeightTrendSamples.defaultPeriod
    @State private var selectedPointID = WeightTrendSamples.snapshot(for: WeightTrendSamples.defaultPeriod).selectedPointID

    private var snapshot: WeightTrendSnapshot {
        WeightTrendSamples.snapshot(for: selectedPeriod)
    }

    var body: some View {
        FigmaScreen(title: "체중", idPrefix: "weightTrend", spacing: 20, onBack: onBack) {
            EmptyView()
        } content: {
            summary
            periodSelector
            chartCard
            Text("측정 기록")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("weightTrend.records.title")
            records
        } bottom: {
            FigmaGlassButton(title: "체중 기록하기", identifier: "weightTrend.recordWeight", action: onRecordWeight)
        }
        .onChange(of: selectedPeriod) { _, period in
            selectedPointID = WeightTrendSamples.snapshot(for: period).selectedPointID
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(String(format: "%.1f", snapshot.latestWeight))
                    .font(.custom("Jua", size: 40, relativeTo: .largeTitle))
                    .tracking(-1.2)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityIdentifier("weightTrend.currentValue")

                Text("g")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
            }
            .frame(minHeight: 46)

            Text(snapshot.summary)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(selectedPeriod == .sixMonths ? BreedingRecordPalette.success : CreatureDetailStyle.secondary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("weightTrend.summary")
        }
    }

    private var periodSelector: some View {
        FigmaSegmentedControl(
            options: WeightTrendPeriod.allCases.map { ($0, $0.title, "weightTrend.period.\($0.rawValue)") },
            selection: $selectedPeriod,
            isOnWhite: false
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("weightTrend.periodSelector")
    }

    private var chartCard: some View {
        WeightTrendChartView(snapshot: snapshot, selectedPointID: $selectedPointID)
            .frame(height: 174)
            .padding(19)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
            .accessibilityIdentifier("weightTrend.chartCard")
    }

    private var records: some View {
        FigmaListCard(items: snapshot.records) { record in
            HStack(spacing: 12) {
                Text(record.dateLabel)
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(record.formattedWeight)  (\(record.formattedChange))")
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .lineLimit(1)
            }
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .frame(minHeight: 19)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("weightTrend.record.\(record.id)")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("weightTrend.records")
    }
}
