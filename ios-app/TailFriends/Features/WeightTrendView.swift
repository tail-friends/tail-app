import SwiftUI

struct WeightTrendView: View {
    let onBack: () -> Void
    let onRecordWeight: () -> Void

    @State private var selectedPeriod = WeightTrendSamples.defaultPeriod
    @State private var selectedPointID = WeightTrendSamples.snapshot(for: WeightTrendSamples.defaultPeriod).selectedPointID

    private let ink = Color(weightTrendViewHex: 0x2B2A26)
    private let secondary = Color(weightTrendViewHex: 0x6B675E)
    private let forest = Color(weightTrendViewHex: 0x336B41)

    private var snapshot: WeightTrendSnapshot {
        WeightTrendSamples.snapshot(for: selectedPeriod)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(weightTrendViewHex: 0xFAF7F0)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        navigationHeader
                        summary
                        periodSelector
                        chartCard
                        measurementSection
                    }
                    .frame(maxWidth: 342)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.top, 13)
                    .padding(.bottom, 16)
                }
                .background {
                    Image("home_background")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                        .accessibilityHidden(true)
                }
                .scrollContentBackground(.hidden)
                .accessibilityIdentifier("weightTrend.scroll")
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    recordWeightButton
                        .frame(maxWidth: 342)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .frame(maxWidth: .infinity)
                        .background(Color(weightTrendViewHex: 0xFAF7F0).opacity(0.92).ignoresSafeArea(edges: .bottom))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
        .onChange(of: selectedPeriod) { _, period in
            selectedPointID = WeightTrendSamples.snapshot(for: period).selectedPointID
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("체중")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("weightTrend.title")

            HStack {
                Button(action: onBack) {
                    Image("privacy_policy_back")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("weightTrend.back")

                Spacer(minLength: 0)
                Color.clear.frame(width: 36, height: 36).accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(String(format: "%.1f", snapshot.latestWeight))
                    .font(.custom("Jua", size: 40, relativeTo: .largeTitle))
                    .tracking(-1.2)
                    .foregroundStyle(ink)
                    .accessibilityIdentifier("weightTrend.currentValue")

                Text("g")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(secondary)
            }

            Text(snapshot.summary)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(selectedPeriod == .sixMonths ? forest : secondary)
                .accessibilityIdentifier("weightTrend.summary")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var periodSelector: some View {
        HStack(spacing: 2) {
            ForEach(WeightTrendPeriod.allCases) { period in
                let isSelected = selectedPeriod == period

                Button {
                    selectedPeriod = period
                } label: {
                    Text(period.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(isSelected ? ink : secondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(.white.opacity(0.96))
                                    .overlay(Capsule().stroke(Color(weightTrendViewHex: 0xE6E1D6), lineWidth: 1))
                                    .shadow(color: ink.opacity(0.08), radius: 5, y: 3)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("weightTrend.period.\(period.rawValue)")
            }
        }
        .padding(3)
        .background(.white.opacity(0.6), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.92), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("weightTrend.periodSelector")
    }

    private var measurementSection: some View {
        VStack(alignment: .leading, spacing: 23) {
            Text("측정 기록")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(secondary)
                .accessibilityIdentifier("weightTrend.records.title")

            VStack(spacing: 0) {
                ForEach(Array(snapshot.records.enumerated()), id: \.element.id) { index, record in
                    HStack(spacing: 12) {
                        Text(record.dateLabel)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .foregroundStyle(secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("\(record.formattedWeight)  (\(record.formattedChange))")
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .foregroundStyle(ink)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 48)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("weightTrend.record.\(record.id)")

                    if index < snapshot.records.count - 1 {
                        Rectangle()
                            .fill(Color(weightTrendViewHex: 0xDEDAD2).opacity(0.8))
                            .frame(height: 1)
                            .padding(.horizontal, 16)
                            .accessibilityHidden(true)
                    }
                }
            }
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white, lineWidth: 1))
            .shadow(color: ink.opacity(0.06), radius: 14, y: 6)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("weightTrend.records")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chartCard: some View {
        WeightTrendChartView(snapshot: snapshot, selectedPointID: $selectedPointID)
            .frame(height: 188)
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.92), lineWidth: 1)
            }
            .shadow(color: ink.opacity(0.06), radius: 14, y: 6)
            .accessibilityIdentifier("weightTrend.chartCard")
    }

    private var recordWeightButton: some View {
        Button(action: onRecordWeight) {
            Text("체중 기록하기")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(ink)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.94), lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("weightTrend.recordWeight")
    }
}

private extension Color {
    init(weightTrendViewHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}
