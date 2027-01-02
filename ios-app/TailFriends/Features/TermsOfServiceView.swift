import SwiftUI

struct TermsOfServiceView: View {
    let onBack: () -> Void

    var body: some View {
        FigmaArticleScreen(
            title: TermsOfServiceContent.title,
            effectiveDate: TermsOfServiceContent.effectiveDate,
            idPrefix: "terms",
            articles: TermsOfServiceContent.articles.map { ($0.number, $0.title, $0.body) },
            onBack: onBack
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
