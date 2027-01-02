import SwiftUI

struct CreatureListLoadingView: View {
    @State private var hasLoaded = false
    @State private var isRegistrationPresented = false
    @State private var selectedViewMode: CreatureListViewMode = .list
    @State private var selectedCreature: CreatureListSelectedEntry?
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""

    var automaticallyAdvances: Bool
    var startsLoaded: Bool
    var onWheelTap: (() -> Void)?

    init(
        automaticallyAdvances: Bool = true,
        startsLoaded: Bool = false,
        onWheelTap: (() -> Void)? = nil
    ) {
        self.automaticallyAdvances = automaticallyAdvances
        self.startsLoaded = startsLoaded
        self.onWheelTap = onWheelTap
        _hasLoaded = State(initialValue: startsLoaded)
    }

    private var accessibilityPrefix: String {
        startsLoaded ? "creatureListLoaded" : "creatureListLoading"
    }

    var body: some View {
        CreatureListScaffold(
            idPrefix: accessibilityPrefix,
            mode: selectedViewMode,
            onSelectMode: selectMode,
            onRegister: { isRegistrationPresented = true }
        ) {
            if hasLoaded {
                loadedList
                    .transition(.opacity)
            } else {
                skeletonList
                    .transition(.opacity)
            }
        }
        .task {
            guard automaticallyAdvances, !startsLoaded else { return }
            try? await Task.sleep(for: .milliseconds(2_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                hasLoaded = true
            }
        }
        .fullScreenCover(isPresented: $isRegistrationPresented) {
            RegistrationView()
        }
        .fullScreenCover(item: $selectedCreature) { selection in
            Group {
                if selection.id == 2 {
                    CreatureDetailRecordDeleteView(
                        onBack: { selectedCreature = nil },
                        showsHealthWarning: true
                    )
                } else {
                    CreatureDetailRecordEmptyView(onBack: { selectedCreature = nil })
                }
            }
            .preferredColorScheme(.light)
        }
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
    }

    private func selectMode(_ mode: CreatureListViewMode) {
        if mode == .wheel, let onWheelTap {
            onWheelTap()
        } else if startsLoaded {
            showNotice(title: "보기 전환", message: "다른 보기 방식은 준비 중이에요.")
        } else {
            selectedViewMode = mode
        }
    }

    private var skeletonList: some View {
        VStack(spacing: 8) {
            ForEach(0..<6, id: \.self) { index in
                CreatureListSkeletonCard()
                    .accessibilityIdentifier("\(accessibilityPrefix).skeleton.\(index)")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(accessibilityPrefix).skeletonList")
    }

    private var loadedList: some View {
        ScrollView {
            VStack(spacing: 8) {
                ForEach(CreatureListPreviewEntry.samples) { entry in
                    Button {
                        switch entry.id {
                        case 2, 6:
                            selectedCreature = CreatureListSelectedEntry(id: entry.id)
                        default:
                            showNotice(
                                title: "\(entry.name) 개체 상세",
                                message: "개체 상세 화면은 준비 중이에요."
                            )
                        }
                    } label: {
                        CreatureListPreviewCard(entry: entry, accessibilityPrefix: accessibilityPrefix)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(entry.name), \(entry.species), \(entry.weight)")
                    .accessibilityIdentifier("\(accessibilityPrefix).card.\(entry.id)")
                }
            }
            .frame(width: 342)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 112)
        }
        // 카드 그림자가 스크롤 영역 옆에서 잘리지 않게 화면 폭까지 넓힌다.
        .padding(.horizontal, -24)
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("\(accessibilityPrefix).loadedList")
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }

}

private struct CreatureListSkeletonCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(CreatureListLoadingPalette.skeleton)
                .frame(width: 48, height: 48)
                .opacity(0.6)

            VStack(alignment: .leading, spacing: 8) {
                bar(width: 90)
                bar(width: 150)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 17)
        .frame(height: 78)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("개체 목록 불러오는 중")
    }

    private func bar(width: CGFloat) -> some View {
        Capsule()
            .fill(CreatureListLoadingPalette.skeleton)
            .frame(width: width, height: 10)
            .opacity(0.6)
    }
}

private struct CreatureListPreviewCard: View {
    let entry: CreatureListPreviewEntry
    let accessibilityPrefix: String

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(entry.avatarToken.fill)
                .frame(width: 48, height: 48)
                .overlay {
                    Text(entry.initial)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(.white)
                        .frame(height: 16)
                }
                .overlay {
                    if entry.avatarToken.hasWhiteBorder {
                        Circle()
                            .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    }
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(entry.name)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(CreatureListLoadingPalette.primary)
                        .frame(minHeight: 19, alignment: .center)
                        .accessibilityIdentifier("\(accessibilityPrefix).card.\(entry.id).name")

                    Text(entry.species)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureListLoadingPalette.tertiary)
                        .lineLimit(1)
                        .frame(minHeight: 14, alignment: .center)
                        .accessibilityIdentifier("\(accessibilityPrefix).card.\(entry.id).species")
                }

                HStack(spacing: 4) {
                    ForEach(entry.statuses) { status in
                        CreatureListStatusLabel(status: status, accessibilityPrefix: accessibilityPrefix)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 4) {
                Text(entry.weight)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureListLoadingPalette.primary)
                    .frame(minHeight: 19, alignment: .trailing)
                    .accessibilityIdentifier("\(accessibilityPrefix).card.\(entry.id).weight")

                Text("최근 체중")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureListLoadingPalette.tertiary)
                    .frame(minHeight: 14, alignment: .trailing)
                    .accessibilityIdentifier("\(accessibilityPrefix).card.\(entry.id).weightLabel")
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 14)
        .frame(width: 342, height: 78)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(accessibilityPrefix).cardContent.\(entry.id)")
    }
}

