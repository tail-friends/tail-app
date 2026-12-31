import SwiftUI

struct CareGuideView: View {
    var onBack: () -> Void

    var body: some View {
        FigmaScreen(title: "사육 가이드", idPrefix: "careGuide", warmY: 552, onBack: onBack) {
            EmptyView()
        } content: {
            profile
            ForEach(CareGuideExamples.sections) { CareGuideCard(guide: $0) }
        } bottom: {
            EmptyView()
        }
    }

    private var profile: some View {
        HStack(spacing: 12) {
            Text("레")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(CreatureDetailStyle.green, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text("레오파드 게코")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityIdentifier("careGuide.profile.name")

                Text("관리자 작성 · 2026.10.02 수정")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("careGuide.profile.metadata")
            }
        }
    }
}

struct CareGuidePreviewHost: View {
    @State private var isShowingGuide = true

    var body: some View {
        Group {
            if isShowingGuide {
                CareGuideView(onBack: { isShowingGuide = false })
            } else {
                VStack(spacing: 12) {
                    Text("15 · 사육 가이드")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(CreatureDetailStyle.ink)

                    Text("내용은 Figma 사육 가이드 예시예요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("careGuide.preview.disclosure")

                    Button("다시 열기") {
                        isShowingGuide = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("careGuide.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}

#Preview {
    CareGuideView(onBack: {})
}
