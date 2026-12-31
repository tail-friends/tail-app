import SwiftUI

/// Figma 공통 화면 틀: 고정 머리글, 스크롤 내용, 화면 아래에서 34pt에 놓이는 버튼.
struct FigmaScreen<Trailing: View, Content: View, Bottom: View>: View {
    let title: String
    let idPrefix: String
    var warmY: CGFloat = 500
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
                    VStack(alignment: .leading, spacing: 18, content: content)
                        .frame(maxWidth: 342)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 18)
                        .frame(maxWidth: .infinity)
                }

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
            Text(title)
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(CreatureDetailStyle.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("\(idPrefix).title")

            HStack {
                FigmaBackButton(identifier: "\(idPrefix).back", action: onBack)
                Spacer()
                trailing()
            }
        }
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