private struct CreatureListStatusLabel: View {
    let status: CreatureListStatus
    let accessibilityPrefix: String

    var body: some View {
        if let style = status.style {
            Text(status.title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .frame(minHeight: 14, alignment: .center)
                .foregroundStyle(style.foreground)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(style.fill, in: Capsule())
                .accessibilityIdentifier("\(accessibilityPrefix).status.\(status.id)")
        } else {
            Text(status.title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .frame(minHeight: 14, alignment: .center)
                .accessibilityIdentifier("\(accessibilityPrefix).status.\(status.id)")
        }
    }
}

private struct CreatureListPreviewEntry: Identifiable {
    let id: Int
    let name: String
    let initial: String
    let avatarToken: CreatureListAvatarToken
    let species: String
    let weight: String
    let statuses: [CreatureListStatus]

    static let samples = [
        CreatureListPreviewEntry(
            id: 1,
            name: "욱이",
            initial: "욱",
            avatarToken: .forest,
            species: "레오파드 게코 · 탠저린",
            weight: "53.4g",
            statuses: [.todayFeeding]
        ),
        CreatureListPreviewEntry(
            id: 2,
            name: "치토",
            initial: "치",
            avatarToken: .forest,
            species: "비어디드 드래곤 · 하이포",
            weight: "412g",
            statuses: [.dueTomorrow, .weightDrop]
        ),
        CreatureListPreviewEntry(
            id: 3,
            name: "레오",
            initial: "레",
            avatarToken: .forest,
            species: "크레스티드 게코 · 할리퀸",
            weight: "38.2g",
            statuses: [.overdue]
        ),
        CreatureListPreviewEntry(
            id: 4,
            name: "세라",
            initial: "세",
            avatarToken: .forest,
            species: "볼 파이톤 · 바나나",
            weight: "1,240g",
            statuses: [.dueInSixDays]
        ),
        CreatureListPreviewEntry(
            id: 5,
            name: "토토",
            initial: "토",
            avatarToken: .sand400,
            species: "육지거북 · 헤르만",
            weight: "860g",
            statuses: [.hibernating]
        ),
        CreatureListPreviewEntry(
            id: 6,
            name: "루비",
            initial: "루",
            avatarToken: .forest,
            species: "콘스네이크 · 아멜",
            weight: "—",
            statuses: [.noRecord]
        ),
        CreatureListPreviewEntry(
            id: 7,
            name: "하루",
            initial: "하",
            avatarToken: .forest,
            species: "펫테일 게코",
            weight: "46.0g",
            statuses: [.dueInTwoDays]
        )
    ]
}

private enum CreatureListAvatarToken: Equatable {
    case forest
    case sand400

    var fill: Color {
        switch self {
        case .forest: CreatureListLoadingPalette.forest
        case .sand400: CreatureListLoadingPalette.sand400
        }
    }

    var hasWhiteBorder: Bool {
        self == .forest
    }
}

private struct CreatureListStatus: Identifiable {
    let id: String
    let title: String
    let style: CreatureListStatusStyle?

    static let todayFeeding = CreatureListStatus(
        id: "todayFeeding",
        title: "오늘 급여",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xFBEBD3), foreground: Color(creatureListHex: 0x96570C))
    )
    static let dueTomorrow = CreatureListStatus(
        id: "dueTomorrow",
        title: "D-1",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xE4EEDF), foreground: Color(creatureListHex: 0x336B41))
    )
    static let weightDrop = CreatureListStatus(
        id: "weightDrop",
        title: "체중 12% 감소",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xFBE3DF), foreground: Color(creatureListHex: 0xB23B30))
    )
    static let overdue = CreatureListStatus(
        id: "overdue",
        title: "2일 지남",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xFBE3DF), foreground: Color(creatureListHex: 0xB23B30))
    )
    static let dueInSixDays = CreatureListStatus(
        id: "dueInSixDays",
        title: "D-6",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xE4EEDF), foreground: Color(creatureListHex: 0x336B41))
    )
    static let hibernating = CreatureListStatus(
        id: "hibernating",
        title: "휴면 중",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xF3EFE6), foreground: Color(creatureListHex: 0x6B675E))
    )
    static let noRecord = CreatureListStatus(
        id: "noRecord",
        title: "기록 없음",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xF3EFE6), foreground: Color(creatureListHex: 0x6B675E))
    )
    static let dueInTwoDays = CreatureListStatus(
        id: "dueInTwoDays",
        title: "D-2",
        style: CreatureListStatusStyle(fill: Color(creatureListHex: 0xE4EEDF), foreground: Color(creatureListHex: 0x336B41))
    )
}

private struct CreatureListStatusStyle {
    let fill: Color
    let foreground: Color
}

private enum CreatureListLoadingPalette {
    static let forest = Color(creatureListHex: 0x2F6B57)
    static let sand400 = Color(creatureListHex: 0x736E65)
    static let primary = Color(creatureListHex: 0x2B2A26)
    static let tertiary = Color(creatureListHex: 0x736E65)
    static let skeleton = Color(creatureListHex: 0xE6E1D6)
}

private struct CreatureListSelectedEntry: Identifiable {
    let id: Int
}

private extension Color {
    init(creatureListHex hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
