import SwiftUI

struct TermsOfServiceView: View {
    let onBack: () -> Void

    private let primary = Color(red: 43.0 / 255.0, green: 42.0 / 255.0, blue: 38.0 / 255.0)
    private let secondary = Color(red: 107.0 / 255.0, green: 103.0 / 255.0, blue: 94.0 / 255.0)
    private let tertiary = Color(red: 115.0 / 255.0, green: 110.0 / 255.0, blue: 101.0 / 255.0)
    private let shadow = Color(red: 61.0 / 255.0, green: 51.0 / 255.0, blue: 41.0 / 255.0)

    var body: some View {
        ZStack {
            GeometryReader { geometry in
                Image("terms_conditions_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
                    .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(TermsOfServiceContent.effectiveDate)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(tertiary)
                            .accessibilityIdentifier("terms.effectiveDate")

                        articleCard
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 2)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityIdentifier("terms.scroll")
            }
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text(TermsOfServiceContent.title)
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(primary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("terms.title")

            HStack {
                Button(action: onBack) {
                    Image("terms_conditions_back")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay(Circle().fill(backGradient))
                        }
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("terms.back")

                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private var articleCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(TermsOfServiceContent.articles) { article in
                VStack(alignment: .leading, spacing: 6) {
                    Text(article.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(primary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("terms.article.\(article.number).title")

                    Text(article.body)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .lineSpacing(3)
                        .foregroundStyle(secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("terms.article.\(article.number).body")
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.78), .white.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: shadow.opacity(0.08), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("terms.card")
    }

    private var backGradient: LinearGradient {
        LinearGradient(
            colors: [.white.opacity(0.94), .white.opacity(0.64)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct TermsOfServicePreviewHost: View {
    @State private var showsTerms = false
    @State private var isPreviewNoticePresented = true

    var body: some View {
        Group {
            if showsTerms {
                TermsOfServiceView(onBack: { showsTerms = false })
            } else {
                LoginView()
            }
        }
        .alert("디자인 미리보기", isPresented: $isPreviewNoticePresented) {
            Button("취소", role: .cancel) {}
            Button("미리보기 열기") {
                showsTerms = true
            }
        } message: {
            Text(TermsOfServiceContent.previewNotice)
        }
    }
}

#Preview {
    TermsOfServiceView(onBack: {})
}
