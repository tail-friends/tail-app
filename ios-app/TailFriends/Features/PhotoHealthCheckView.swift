import SwiftUI

struct PhotoHealthCheckView: View {
    private let onBack: () -> Void

    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(title: "사진 건강 체크", idPrefix: "photoHealth", onBack: onBack) {
            EmptyView()
        } content: {
            petSummary
            resultCard
            disclaimer
            actions
        } bottom: {
            EmptyView()
        }
        .alert("미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private var petSummary: some View {
        HStack(spacing: 12) {
            Text("욱")
                .font(.custom("Jua", size: 20, relativeTo: .title3))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(CreatureDetailStyle.green, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)

            FigmaRowText(
                title: "욱이 · 10월 20일 사진",
                detail: "5개 항목 중 확인 필요 1개",
                detailColor: CreatureDetailStyle.secondary,
                titleIdentifier: "photoHealth.photoTitle",
                detailIdentifier: "photoHealth.summary"
            )
        }
    }

    private var resultCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(PhotoHealthResult.samples.enumerated()), id: \.offset) { index, result in
                if index > 0 {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }

                HStack(spacing: 12) {
                    FigmaRowText(
                        title: result.title,
                        detail: result.detail,
                        titleIdentifier: "photoHealth.row.\(index).title",
                        detailIdentifier: "photoHealth.row.\(index).detail"
                    )
                    FigmaStatusBadge(title: result.status.title, tone: result.status.tone)
                        .accessibilityIdentifier("photoHealth.row.\(index).status")
                }
                .padding(.vertical, 14)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("photoHealth.row.\(index)")
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoHealth.results")
    }

    private var disclaimer: some View {
        FigmaBodyText(
            text: "이 결과는 참고용이에요. 이상이 의심되면 특수동물 병원에 문의하\n세요.",
            identifier: "photoHealth.disclaimer"
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(CreatureDetailStyle.badge, in: RoundedRectangle(cornerRadius: 12))
    }

    private var actions: some View {
        HStack(spacing: 8) {
            FigmaGlassButton(
                title: "다시 찍기", identifier: "photoHealth.retake", isSubtle: true, height: 48, action: showPreviewNotice
            )
            FigmaPrimaryButton(title: "진료 기록 남기기", identifier: "photoHealth.createVetRecord", action: showPreviewNotice)
        }
    }

    private func showPreviewNotice() {
        noticeMessage = "이 화면은 예시예요. 다시 촬영하거나 진료 기록을 저장하는 기능은 아직 연결되지 않았어요."
    }
}

private struct PhotoHealthResult {
    let title: String
    let detail: String
    let status: Status

    enum Status {
        case needsReview
        case good
        case unclear

        var title: String {
            switch self {
            case .needsReview: "확인 필요"
            case .good: "양호"
            case .unclear: "판단 불가"
            }
        }

        var tone: FigmaStatusBadge.Tone {
            switch self {
            case .needsReview: .warning
            case .good: .success
            case .unclear: .neutral
            }
        }
    }

    static let samples = [
        PhotoHealthResult(title: "남은 허물", detail: "발가락에 허물이 남아 보여요", status: .needsReview),
        PhotoHealthResult(title: "눈 상태", detail: "또렷하고 감기지 않았어요", status: .good),
        PhotoHealthResult(title: "꼬리 두께", detail: "이전 사진과 비슷해요", status: .good),
        PhotoHealthResult(title: "체형", detail: "척추·골반이 드러나지 않아요", status: .good),
        PhotoHealthResult(title: "피부", detail: "사진이 흐려 판단하기 어려워요", status: .unclear)
    ]
}

#Preview {
    PhotoHealthCheckView()
}
