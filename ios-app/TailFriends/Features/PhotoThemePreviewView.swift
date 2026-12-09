import SwiftUI

struct PhotoThemePreviewView: View {
    private let onBack: () -> Void

    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        ZStack {
            GeometryReader { geometry in
                Image("photo_theme_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()

            ScrollView(.vertical) {
                VStack(spacing: 18) {
                    navigationHeader
                    sourcePhoto
                    sectionTitle("읽어낸 요소", identifier: "photoTheme.extracted.heading")
                    extractedElements
                    sectionTitle("2D 배경 미리보기", identifier: "photoTheme.habitat.heading")
                    habitatPreview
                }
                .frame(maxWidth: 342)
                .padding(.horizontal, 24)
                .padding(.top, 11)
                .padding(.bottom, 18)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("photoTheme.scroll")
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footerActions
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
            Text("내 사육장 사진으로")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(PhotoThemePalette.ink)
                .accessibilityIdentifier("photoTheme.title")

            HStack {
                Button(action: onBack) {
                    Image("health_care_temperature_humidity_back")
                        .resizable()
                        .frame(width: 6, height: 10)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.76), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("photoTheme.back")

                Spacer(minLength: 0)
                Color.clear
                    .frame(width: 44, height: 44)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var sourcePhoto: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(
                stops: [
                    .init(color: PhotoThemePalette.secondary, location: 0.125),
                    .init(color: PhotoThemePalette.green, location: 0.75)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Text("원본 사진")
                .font(.custom("Jua", size: 13, relativeTo: .caption))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .padding(12)
                .accessibilityIdentifier("photoTheme.sourcePhoto.label")
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.sourcePhoto")
    }

    private func sectionTitle(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(PhotoThemePalette.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: title == "읽어낸 요소" ? 16 : 14, alignment: .leading)
            .accessibilityIdentifier(identifier)
    }

    private var extractedElements: some View {
        VStack(spacing: 0) {
            extractedRow(
                title: "바닥재",
                detail: "샌드 매트",
                swatch: "photo_theme_floor_swatch",
                identifier: "floor"
            )

            extractedDivider

            extractedRow(
                title: "벽 색",
                detail: "짙은 회갈색",
                swatch: "photo_theme_wall_swatch",
                identifier: "wall"
            )

            extractedDivider

            extractedRow(
                title: "주요 장식",
                detail: "바위 2 · 은신처 1 · 식물 1",
                identifier: "decoration"
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.78), .white.opacity(0.4)],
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
        .shadow(color: PhotoThemePalette.shadow.opacity(0.08), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.extracted")
    }

    private var extractedDivider: some View {
        Rectangle()
            .fill(PhotoThemePalette.divider)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func extractedRow(
        title: String,
        detail: String,
        swatch: String? = nil,
        identifier: String
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(PhotoThemePalette.ink)
                    .accessibilityIdentifier("photoTheme.row.\(identifier).title")

                Text(detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption2))
                    .foregroundStyle(PhotoThemePalette.tertiary)
                    .accessibilityIdentifier("photoTheme.row.\(identifier).detail")
            }

            Spacer(minLength: 0)

            if let swatch {
                Image(swatch)
                    .resizable()
                    .frame(width: 18, height: 18)
                    .accessibilityLabel(title == "바닥재" ? "초록색" : "짙은 회갈색")
                    .accessibilityIdentifier("photoTheme.row.\(identifier).swatch")
            }
        }
        .padding(.vertical, 14)
        .frame(minHeight: 63)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("photoTheme.row.\(identifier)")
    }

    private var habitatPreview: some View {
        ZStack {
            LinearGradient(
                colors: [PhotoThemePalette.ink, PhotoThemePalette.green],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ZStack {
                Color(red: 0xE4 / 255.0, green: 0xDD / 255.0, blue: 0xD3 / 255.0)

                Image("photo_theme_icon")
                    .resizable()
                    .frame(width: 28, height: 24)
                    .accessibilityHidden(true)

                GeometryReader { geometry in
                    Image("photo_theme_rock")
                        .resizable()
                        .frame(width: 70, height: 34)
                        .position(x: 39 + 35, y: geometry.size.height - 17)
                        .accessibilityHidden(true)

                    Image("photo_theme_hide")
                        .resizable()
                        .frame(width: 80, height: 44)
                        .position(x: geometry.size.width - 53 - 40, y: geometry.size.height - 22)
                        .accessibilityHidden(true)
                }
            }
            .padding(1)
            .clipShape(RoundedRectangle(cornerRadius: 23, style: .continuous))
        }
        .frame(height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("사육장 배경 예시, 바위와 은신처")
        .accessibilityIdentifier("photoTheme.habitat")
    }

    private var footerActions: some View {
        ViewThatFits(in: .horizontal) {
            actionButtons(.horizontal)
            actionButtons(.vertical)
        }
        .frame(maxWidth: 342)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 0)
        .background(.clear)
    }

    private func actionButtons(_ axis: Axis) -> some View {
        Group {
            if axis == .horizontal {
                HStack(spacing: 8) {
                    retakeButton
                    usualHabitatButton
                }
            } else {
                VStack(spacing: 8) {
                    retakeButton
                    usualHabitatButton
                }
            }
        }
    }

    private var retakeButton: some View {
        Button {
            noticeMessage = "이 화면은 예시예요. 사진을 다시 선택하는 기능은 아직 연결되지 않았어요."
        } label: {
            Text("다시 시도")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(PhotoThemePalette.ink)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(.ultraThinMaterial, in: Capsule())
                .background(.white.opacity(0.7), in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("photoTheme.retake")
    }

    private var usualHabitatButton: some View {
        Button {
            noticeMessage = "이 화면은 예시예요. 평소 사육장으로 바꾸는 기능은 아직 연결되지 않았어요."
        } label: {
            Text("평소 사육장으로")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(PhotoThemePalette.green, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.14), lineWidth: 1)
                }
                .shadow(color: Color(red: 20 / 255.0, green: 18 / 255.0, blue: 15 / 255.0).opacity(0.18), radius: 5, x: 0, y: 8)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("photoTheme.usualHabitat")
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
                        .foregroundStyle(PhotoThemePalette.ink)

                    Text("사진과 읽어낸 요소는 Figma 예시예요. 사진을 선택하거나 업로드하거나 사육장 설정을 바꾸지 않아요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(PhotoThemePalette.secondary)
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
                .background(PhotoThemePalette.background.ignoresSafeArea())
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

private enum PhotoThemePalette {
    static let background = Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
    static let ink = Color(red: 0x2B / 255.0, green: 0x2A / 255.0, blue: 0x26 / 255.0)
    static let secondary = Color(red: 0x6B / 255.0, green: 0x67 / 255.0, blue: 0x5E / 255.0)
    static let tertiary = Color(red: 0x73 / 255.0, green: 0x6E / 255.0, blue: 0x65 / 255.0)
    static let green = Color(red: 0x2F / 255.0, green: 0x6B / 255.0, blue: 0x57 / 255.0)
    static let divider = Color(red: 0xE6 / 255.0, green: 0xE1 / 255.0, blue: 0xD6 / 255.0)
    static let shadow = Color(red: 0x3D / 255.0, green: 0x33 / 255.0, blue: 0x29 / 255.0)
}
