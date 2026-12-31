import SwiftUI

private enum GrowthAlbumStage: String, CaseIterable, Identifiable {
    case hatchling = "해칭"
    case juvenile = "준성체"
    case adult = "성체"

    var id: String { rawValue }
}

private struct GrowthAlbumEntry: Identifiable {
    let id: Int
    let date: String
    let weight: String
    let stage: GrowthAlbumStage

    static let examples = [
        GrowthAlbumEntry(id: 0, date: "2026.10.20", weight: "53.4g", stage: .adult),
        GrowthAlbumEntry(id: 1, date: "2026.06.02", weight: "46.0g", stage: .juvenile),
        GrowthAlbumEntry(id: 2, date: "2025.01.15", weight: "22.8g", stage: .juvenile),
        GrowthAlbumEntry(id: 3, date: "2024.08.01", weight: "4.1g", stage: .hatchling)
    ]
}

struct GrowthAlbumView: View {
    var onBack: () -> Void

    @State private var selectedStage: GrowthAlbumStage = .adult
    @State private var isShowingPhotoNotice = false

    var body: some View {
        FigmaScreen(title: "성장 앨범", idPrefix: "growthAlbum", warmY: 552, onBack: onBack) {
            Button { isShowingPhotoNotice = true } label: {
                CreatureDetailPill(title: "사진 추가", color: CreatureDetailStyle.secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("growthAlbum.addPhoto")
        } content: {
            stageFilters

            ForEach(GrowthAlbumEntry.examples, content: entryCard)

            Text("체중 그래프의 점을 누르면 그 무렵 사진이 떠요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("growthAlbum.graphHint")
        } bottom: {}
        .alert("사진 추가", isPresented: $isShowingPhotoNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("사진 추가 기능은 아직 연결되지 않았어요.")
        }
    }

    private var stageFilters: some View {
        HStack(spacing: 8) {
            ForEach(GrowthAlbumStage.allCases) { stage in
                let isSelected = selectedStage == stage
                Button { selectedStage = stage } label: {
                    FigmaChoicePill(title: stage.rawValue, isSelected: isSelected)
                        .contentShape(Rectangle().inset(by: -6))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("growthAlbum.filter.\(stage.id)")
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
            }
        }
    }

    private func entryCard(_ entry: GrowthAlbumEntry) -> some View {
        HStack(spacing: 14) {
            // Figma의 캐릭터 자리는 비어 있다.
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient(
                    stops: [
                        .init(color: CreatureDetailStyle.amber, location: 0.25),
                        .init(color: Color(red: 194 / 255, green: 178 / 255, blue: 158 / 255), location: 0.75)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 84, height: 84)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Group {
                    Text(entry.date)
                        .accessibilityIdentifier("growthAlbum.entry.\(entry.id).date")
                    Text(entry.weight)
                        .accessibilityIdentifier("growthAlbum.entry.\(entry.id).weight")
                }
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)

                FigmaStatusBadge(title: entry.stage.rawValue, tone: .neutral)
                    .accessibilityIdentifier("growthAlbum.entry.\(entry.id).stage")
            }
            Spacer(minLength: 0)
        }
        .padding(15)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("growthAlbum.entry.\(entry.id)")
    }
}

struct GrowthAlbumPreviewHost: View {
    @State private var isShowingAlbum = true

    var body: some View {
        Group {
            if isShowingAlbum {
                GrowthAlbumView(onBack: { isShowingAlbum = false })
            } else {
                VStack(spacing: 12) {
                    Text("13 · 성장 앨범")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255))
                    Text("이 화면의 날짜와 체중은 Figma 예시예요. 사진 추가는 아직 연결되지 않았어요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("growthAlbum.preview.disclosure")
                    Button("다시 열기") {
                        isShowingAlbum = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("growthAlbum.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
            }
        }
        .preferredColorScheme(.light)
    }
}

#Preview {
    GrowthAlbumView(onBack: {})
}
