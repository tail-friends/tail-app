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
    let lizardSize: CGSize

    static let examples = [
        GrowthAlbumEntry(id: 0, date: "2026.10.20", weight: "53.4g", stage: .adult, lizardSize: CGSize(width: 50.4, height: 75.6)),
        GrowthAlbumEntry(id: 1, date: "2026.06.02", weight: "46.0g", stage: .juvenile, lizardSize: CGSize(width: 40.8, height: 61.2)),
        GrowthAlbumEntry(id: 2, date: "2025.01.15", weight: "22.8g", stage: .juvenile, lizardSize: CGSize(width: 31.2, height: 46.8)),
        GrowthAlbumEntry(id: 3, date: "2024.08.01", weight: "4.1g", stage: .hatchling, lizardSize: CGSize(width: 21.6, height: 32.4))
    ]
}

struct GrowthAlbumView: View {
    var onBack: () -> Void

    @State private var selectedStage: GrowthAlbumStage = .adult
    @State private var isShowingPhotoNotice = false

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondaryInk = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                    .padding(.bottom, 11)
                stageFilters
                    .frame(height: 44)
                    .padding(.bottom, 13)

                VStack(spacing: 18) {
                    ForEach(GrowthAlbumEntry.examples) { entry in
                        entryCard(entry)
                    }
                }

                Text("체중 그래프의 점을 누르면 그 무렵 사진이 떠요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 18)
                    .accessibilityIdentifier("growthAlbum.graphHint")
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .background {
            Image("growth_album_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .preferredColorScheme(.light)
        .alert("사진 추가", isPresented: $isShowingPhotoNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("사진 추가 기능은 아직 연결되지 않았어요.")
        }
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("growth_album_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(glassPill(radius: 18))
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("growthAlbum.back")

            Spacer(minLength: 0)

            Text("성장 앨범")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(ink)
                .accessibilityIdentifier("growthAlbum.title")

            Spacer(minLength: 0)

            Button {
                isShowingPhotoNotice = true
            } label: {
                Text("사진 추가")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(secondaryInk)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(glassPill(radius: 20))
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("growthAlbum.addPhoto")
        }
        .frame(height: 44)
    }

    private var stageFilters: some View {
        HStack(spacing: 8) {
            ForEach(GrowthAlbumStage.allCases) { stage in
                let isSelected = selectedStage == stage
                Button {
                    selectedStage = stage
                } label: {
                    Text(stage.rawValue)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(isSelected ? ink : secondaryInk)
                        .padding(.horizontal, isSelected ? 12 : 14)
                        .padding(.vertical, 7)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.white)
                                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255), lineWidth: 1))
                                    .shadow(color: ink.opacity(0.08), radius: 4, x: 0, y: 1)
                            } else {
                                glassPill(radius: 18)
                                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                            }
                        }
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("growthAlbum.filter.\(stage.id)")
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func entryCard(_ entry: GrowthAlbumEntry) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255), Color(red: 194 / 255, green: 178 / 255, blue: 158 / 255)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Figma reserves this slot for a character illustration. The component is intentionally empty.
                Color.clear
                    .frame(width: entry.lizardSize.width, height: entry.lizardSize.height)
                    .accessibilityHidden(true)
            }
            .frame(width: 84, height: 84)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(ink)
                    .accessibilityIdentifier("growthAlbum.entry.\(entry.id).date")

                Text(entry.weight)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(ink)
                    .accessibilityIdentifier("growthAlbum.entry.\(entry.id).weight")

                Text(entry.stage.rawValue)
                    .font(.custom("Jua", size: 11, relativeTo: .caption2))
                    .foregroundStyle(secondaryInk)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(red: 243 / 255, green: 239 / 255, blue: 230 / 255), in: Capsule())
                    .accessibilityIdentifier("growthAlbum.entry.\(entry.id).stage")
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 114, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(LinearGradient(colors: [.white.opacity(0.76), .white.opacity(0.38)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.94), lineWidth: 1))
        .overlay(alignment: .top) {
            RoundedRectangle(cornerRadius: 22)
                .stroke(.white.opacity(0.78), lineWidth: 1)
                .mask(RoundedRectangle(cornerRadius: 22).padding(.bottom, 1))
        }
        .shadow(color: ink.opacity(0.07), radius: 16, x: 0, y: 10)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("growthAlbum.entry.\(entry.id)")
    }

    private func glassPill(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .fill(LinearGradient(colors: [.white.opacity(0.94), .white.opacity(0.64)], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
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
