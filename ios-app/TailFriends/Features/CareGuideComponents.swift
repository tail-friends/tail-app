import SwiftUI

struct CareGuideCard: View {
    let guide: CareGuideSection

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(guide.title)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 19)
                .accessibilityIdentifier("careGuide.section.\(guide.id).title")

            FigmaBodyText(text: guide.detail, identifier: "careGuide.section.\(guide.id).detail")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(19)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("careGuide.section.\(guide.id)")
    }
}
