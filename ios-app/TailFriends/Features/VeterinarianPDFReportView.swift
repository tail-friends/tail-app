import SwiftUI

struct VeterinarianPDFReportView: View {
    @Environment(\.dismiss) private var dismiss
    private let onBack: (() -> Void)?
    @State private var notice: ReportNotice?

    init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("VetReportBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                VStack(spacing: 18) {
                    header
                    reportCard
                    Spacer(minLength: 0)
                    Button { notice = .save } label: {
                        Text("PDF 저장")
                            .font(.custom("Jua", size: 16))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(Color(red: 49.0 / 255.0, green: 118.0 / 255.0, blue: 99.0 / 255.0), in: Capsule())
                            .shadow(color: Color(red: 49.0 / 255.0, green: 118.0 / 255.0, blue: 99.0 / 255.0).opacity(0.18), radius: 10, x: 0, y: 4)
                    }
                    .accessibilityIdentifier("vetPDF.save")
                }
                .padding(.horizontal, 24)
                .padding(.top, 58)
                .padding(.bottom, 24)
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .alert(item: $notice) { item in
            Alert(title: Text("미리보기"), message: Text(item.message), dismissButton: .default(Text("확인")))
        }
    }

    private var header: some View {
        HStack {
            Button {
                if let onBack {
                    onBack()
                } else {
                    dismiss()
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.85), in: RoundedRectangle(cornerRadius: 18))
            }
            .accessibilityIdentifier("vetPDF.back")
            .accessibilityLabel("뒤로 가기")
            Spacer()
            Text("PDF 리포트")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))
                .accessibilityIdentifier("vetPDF.title")
            Spacer()
            Button { notice = .share } label: {
                Text("공유")
                    .font(.custom("Jua", size: 12))
                    .foregroundStyle(Color(red: 0.42, green: 0.40, blue: 0.37))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.85), in: Capsule())
            }
            .accessibilityIdentifier("vetPDF.share")
        }
        .frame(height: 44)
    }

    private var reportCard: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("욱이 건강 리포트")
                        .font(.custom("Jua", size: 16))
                        .foregroundStyle(ink)
                    Text("레오파드 게코 · 수컷 · 2024.07.12 해칭")
                        .font(.custom("Jua", size: 11))
                        .foregroundStyle(muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 8)
                Text("2026.07–10")
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(muted)
            }

            chart
            metric("체중", "48.1g → 53.4g (+5.3g)")
            metric("급여", "22회 · 안 먹음 2회")
            metric("탈피", "4회 · 평균 21일 · 부분 탈피 1회")
            metric("진료", "없음")

            Text("꼬리친구에서 생성 · 참고용 자료예요")
                .font(.custom("Jua", size: 10))
                .foregroundStyle(muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 2)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 24)
        .background(.white, in: RoundedRectangle(cornerRadius: 10))
        .shadow(color: Color(red: 0.20, green: 0.16, blue: 0.12).opacity(0.12), radius: 15, x: 0, y: 8)
    }

    private var chart: some View {
        GeometryReader { proxy in
            ZStack {
                Image("VetReportGrid")
                    .resizable()
                    .frame(width: 298, height: 61)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 10)
                Image("VetReportLine")
                    .resizable()
                    .frame(width: 291.391, height: 51.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 3.3)
                    .padding(.top, 11.25)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(height: 80)
        .accessibilityElement()
        .accessibilityLabel("기간별 체중 변화 그래프")
        .accessibilityIdentifier("vetPDF.weightChart")
    }

    private func metric(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title).foregroundStyle(muted)
            Spacer()
            Text(value).foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.75)
        }
        .font(.custom("Jua", size: 12))
        .padding(.top, 8)
        .overlay(alignment: .top) { Rectangle().fill(Color(red: 0.90, green: 0.88, blue: 0.84)).frame(height: 0.7) }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("vetPDF.metric.\(title)")
    }

    private var ink: Color { Color(red: 0.17, green: 0.16, blue: 0.14) }
    private var muted: Color { Color(red: 0.42, green: 0.40, blue: 0.37) }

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
