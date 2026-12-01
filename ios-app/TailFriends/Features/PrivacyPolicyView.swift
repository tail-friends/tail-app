import SwiftUI

struct PrivacyPolicyView: View {
    var onBack: () -> Void

    private let ink = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    private let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    private let tertiary = Color(red: 0x73 / 255.0, green: 0x6E / 255.0, blue: 0x65 / 255.0)

    var body: some View {
        ZStack {
            GeometryReader { geometry in
                Image("privacy_policy_background")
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
                        Text(PrivacyPolicyContent.effectiveDate)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(tertiary)
                            .accessibilityIdentifier("privacyPolicy.effectiveDate")

                        articleCard
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 2)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityIdentifier("privacyPolicy.scroll")
            }
        }
        .preferredColorScheme(.light)
    }

    private var navigationHeader: some View {
        ZStack {
            Text(PrivacyPolicyContent.title)
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(ink)
                .accessibilityIdentifier("privacyPolicy.title")

            HStack {
                Button(action: onBack) {
                    Image("privacy_policy_back")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                        .shadow(color: Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0).opacity(0.08), radius: 8, x: 0, y: 3)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("privacyPolicy.back")

                Spacer(minLength: 0)
            }
        }
        .frame(height: 44)
    }

    private var articleCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(PrivacyPolicyContent.articles) { article in
                VStack(alignment: .leading, spacing: 12) {
                    Text(article.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("privacyPolicy.article.\(article.number).title")

                    Text(article.body)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("privacyPolicy.article.\(article.number).body")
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
                .stroke(.white.opacity(0.9), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0).opacity(0.08), radius: 16, x: 0, y: 6)
        .accessibilityElement(children: .contain)
    }
}

struct PrivacyPolicyPreviewHost: View {
    @State private var shouldShowPolicy = false
    @State private var isNoticePresented = true

    var body: some View {
        Group {
            if shouldShowPolicy {
                PrivacyPolicyView(onBack: { shouldShowPolicy = false })
            } else {
                LoginView()
            }
        }
        .alert("디자인 미리보기", isPresented: $isNoticePresented) {
            Button("취소", role: .cancel) {}
            Button("미리보기 열기") {
                shouldShowPolicy = true
            }
        } message: {
            Text(PrivacyPolicyContent.previewNotice)
        }
    }
}

#Preview {
    PrivacyPolicyView(onBack: {})
}
