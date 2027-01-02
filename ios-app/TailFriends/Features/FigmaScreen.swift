import SwiftUI

/// Figma 공통 화면 틀: 고정 머리글, 스크롤 내용, 화면 아래에서 34pt에 놓이는 버튼.
struct FigmaScreen<Trailing: View, Content: View, Bottom: View>: View {
    /// 머리글 가운데가 글자가 아닌 화면은 비워 두고 `trailing`에 직접 넣는다.
    let title: String
    let idPrefix: String
    /// 제목 식별자가 `idPrefix.title`이 아닌 화면만 넘긴다.
    var titleIdentifier: String?
    var warmY: CGFloat = 500
    var spacing: CGFloat = 18
    /// 뒤로 대신 닫기 버튼을 쓰는 화면. 식별자도 `idPrefix.close`가 된다.
    var isClose = false
    let onBack: () -> Void
    @ViewBuilder var trailing: () -> Trailing
    @ViewBuilder var content: () -> Content
    @ViewBuilder var bottom: () -> Bottom

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                header
                    .frame(maxWidth: 342, minHeight: 44)
                    .padding(.horizontal, 24)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: spacing, content: content)
                        .frame(maxWidth: 342)
                        .padding(.horizontal, 24)
                        .padding(.vertical, spacing)
                        .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier("\(idPrefix).scroll")

                bottom()
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.bottom, max(0, 34 - geometry.safeAreaInsets.bottom))
            }
            // Figma에서 머리글은 화면 위에서 58pt 아래에 있다.
            .padding(.top, max(4, 58 - geometry.safeAreaInsets.top))
        }
        .background { FigmaBackground(warmY: warmY).ignoresSafeArea() }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        ZStack {
            if !title.isEmpty {
                Text(title)
                    .font(.custom("Jua", size: 14, relativeTo: .headline))
                    .tracking(-0.2)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier(titleIdentifier ?? "\(idPrefix).title")
            }

            HStack {
                FigmaBackButton(identifier: "\(idPrefix).\(isClose ? "close" : "back")", isClose: isClose, action: onBack)
                Spacer()
                trailing()
            }
        }
    }
}

/// 구분선이 카드 끝까지 이어지는 Figma 목록 카드. 행의 안쪽 여백은 행이 정한다.
struct FigmaListCard<Item: Identifiable, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        VStack(spacing: 0) {
            ForEach(items) { item in
                if item.id != items.first?.id {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }
                row(item)
            }
        }
        .padding(1)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }
}

/// Figma 공통 유리 버튼(기본 높이 50).
struct FigmaGlassButton: View {
    let title: String
    let identifier: String
    /// 화면의 보조 버튼은 더 옅고 그림자가 없다.
    var isSubtle = false
    var height: CGFloat = 50
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(maxWidth: .infinity, minHeight: height)
                .figmaGlass(in: Capsule(), from: isSubtle ? 0.7 : 0.94, to: isSubtle ? 0.35 : 0.64, isElevated: !isSubtle)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}

/// 화면 가운데에 뜨는 Figma 확인 창(폭 310, 높이 148).
struct FigmaConfirmationDialog: View {
    let title: String
    let message: String
    let idPrefix: String
    let confirmTitle: String
    /// 되돌릴 수 없는 동작은 확인 버튼이 빨간색이다.
    var isDestructive = false
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        ZStack {
            CreatureDetailStyle.green.opacity(0.28)
                .accessibilityHidden(true)

            card
                .frame(maxWidth: 310)
                .padding(.horizontal, 24)
        }
        // Figma처럼 안전 영역이 아니라 화면 전체의 가운데에 놓는다.
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var card: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text(title)
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 22)
                    .accessibilityIdentifier("\(idPrefix).title")

                Text(message)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.secondary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("\(idPrefix).message")
            }

            HStack(spacing: 8) {
                Button(action: onCancel) {
                    label("취소", color: CreatureDetailStyle.ink)
                        .figmaGlass(in: Capsule(), from: 0.7, to: 0.35, isOnWhite: true)
                }
                .accessibilityIdentifier("\(idPrefix).cancel")

                Button(action: onConfirm) {
                    label(confirmTitle, color: isDestructive ? .white : CreatureDetailStyle.ink)
                        .background {
                            Capsule()
                                .fill(isDestructive ? CreatureDetailStyle.danger : CreatureDetailStyle.amber)
                                .overlay { Capsule().strokeBorder(CreatureDetailStyle.line, lineWidth: 1) }
                                .shadow(color: Color(red: 128 / 255, green: 77 / 255, blue: 64 / 255).opacity(0.1), radius: 4, y: 2)
                        }
                }
                .accessibilityIdentifier("\(idPrefix).confirm")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 21)
        .padding(.top, 25)
        .padding(.bottom, 17)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.white)
                .shadow(color: Color(red: 31 / 255, green: 28 / 255, blue: 26 / 255).opacity(0.16), radius: 20, y: 20)
        }
    }

    private func label(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .tracking(-0.2)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Capsule())
    }
}

