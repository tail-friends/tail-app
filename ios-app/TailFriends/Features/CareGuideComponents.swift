import SwiftUI

struct CareGuideCard: View {
    let guide: CareGuideSection

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(guide.title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(CareGuidePalette.ink)
                .accessibilityIdentifier("careGuide.section.\(guide.id).title")
                .frame(minHeight: 19, alignment: .leading)

            Text(guide.detail)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(CareGuidePalette.secondary)
                .lineSpacing(10)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("careGuide.section.\(guide.id).detail")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: CareGuidePalette.shadow, radius: 16, x: 0, y: 8)
    }
}
