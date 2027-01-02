import SwiftUI

/// 개체 상세(Figma 05, 05-a~05-d)가 함께 쓰는 부품.
enum CreatureDetailStyle {
    static let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    static let sand = Color(red: 85 / 255, green: 81 / 255, blue: 73 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    static let green = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
    static let warning = Color(red: 150 / 255, green: 87 / 255, blue: 12 / 255)
    static let clay = Color(red: 178 / 255, green: 59 / 255, blue: 48 / 255)
    static let danger = Color(red: 192 / 255, green: 70 / 255, blue: 58 / 255)
    static let line = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    static let amber = Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255)
    static let badge = Color(red: 243 / 255, green: 239 / 255, blue: 230 / 255)
    static let card = RoundedRectangle(cornerRadius: 22)
}

/// 배경이 내용과 함께 움직이는 스크롤 틀. 첫 카드는 Figma처럼 화면 위에서 54pt에 놓인다.
struct CreatureDetailScaffold<Content: View>: View {
    let identifier: String
    /// Figma 프레임 전체 높이와 베이지색 원의 세로 중심.
    let figmaHeight: CGFloat
    let warmY: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20, content: content)
                    .padding(.top, 7)
                    .padding(.bottom, 34)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 390)
                    .frame(maxWidth: .infinity)
                    .background {
                        FigmaBackground(warmY: warmY, figmaHeight: figmaHeight)
                            .padding(.top, -geometry.safeAreaInsets.top)
                    }
            }
            .accessibilityIdentifier(identifier)
        }
        .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255).ignoresSafeArea())
    }
}

struct CreatureDetailPill: View {
    let title: String
    var color = CreatureDetailStyle.sand
    var isOnWhite = false

    var body: some View {
        Text(title)
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(color)
            .frame(minHeight: 16)
            .padding(.horizontal, 15)
            .padding(.vertical, 8)
            .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isOnWhite: isOnWhite)
            .fixedSize()
    }
}

struct CreatureDetailHabitatCard: View {
    let identifier: String
    let idPrefix: String
    var bubble: String?
    var bubbleOpacity = 1.0
    var themeOpacity = 0.45
    let onBack: () -> Void
    let onEdit: () -> Void
    var onBubble: (() -> Void)?
    var onTheme: (() -> Void)?

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 228 / 255, green: 221 / 255, blue: 211 / 255)

            Image("creature_detail_photo_placeholder")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)

            if let bubble {
                tappable(onBubble) {
                    Text(bubble)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(minHeight: 16)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isElevated: true)
                        .fixedSize()
                }
                .opacity(bubbleOpacity)
                .accessibilityIdentifier("\(idPrefix).speechBubble")
                .offset(x: 176, y: 74)
            }

            HStack {
                FigmaBackButton(identifier: "\(idPrefix).back", action: onBack)
                Spacer()
                Button(action: onEdit) { CreatureDetailPill(title: "수정") }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("\(idPrefix).edit")
            }
            .padding(12)

            tappable(onTheme) { CreatureDetailPill(title: "사막 · 평소") }
                .opacity(themeOpacity)
                .offset(x: 12, y: 186)
        }
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.9), lineWidth: 1) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private func tappable<Label: View>(_ action: (() -> Void)?, @ViewBuilder label: () -> Label) -> some View {
        if let action {
            Button(action: action, label: label).buttonStyle(.plain)
        } else {
            label()
        }
    }
}

struct CreatureDetailIdentity: View {
    let idPrefix: String
    let age: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("욱이")
                .font(.custom("Jua", size: 24, relativeTo: .title2))
                .tracking(-0.6)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 32)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("\(idPrefix).name")
            Text("레오파드 게코 · 탠저린 · 수컷 · 생후 \(age)")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 14)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("\(idPrefix).description")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CreatureDetailMetric: Identifiable {
    /// 접근성 식별자로도 쓴다.
    let id: String
    let title: String
    let value: String
    var detail: String?
    var color = CreatureDetailStyle.ink
    var action: (() -> Void)?
}