/// 선택하면 초록색으로 채워지는 Figma 알약.
struct FigmaAccentPill: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(isSelected ? .white : CreatureDetailStyle.secondary)
            .frame(minHeight: 19)
            .padding(.horizontal, 15)
            .padding(.vertical, 8)
            .figmaAccentSurface(in: Capsule(), isSelected: isSelected)
            .contentShape(Rectangle().inset(by: -4))
            .fixedSize()
    }
}

extension View {
    /// 선택 여부에 따라 초록색 또는 유리 표면을 깐다.
    @ViewBuilder
    func figmaAccentSurface<S: InsettableShape>(in shape: S, isSelected: Bool) -> some View {
        if isSelected {
            figmaSelectedSurface(in: shape, fill: CreatureDetailStyle.green)
        } else {
            figmaGlass(in: shape, from: 0.94, to: 0.64)
        }
    }
}

/// 목록 행의 제목(13pt)과 설명(11pt).
struct FigmaRowText: View {
    let title: String
    let detail: String
    var titleColor = CreatureDetailStyle.ink
    var detailColor = CreatureDetailStyle.tertiary
    var titleIdentifier = ""
    var detailIdentifier = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(titleColor)
                .frame(minHeight: 19)
                .accessibilityIdentifier(titleIdentifier)
            Text(detail)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(detailColor)
                .frame(minHeight: 14)
                .accessibilityIdentifier(detailIdentifier)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 목록 위의 작은 제목(13pt, 위 여백 4).
struct FigmaSectionTitle: View {
    let title: String
    let identifier: String

    var body: some View {
        Text(title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: 19)
            .padding(.top, 4)
            .accessibilityIdentifier(identifier)
    }
}

/// 상태를 색으로 나타내는 작은 배지(높이 20).
struct FigmaStatusBadge: View {
    enum Tone { case danger, warning, success, neutral }

    let title: String
    let tone: Tone

    var body: some View {
        Text(title)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(foreground)
            .frame(minHeight: 14)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
            .fixedSize()
    }

    private var foreground: Color {
        switch tone {
        case .danger: CreatureDetailStyle.clay
        case .warning: CreatureDetailStyle.warning
        case .success: Color(red: 51 / 255, green: 107 / 255, blue: 65 / 255)
        case .neutral: CreatureDetailStyle.secondary
        }
    }

    private var background: Color {
        switch tone {
        case .danger: Color(red: 251 / 255, green: 227 / 255, blue: 223 / 255)
        case .warning: Color(red: 251 / 255, green: 235 / 255, blue: 211 / 255)
        case .success: Color(red: 228 / 255, green: 238 / 255, blue: 223 / 255)
        case .neutral: CreatureDetailStyle.badge
        }
    }
}

/// 이름 첫 글자가 들어간 원(지름 36).
struct FigmaPetAvatar: View {
    let initial: String
    /// 캐릭터가 없는 개체는 흰 바탕에 진한 글자다.
    var isPlain = false

    var body: some View {
        Text(initial)
            .font(.custom("Jua", size: isPlain ? 13 : 10))
            .tracking(-0.1)
            .foregroundStyle(isPlain ? CreatureDetailStyle.ink : .white)
            .frame(width: 36, height: 36)
            .background(isPlain ? .white : CreatureDetailStyle.green, in: Circle())
            .overlay { Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1) }
            .accessibilityHidden(true)
    }
}

/// 줄 높이 19pt인 Figma 본문(13pt).
struct FigmaBodyText: View {
    let text: String
    let identifier: String

    var body: some View {
        Text(text)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .lineSpacing(6)
            .foregroundStyle(CreatureDetailStyle.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 3)
            .accessibilityIdentifier(identifier)
    }
}

/// 이용약관과 개인정보 처리방침이 함께 쓰는 Figma 조항 화면.
struct FigmaArticleScreen: View {
    let title: String
    let effectiveDate: String
    let idPrefix: String
    let articles: [(number: Int, title: String, body: String)]
    let onBack: () -> Void

    var body: some View {
        FigmaScreen(title: title, idPrefix: idPrefix, warmY: 570, spacing: 20, onBack: onBack) {
            EmptyView()
        } content: {
            Text(effectiveDate)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("\(idPrefix).effectiveDate")

            VStack(alignment: .leading, spacing: 16) {
                ForEach(articles, id: \.number) { article in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(article.title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(CreatureDetailStyle.ink)
                            .frame(minHeight: 19)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("\(idPrefix).article.\(article.number).title")

                        FigmaBodyText(text: article.body, identifier: "\(idPrefix).article.\(article.number).body")
                    }
                }
            }
            .padding(21)
            .frame(maxWidth: .infinity, alignment: .leading)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        } bottom: {
            EmptyView()
        }
    }
}

/// 입력 칸 위의 항목 이름. Figma에서 필수 항목 이름만 12pt다.
struct FigmaFieldLabel: View {
    let title: String
    var isRequired = false
    var requiredColor = CreatureDetailStyle.ink
    var alignment: VerticalAlignment = .top

    var body: some View {
        HStack(alignment: alignment, spacing: 3) {
            Text(title)
                .font(.custom("Jua", size: isRequired ? 12 : 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: isRequired ? 16 : 14)
            if isRequired {
                Text("필수")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .tracking(-0.1)
                    .foregroundStyle(requiredColor)
                    .frame(minHeight: 14)
            }
        }
    }
}
