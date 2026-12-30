import SwiftUI

/// Figma "공통 · 오류 화면"의 실패 안내 토스트.
struct FailureToast: View {
    let message: String
    let identifier: String

    var body: some View {
        Text(message)
            .font(.custom("Jua", size: 13))
            .tracking(-0.1)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 16)
            .frame(height: 39)
            .background(
                Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
                    .shadow(.inner(color: .white.opacity(0.14), radius: 0, y: 1)),
                in: Capsule()
            )
            .allowsHitTesting(false)
            .accessibilityIdentifier(identifier)
    }
}