struct CreatureDetailSummary: View {
    let identifier: String
    let metrics: [CreatureDetailMetric]

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(metrics.enumerated()), id: \.element.id) { index, metric in
                if let action = metric.action {
                    Button(action: action) { cell(metric, at: index) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(metric.id)
                } else {
                    cell(metric, at: index)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(metric.id)
                }
            }
        }
        .padding(7)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    private func cell(_ metric: CreatureDetailMetric, at index: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(metric.title)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 15)
            Text(metric.value)
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .foregroundStyle(metric.color)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(minHeight: 21)
                .accessibilityIdentifier("\(metric.id).value")
            if let detail = metric.detail {
                Text(detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                    .frame(minHeight: 15)
            }
        }
        // Figma에서 값이 있는 첫 칸만 안쪽 여백이 12, 나머지는 14다.
        .padding(.vertical, isNarrow(metric, index) ? 12 : 14)
        .padding(.leading, isNarrow(metric, index) ? 12 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func isNarrow(_ metric: CreatureDetailMetric, _ index: Int) -> Bool {
        index == 0 && metric.detail != nil
    }
}

struct CreatureDetailCategories: View {
    static let all: [(title: String, asset: String)] = [
        ("급여", "creature_detail_category_feeding"),
        ("탈피", "creature_detail_category_molting"),
        ("체중", "creature_detail_category_weight"),
        ("청소", "creature_detail_category_cleaning"),
        ("환경", "creature_detail_category_environment")
    ]

    let identifier: String
    let idPrefix: String
    var selected: String?
    var faded: Set<String> = []
    let onSelect: (String) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Self.all, id: \.title) { category in
                Button { onSelect(category.title) } label: {
                    VStack(spacing: 5) {
                        Image(category.asset)
                            .renderingMode(.template)
                            .accessibilityIdentifier("\(idPrefix).category.icon.\(category.title)")
                        Text(category.title)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .frame(minHeight: 16)
                    }
                    .foregroundStyle(category.title == selected ? CreatureDetailStyle.ink : CreatureDetailStyle.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .opacity(faded.contains(category.title) ? 0.45 : 1)
                .accessibilityLabel(category.title)
                .accessibilityValue(category.title == selected ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("\(idPrefix).category.\(category.title)")
            }
        }
        .padding(7)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }
}

