import SwiftUI

/// Figma 11-0. 촬영 뒤의 결과 화면(11-1)은 `PhotoHealthCheckView`다.
struct HealthPhotoCheckView: View {
    let onBack: () -> Void
    let onClimateTap: () -> Void
    let onPhotoTap: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                FigmaBackground()

                ScrollView(showsIndicators: false) {
                    content
                        .frame(width: 342)
                        .padding(.top, 58)
                        .padding(.bottom, 40)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .background(FeedingDialPalette.canvas)
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            navigationBar
            categories
            uploadCard

            Text("지난 체크")
                .font(.custom("Jua", size: 12))
                .foregroundStyle(FeedingDialPalette.secondary)
                .frame(height: 17)

            history

            Text("AI 분석은 캐릭터 생성과 같은 하루 한도를 써요")
                .font(.custom("Jua", size: 11))
                .foregroundStyle(FeedingDialPalette.tertiary)
                .frame(height: 16)
                .accessibilityIdentifier("healthPhotoCheck.limit")
        }
    }

    private var navigationBar: some View {
        HStack {
            Button(action: onBack) {
                Image("feeding_dial_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .figmaGlass(in: Circle(), from: 0.94, to: 0.64)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("healthPhotoCheck.back")

            Spacer()
            Text("건강 관리")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(FeedingDialPalette.primary)
                .accessibilityIdentifier("healthPhotoCheck.title")
            Spacer()
            Color.clear.frame(width: 36, height: 36).accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var categories: some View {
        HStack(spacing: 0) {
            category("경고")
            category("사진 체크", isSelected: true)
            category("진료")
            Button(action: onClimateTap) {
                category("온습도").contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("healthPhotoCheck.climate")
        }
        .padding(4)
        .frame(height: 45)
        .figmaGlass(in: Capsule())
    }

    private func category(_ title: String, isSelected: Bool = false) -> some View {
        Text(title)
            .font(.custom("Jua", size: 12))
            .foregroundStyle(isSelected ? .white : FeedingDialPalette.tertiary)
            .frame(maxWidth: .infinity)
            .frame(height: 37)
            .background {
                if isSelected {
                    Capsule()
                        .fill(FeedingDialPalette.forest)
                        .overlay { Capsule().strokeBorder(FeedingDialPalette.separator.opacity(0.9), lineWidth: 1) }
                        .shadow(color: FeedingDialPalette.shadow, radius: 4, x: 0, y: 2)
                }
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var uploadCard: some View {
        VStack(spacing: 12) {
            Image("health_photo_check_camera")
                .resizable()
                .frame(width: 16, height: 16)
                .frame(width: 52, height: 52)
                .background(FeedingDialPalette.forest, in: Circle())
                .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 10)
                .accessibilityHidden(true)

            Text("사진 한 장으로 건강 체크")
                .font(.custom("Jua", size: 14))
                .foregroundStyle(FeedingDialPalette.primary)
                .frame(height: 20)

            Text("남은 허물 · 눈 · 꼬리 두께 · 체형 · 피부를 살펴봐요")
                .font(.custom("Jua", size: 11))
                .foregroundStyle(FeedingDialPalette.tertiary)
                .frame(height: 16)

            HStack(spacing: 8) {
                Button(action: onPhotoTap) {
                    Text("카메라")
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 35)
                        .background(FeedingDialPalette.forest, in: Capsule())
                        .overlay { Capsule().strokeBorder(FeedingDialPalette.separator.opacity(0.9), lineWidth: 1) }
                        .shadow(color: FeedingDialPalette.shadow, radius: 4, x: 0, y: 2)
                }
                .accessibilityIdentifier("healthPhotoCheck.camera")

                Button(action: onPhotoTap) {
                    Text("앨범")
                        .foregroundStyle(FeedingDialPalette.secondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 35)
                        .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                }
                .accessibilityIdentifier("healthPhotoCheck.album")
            }
            .font(.custom("Jua", size: 12))
            .buttonStyle(.plain)
        }
        .padding(23)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
    }

    private var history: some View {
        VStack(spacing: 0) {
            historyRow("10월 20일 · 욱이", status: "확인 필요 1",
                       foreground: FeedingDialPalette.forest,
                       background: Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255))
            separator
            historyRow("9월 28일 · 욱이", status: "모두 양호",
                       foreground: FeedingDialPalette.forest,
                       background: FeedingDialPalette.positive)
            separator
            historyRow("9월 12일 · 치토", status: "판단 불가 1",
                       foreground: Color(red: 85 / 255, green: 81 / 255, blue: 73 / 255),
                       background: FeedingDialPalette.separator)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 5)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
    }

    private var separator: some View {
        Rectangle().fill(FeedingDialPalette.separator).frame(height: 1)
    }

    private func historyRow(_ title: String, status: String, foreground: Color, background: Color) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 13))
                    .foregroundStyle(FeedingDialPalette.primary)
                    .frame(height: 18)
                Text("5개 항목")
                    .font(.custom("Jua", size: 11))
                    .foregroundStyle(FeedingDialPalette.tertiary)
                    .frame(height: 16)
            }
            Spacer(minLength: 0)
            Text(status)
                .font(.custom("Jua", size: 11))
                .foregroundStyle(foreground)
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(background, in: Capsule())
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}
