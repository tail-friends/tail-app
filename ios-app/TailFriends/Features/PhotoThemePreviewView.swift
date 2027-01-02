import SwiftUI

struct PhotoThemePreviewView: View {
    private let onBack: () -> Void

    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        FigmaScreen(title: "내 사육장 사진으로", idPrefix: "photoTheme", onBack: onBack) {
            EmptyView()
        } content: {
            sourcePhoto
            sectionTitle("읽어낸 요소", size: 12, height: 16, identifier: "photoTheme.extracted.heading")
            extractedElements
            sectionTitle("2D 배경 미리보기", size: 11, height: 14, identifier: "photoTheme.habitat.heading")
            habitatPreview
        } bottom: {
            actions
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

    private var sourcePhoto: some View {
        FigmaDiagonalGradient(stops: [
            .init(color: CreatureDetailStyle.secondary, location: 0.125),
            .init(color: CreatureDetailStyle.green, location: 0.75)
        ])
        .frame(height: 170)
        .clipShape(CreatureDetailStyle.card)
        .overlay(alignment: .topLeading) {
            Text("원본 사진")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .frame(minHeight: 19)
                .padding(.horizontal, 13)
                .padding(.vertical, 6)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                .padding(12)
                .accessibilityIdentifier("photoTheme.sourcePhoto.label")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.sourcePhoto")
    }

    private func sectionTitle(_ title: String, size: CGFloat, height: CGFloat, identifier: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: size, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: height)
            .accessibilityIdentifier(identifier)
    }

    private var extractedElements: some View {
        VStack(spacing: 0) {
            extractedRow(title: "바닥재", detail: "샌드 매트", swatch: "photo_theme_floor_swatch", identifier: "floor")
            CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
            extractedRow(title: "벽 색", detail: "짙은 회갈색", swatch: "photo_theme_wall_swatch", identifier: "wall")
            CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
            extractedRow(title: "주요 장식", detail: "바위 2 · 은신처 1 · 식물 1", identifier: "decoration")
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.extracted")
    }

    private func extractedRow(title: String, detail: String, swatch: String? = nil, identifier: String) -> some View {
        HStack(spacing: 12) {
            FigmaRowText(
                title: title,
                detail: detail,
                titleIdentifier: "photoTheme.row.\(identifier).title",
                detailIdentifier: "photoTheme.row.\(identifier).detail"
            )

            if let swatch {
                Image(swatch)
                    .resizable()
                    .frame(width: 18, height: 18)
                    .accessibilityLabel(title == "바닥재" ? "초록색" : "짙은 회갈색")
                    .accessibilityIdentifier("photoTheme.row.\(identifier).swatch")
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.row.\(identifier)")
    }

    private var habitatPreview: some View {
        let shape = RoundedRectangle(cornerRadius: 24)
        return Color(red: 0xE4 / 255.0, green: 0xDD / 255.0, blue: 0xD3 / 255.0)
            .frame(height: 150)
            .overlay { Image("photo_theme_icon").resizable().frame(width: 28, height: 24) }
            .overlay(alignment: .topLeading) {
                Image("photo_theme_rock").resizable().frame(width: 70, height: 34).offset(x: 40, y: 100)
            }
            .overlay(alignment: .topLeading) {
                Image("photo_theme_hide").resizable().frame(width: 80, height: 44).offset(x: 210, y: 104)
            }
            .clipShape(shape)
            .overlay { shape.strokeBorder(.white.opacity(0.9), lineWidth: 1) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("사육장 배경 예시, 바위와 은신처")
            .accessibilityIdentifier("photoTheme.habitat")
    }

    private var actions: some View {
        HStack(spacing: 8) {
            FigmaGlassButton(title: "다시 시도", identifier: "photoTheme.retake", isSubtle: true, height: 48) {
                noticeMessage = "이 화면은 예시예요. 사진을 다시 선택하는 기능은 아직 연결되지 않았어요."
            }
            FigmaPrimaryButton(title: "평소 사육장으로", identifier: "photoTheme.usualHabitat") {
                noticeMessage = "이 화면은 예시예요. 평소 사육장으로 바꾸는 기능은 아직 연결되지 않았어요."
            }
        }
    }
}

struct PhotoThemePreviewHost: View {
    @State private var isShowingScreen = true
    @State private var showsDisclosure = true

    var body: some View {
        Group {
            if isShowingScreen {
                PhotoThemePreviewView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("12-1 · 사진으로 테마 만들기")
                        .font(.custom("Jua", size: 18, relativeTo: .title3))
                        .foregroundStyle(CreatureDetailStyle.ink)

                    Text("사진과 읽어낸 요소는 Figma 예시예요. 사진을 선택하거나 업로드하거나 사육장 설정을 바꾸지 않아요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("photoTheme.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16, relativeTo: .body))
                    .accessibilityIdentifier("photoTheme.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255).ignoresSafeArea())
            }
        }
        .preferredColorScheme(.light)
        .alert("디자인 미리보기", isPresented: $showsDisclosure) {
            Button("미리보기 열기") { }
            Button("취소", role: .cancel) { isShowingScreen = false }
        } message: {
            Text("화면의 사육장 사진과 읽어낸 정보는 예시예요. 실제 사진 선택·업로드·분석이나 사육장 설정 변경은 실행되지 않아요.")
        }
    }
}
