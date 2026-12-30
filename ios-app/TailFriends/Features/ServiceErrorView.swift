import SwiftUI

/// Figma "공통 · 오류 화면"의 전체 화면 안내 카드.
struct ServiceErrorView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String
    let onAction: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                FigmaBackground()

                card
                    .frame(width: min(330, geometry.size.width - 40))
                    // Figma 844pt 프레임에서 카드 중심은 y=400이다.
                    .position(x: geometry.size.width / 2, y: geometry.size.height * 400 / 844)
            }
        }
        .background(FeedingDialPalette.canvas)
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var card: some View {
        VStack(spacing: 0) {
            Image(icon)
                .resizable()
                .frame(width: 28, height: 28)
                .frame(width: 64, height: 64)
                .background(Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255), in: Circle())
                .accessibilityHidden(true)

            Text(title)
                .font(.custom("Jua", size: 19))
                .foregroundStyle(FeedingDialPalette.primary)
                .frame(height: 24)
                .padding(.top, 20)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("serviceError.title")

            Text(message)
                .font(.custom("Jua", size: 13))
                .lineSpacing(6.5)
                .foregroundStyle(FeedingDialPalette.secondary)
                .multilineTextAlignment(.center)
                .frame(minHeight: 40)
                .padding(.top, 8)
                .accessibilityIdentifier("serviceError.message")

            Button(action: onAction) {
                Text(actionTitle)
                    .font(.custom("Jua", size: 14))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(FeedingDialPalette.forest, in: Capsule())
                    .overlay { Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1) }
                    .shadow(color: FeedingDialPalette.shadow, radius: 10, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .padding(.top, 24)
            .accessibilityIdentifier("serviceError.action")
        }
        .padding(.horizontal, 25)
        .padding(.top, 33)
        .padding(.bottom, 25)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
    }
}