struct CreatureDetailWeightChart: View {
    let identifier: String
    /// 값이 없으면 기록 안내 문구를 보여 준다.
    var values: (latest: String, minimum: String, maximum: String)?

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("체중 변화")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if let values {
                    Text(values.latest).font(.custom("Jua", size: 11, relativeTo: .caption))
                }
            }
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: 19)

            if let values {
                graph
                HStack {
                    Text(values.minimum)
                    Spacer()
                    Text(values.maximum)
                }
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
            } else {
                Text("체중을 두 번 이상 기록하면 그래프가 그려져요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .padding(.vertical, 26)
                    .accessibilityIdentifier("\(identifier).empty")
            }
        }
        .padding(19)
        .frame(maxWidth: .infinity)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    private var graph: some View {
        ZStack(alignment: .topLeading) {
            Image("creature_detail_graph_upper_bound").offset(y: 13.5)
            Image("creature_detail_graph_lower_bound").offset(y: 103.5)
            Image("creature_detail_graph_curve").offset(x: 5.1, y: 12.9)
            Image("creature_detail_graph_endpoint_outline").offset(x: 289.8, y: 13.5)
            Image("creature_detail_graph_endpoint_dot").offset(x: 293.7, y: 17.5)
        }
        .frame(width: 304, height: 120, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

struct CreatureDetailSectionHeader: View {
    let title: String
    var titleIdentifier = ""
    var showAllIdentifier = ""
    var onShowAll: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(titleIdentifier)
            Spacer()
            if let onShowAll {
                Button(action: onShowAll) {
                    Text("전체 보기")
                        .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                        .tracking(-0.2)
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .frame(minHeight: 20)
                        .contentShape(Rectangle().inset(by: -12))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(showAllIdentifier)
            }
        }
        .padding(.top, 4)
    }
}

struct CreatureDetailRecord: Identifiable {
    enum Kind {
        case weight, feeding

        var title: String { self == .weight ? "체중" : "급여" }
        var asset: String { self == .weight ? "creature_detail_recent_weight" : "creature_detail_recent_feeding" }
    }

    let id: String
    let kind: Kind
    let detail: String
    let date: String

    static let samples = [
        CreatureDetailRecord(id: "weight-1020", kind: .weight, detail: "53.4g · +1.4g", date: "10.20"),
        CreatureDetailRecord(id: "feeding-1016", kind: .feeding, detail: "귀뚜라미 5마리", date: "10.16"),
        CreatureDetailRecord(id: "weight-1013", kind: .weight, detail: "52.0g · +0.5g", date: "10.13")
    ]
}

struct CreatureDetailRecords: View {
    let idPrefix: String
    let records: [CreatureDetailRecord]
    /// 확인용 '삭제' 버튼을 펼친 기록.
    var armedID: String?
    var onOpen: (() -> Void)?
    var onConfirmDelete: (String) -> Void = { _ in }
    let onDelete: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(records) { record in
                if record.id != records.first?.id {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }
                row(record)
            }
        }
        .padding(.leading, 17)
        .padding(.trailing, 11)
        .padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).records")
    }

    private func row(_ record: CreatureDetailRecord) -> some View {
        HStack(spacing: 4) {
            if let onOpen {
                Button(action: onOpen) { content(record) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("\(idPrefix).record.\(record.id)")
            } else {
                content(record)
            }

            if record.id == armedID {
                Button { onConfirmDelete(record.id) } label: {
                    Text("삭제")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.clay)
                        .frame(minHeight: 14)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(CreatureDetailStyle.amber, in: Capsule())
                        .overlay { Capsule().strokeBorder(CreatureDetailStyle.line, lineWidth: 1) }
                        .contentShape(Rectangle().inset(by: -9))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(record.date) \(record.kind.title) 기록 삭제")
                .accessibilityIdentifier("\(idPrefix).record.confirmDelete.\(record.id)")
            } else {
                Button { onDelete(record.id) } label: {
                    Image("creature_detail_recent_delete")
                        .frame(width: 26, height: 26)
                        .contentShape(Rectangle().inset(by: -9))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(record.date) \(record.kind.title) 기록 삭제")
                .accessibilityIdentifier("\(idPrefix).record.delete.\(record.id)")
            }
        }
    }

    private func content(_ record: CreatureDetailRecord) -> some View {
        CreatureRecordRow(
            asset: record.kind.asset,
            title: record.kind.title,
            detail: record.detail,
            time: record.date,
            titleIdentifier: "\(idPrefix).record.title.\(record.id)",
            detailIdentifier: "\(idPrefix).record.detail.\(record.id)"
        )
    }
}

/// Figma 공통 기록 행. 개체 상세의 최근 기록과 기록 전체가 함께 쓴다.
struct CreatureRecordRow: View {
    let asset: String
    let title: String
    let detail: String
    let time: String
    var titleIdentifier = ""
    var detailIdentifier = ""

    var body: some View {
        HStack(spacing: 14) {
            Image(asset)
                .frame(width: 34, height: 34)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityIdentifier(titleIdentifier)
                Text(detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier(detailIdentifier)
            }
            Spacer(minLength: 4)
            Text(time)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

/// Figma 공통 선택 알약. 선택하면 흰 바탕과 그림자로 바뀐다.
struct FigmaChoicePill: View {
    let title: String
    let isSelected: Bool
    var isOnWhite = false

    var body: some View {
        if isSelected {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 16)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .figmaSelectedSurface(in: Capsule())
                .fixedSize()
        } else {
            CreatureDetailPill(title: title, color: CreatureDetailStyle.secondary, isOnWhite: isOnWhite)
        }
    }
}

struct CreatureDetailManagement: View {
    private let items: [(title: String, asset: String)] = [
        ("성장 앨범", "creature_detail_manage_camera"),
        ("합사 보기", "creature_detail_manage_home"),
        ("번식 기록", "creature_detail_manage_egg"),
        ("쿨링(휴면) 모드", "creature_detail_manage_thermo")
    ]

    let idPrefix: String
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Button { onSelect(item.title) } label: {
                    HStack(spacing: 10) {
                        Image(item.asset)
                            .resizable()
                            .frame(width: 18, height: 18)
                            .accessibilityIdentifier("\(idPrefix).management.icon.\(index)")
                        Text(item.title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(CreatureDetailStyle.ink)
                        Spacer(minLength: 0)
                        Text("준비 중")
                            .font(.custom("Jua", size: 10, relativeTo: .caption))
                            .foregroundStyle(CreatureDetailStyle.secondary)
                            .frame(minHeight: 13)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(CreatureDetailStyle.badge, in: Capsule())
                            .accessibilityIdentifier("\(idPrefix).management.badge.\(index)")
                        Image("creature_detail_manage_chevron").accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 47)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(item.title), 준비 중")
                .accessibilityIdentifier("\(idPrefix).management.\(index)")
            }
        }
        .padding(.horizontal, 19)
        .padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).management")
    }
}
