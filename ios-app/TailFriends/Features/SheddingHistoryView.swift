import SwiftUI

struct SheddingHistoryView: View {
    let onBack: () -> Void
    let onRecordShedding: () -> Void

    private let ink = Color(sheddingHistoryHex: 0x2B2A26)
    private let secondary = Color(sheddingHistoryHex: 0x6B675E)
    private let tertiary = Color(sheddingHistoryHex: 0x736E65)
    private let border = Color(sheddingHistoryHex: 0xE6E1D6)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(sheddingHistoryHex: 0xFAF7F0)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        navigationHeader
                        summary
                        currentCycle
                        historyHeading
                        history
                    }
                    .frame(maxWidth: 342)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.top, 10)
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
                .accessibilityIdentifier("sheddingHistory.scroll")
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    recordButton
                        .frame(maxWidth: 342)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, 0)
                        .frame(maxWidth: .infinity)
                        .background(Color(sheddingHistoryHex: 0xFAF7F0).opacity(0.92).ignoresSafeArea(edges: .bottom))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text("탈피")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("sheddingHistory.title")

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
                .accessibilityIdentifier("sheddingHistory.back")

                Spacer(minLength: 0)
                Color.clear
                    .frame(width: 36, height: 36)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 44)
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
                .foregroundStyle(secondary)
                .lineLimit(1)

            Text(value)
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("sheddingHistory.summary.\(identifier)")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [.white.opacity(0.22), .white.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .allowsHitTesting(false)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.white.opacity(0.95), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var currentCycle: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("이번 주기")
                    .foregroundStyle(secondary)
                Spacer()
                Text("\(SheddingHistorySamples.cycleDays) / \(SheddingHistorySamples.cycleLength)일")
                    .foregroundStyle(ink)
                    .accessibilityIdentifier("sheddingHistory.cycle.value")
            }
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)

            HStack(spacing: 3) {
                ForEach(0..<SheddingHistorySamples.cycleLength, id: \.self) { index in
                    Capsule()
                        .fill(index < SheddingHistorySamples.cycleDays ? ink : border)
                        .frame(maxWidth: .infinity)
                        .frame(height: 6)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel("탈피 주기 진행")
            .accessibilityValue("21일 중 12일")

            Text("눈이 뿌옇게 변하면 탈피가 가까워진 신호예요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.94), lineWidth: 1)
        }
        .shadow(color: Color(sheddingHistoryHex: 0x3D3329).opacity(0.08), radius: 32, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sheddingHistory.cycle")
    }

    private var historyHeading: some View {
        Text("지난 탈피")
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("sheddingHistory.records.title")
    }

    private var history: some View {
        VStack(spacing: 0) {
            ForEach(Array(SheddingHistorySamples.entries.enumerated()), id: \.element.id) { index, entry in
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(entry.date)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(ink)
                        if let note = entry.note {
                            Text(note)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(tertiary)
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Text(entry.status.title)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(entry.status == .partial ? Color(sheddingHistoryHex: 0x96570C) : secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            entry.status == .partial
                                ? Color(sheddingHistoryHex: 0xFBEBD3)
                                : Color(sheddingHistoryHex: 0xF3EFE6),
                            in: Capsule()
                        )
                        .accessibilityIdentifier("sheddingHistory.record.\(entry.id).status")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("sheddingHistory.record.\(entry.id)")

                if index < SheddingHistorySamples.entries.count - 1 {
                    Rectangle()
                        .fill(border)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.94), lineWidth: 1)
        }
        .shadow(color: Color(sheddingHistoryHex: 0x3D3329).opacity(0.08), radius: 32, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("sheddingHistory.records")
    }

    private var recordButton: some View {
        Button(action: onRecordShedding) {
            Text("탈피 기록하기")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(ink)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.96), lineWidth: 1))
                .shadow(color: Color(sheddingHistoryHex: 0x3D3329).opacity(0.08), radius: 16, y: 12)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sheddingHistory.recordShedding")
    }
}

private extension Color {
    init(sheddingHistoryHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}
