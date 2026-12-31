import SwiftUI

struct VeterinarianPDFReportView: View {
    @Environment(\.dismiss) private var dismiss
    private let onBack: (() -> Void)?
    @State private var notice: ReportNotice?

    init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(title: "PDF 리포트", idPrefix: "vetPDF", onBack: { if let onBack { onBack() } else { dismiss() } }) {
            Button { notice = .share } label: { FigmaAccentPill(title: "공유", isSelected: false) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vetPDF.share")
        } content: {
            reportCard
        } bottom: {
            FigmaPrimaryButton(title: "PDF 저장", identifier: "vetPDF.save", height: 50) { notice = .save }
        }
        .alert(item: $notice) { item in
            Alert(title: Text("미리보기"), message: Text(item.message), dismissButton: .default(Text("확인")))
        }
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("욱이 건강 리포트")
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .tracking(-0.3)
                        .foregroundStyle(CreatureDetailStyle.ink)
                        .frame(minHeight: 23)
                    Text("레오파드 게코 · 수컷 · 2024.07.12 해칭")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(minHeight: 16)
                }
                Spacer(minLength: 8)
                Text("2026.07–10")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .fixedSize()
            }

            chart
            metric("체중", "48.1g → 53.4g (+5.3g)")
            metric("급여", "22회 · 안 먹음 2회")
            metric("탈피", "4회 · 평균 21일 · 부분 탈피 1회")
            metric("진료", "없음")

            Text("꼬리친구에서 생성 · 참고용 자료예요")
                .font(.custom("Jua", size: 10, relativeTo: .caption2))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 24)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(.white)
                .shadow(color: Color(red: 51 / 255, green: 41 / 255, blue: 31 / 255).opacity(0.12), radius: 15, y: 12)
        }
    }

    private var chart: some View {
        ZStack(alignment: .topLeading) {
            Image("VetReportGrid").offset(y: 9.5)
            Image("VetReportLine").offset(x: 3.3, y: 11.25)
        }
        .frame(width: 298, height: 80, alignment: .topLeading)
        .accessibilityElement()
        .accessibilityLabel("기간별 체중 변화 그래프")
        .accessibilityIdentifier("vetPDF.weightChart")
    }

    private func metric(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(CreatureDetailStyle.secondary)
            Spacer()
            Text(value).foregroundStyle(CreatureDetailStyle.ink).lineLimit(1).minimumScaleFactor(0.75)
        }
        .font(.custom("Jua", size: 12, relativeTo: .caption))
        .frame(minHeight: 17)
        .padding(.vertical, 8)
        .padding(.top, 1)
        .overlay(alignment: .top) { CreatureDetailStyle.line.frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("vetPDF.metric.\(title)")
    }

    private enum ReportNotice: String, Identifiable {
        case share, save
        var id: String { rawValue }
        var message: String {
            switch self {
            case .share: "디자인 미리보기로 공유 기능을 실행하지 않습니다."
            case .save: "디자인 미리보기로 실제 PDF 파일을 저장하지 않습니다."
            }
        }
    }
}
