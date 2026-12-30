import SwiftUI

struct PhotoHealthCheckView: View {
    private let onBack: () -> Void

    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("data_photos_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    navigationHeader
                    petSummary
                        .padding(.top, 18)
                    resultCard
                        .padding(.top, 18)
                    disclaimer
                        .padding(.top, 18)
                    actions
                        .padding(.top, 18)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .frame(maxWidth: 390, maxHeight: .infinity, alignment: .top)
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
        .alert("미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("사진 건강 체크")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(PhotoHealthPalette.ink)
                .accessibilityIdentifier("photoHealth.title")

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(PhotoHealthPalette.ink)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.76), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("photoHealth.back")

                Spacer(minLength: 0)
                Color.clear
                    .frame(width: 44, height: 44)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var petSummary: some View {
        HStack(spacing: 12) {
            Text("욱")
                .font(.custom("Jua", size: 18, relativeTo: .title3))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(PhotoHealthPalette.green, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("욱이 · 10월 20일 사진")
                    .font(.custom("Jua", size: 12, relativeTo: .body))
                    .foregroundStyle(PhotoHealthPalette.ink)
                    .accessibilityIdentifier("photoHealth.photoTitle")

                Text("5개 항목 중 확인 필요 1개")
                    .font(.custom("Jua", size: 10, relativeTo: .caption2))
                    .foregroundStyle(PhotoHealthPalette.secondary)
                    .accessibilityIdentifier("photoHealth.summary")
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 72)
    }

    private var resultCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(PhotoHealthResult.samples.enumerated()), id: \.offset) { index, result in
                if index > 0 {
                    Rectangle()
                        .fill(PhotoHealthPalette.divider)
                        .frame(height: 1)
                        .padding(.horizontal, 17)
                        .accessibilityHidden(true)
                }

                resultRow(result, index: index)
            }
        }
        .padding(.vertical, 0.5)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.82), .white.opacity(0.48)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: PhotoHealthPalette.shadow, radius: 14, x: 0, y: 6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoHealth.results")
    }

    private func resultRow(_ result: PhotoHealthResult, index: Int) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(result.title)
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(PhotoHealthPalette.ink)
                    .accessibilityIdentifier("photoHealth.row.\(index).title")

                Text(result.detail)
                    .font(.custom("Jua", size: 10, relativeTo: .caption2))
                    .foregroundStyle(PhotoHealthPalette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                    .accessibilityIdentifier("photoHealth.row.\(index).detail")
            }

            Spacer(minLength: 0)

            Text(result.status.title)
                .font(.custom("Jua", size: 9, relativeTo: .caption2))
                .foregroundStyle(result.status.foreground)
                .padding(.horizontal, 8)
                .frame(height: 20)
                .background(result.status.background, in: Capsule())
                .accessibilityIdentifier("photoHealth.row.\(index).status")
        }
        .padding(.horizontal, 17)
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoHealth.row.\(index)")
    }

    private var disclaimer: some View {
        Text("이 결과는 참고용이에요. 이상이 의심되면 특수동물 병원에 문의하\n세요.")
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(PhotoHealthPalette.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .padding(.horizontal, 14)
            .background(.white.opacity(0.34), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityIdentifier("photoHealth.disclaimer")
    }

    private var actions: some View {
        HStack(spacing: 8) {
            Button("다시 찍기") {
                showPreviewNotice()
            }
            .buttonStyle(PhotoHealthSecondaryButtonStyle())
            .accessibilityIdentifier("photoHealth.retake")

            Button("진료 기록 남기기") {
                showPreviewNotice()
            }
            .buttonStyle(PhotoHealthPrimaryButtonStyle())
            .accessibilityIdentifier("photoHealth.createVetRecord")
        }
        .frame(height: 48)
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

        var foreground: Color {
            switch self {
            case .needsReview: Color(red: 0.63, green: 0.34, blue: 0.06)
            case .good: Color(red: 0.30, green: 0.47, blue: 0.32)
            case .unclear: PhotoHealthPalette.secondary
            }
        }

        var background: Color {
            switch self {
            case .needsReview: Color(red: 0.98, green: 0.90, blue: 0.78)
            case .good: Color(red: 0.89, green: 0.94, blue: 0.87)
            case .unclear: Color.white.opacity(0.36)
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

private enum PhotoHealthPalette {
    static let ink = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    static let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    static let divider = Color(red: 0xD9 / 255.0, green: 0xD4 / 255.0, blue: 0xC8 / 255.0).opacity(0.72)
    static let green = Color(red: 0x2F / 255.0, green: 0x6B / 255.0, blue: 0x57 / 255.0)
    static let shadow = Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0).opacity(0.08)
}

private struct PhotoHealthSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .foregroundStyle(PhotoHealthPalette.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(.white.opacity(configuration.isPressed ? 0.56 : 0.76), in: Capsule())
            .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
    }
}

private struct PhotoHealthPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(PhotoHealthPalette.green.opacity(configuration.isPressed ? 0.86 : 1), in: Capsule())
            .shadow(color: PhotoHealthPalette.shadow, radius: 8, x: 0, y: 4)
    }
}

#Preview {
    PhotoHealthCheckView()
}
