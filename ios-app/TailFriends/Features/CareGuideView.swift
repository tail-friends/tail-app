import SwiftUI

struct CareGuideView: View {
    var onBack: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                header
                profile

                VStack(spacing: 18) {
                    ForEach(CareGuideExamples.sections) { guide in
                        CareGuideCard(guide: guide)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 11)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background {
            Image("care_guide_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("care_guide_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Circle().fill(.white.opacity(0.74))
                            }
                    }
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    }
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("careGuide.back")

            Spacer(minLength: 0)

            Text("사육 가이드")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(CareGuidePalette.ink)
                .accessibilityIdentifier("careGuide.title")
                .allowsHitTesting(false)

            Spacer(minLength: 0)

            Color.clear
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var profile: some View {
        HStack(spacing: 12) {
            Text("레")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(CareGuidePalette.forest, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("레오파드 게코")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(CareGuidePalette.ink)
                    .accessibilityIdentifier("careGuide.profile.name")

                Text("관리자 작성 · 2026.10.02 수정")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CareGuidePalette.tertiary)
                    .accessibilityIdentifier("careGuide.profile.metadata")
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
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
                        .foregroundStyle(CareGuidePalette.ink)

                    Text("내용은 Figma 사육 가이드 예시예요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(CareGuidePalette.tertiary)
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
