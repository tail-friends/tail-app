import SwiftUI

struct PrivacyPolicyView: View {
    let onBack: () -> Void

    var body: some View {
        FigmaArticleScreen(
            title: PrivacyPolicyContent.title,
            effectiveDate: PrivacyPolicyContent.effectiveDate,
            idPrefix: "privacyPolicy",
            articles: PrivacyPolicyContent.articles.map { ($0.number, $0.title, $0.body) },
            onBack: onBack
        )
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
