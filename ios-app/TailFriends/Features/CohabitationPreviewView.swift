import SwiftUI

struct CohabitationPreviewView: View {
    private let onBack: () -> Void

    @State private var selectedNames: Set<String> = ["욱이", "레오", "하루"]

    private let names = ["욱이", "레오", "하루", "치토"]

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("photo_theme_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .opacity(0.62)
                    .blur(radius: 14)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        habitat
                        creaturePicker
                        Text("최대 4마리까지 표시할 수 있어요")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(CohabitationPalette.secondary)
                            .accessibilityIdentifier("cohabitation.limit")

                        disclaimer
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        ZStack {
            Text("합사 보기")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(CohabitationPalette.ink)
                .accessibilityIdentifier("cohabitation.title")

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
                .accessibilityIdentifier("cohabitation.back")

                Spacer(minLength: 0)
                Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
            }
        }
        .frame(height: 44)
    }

    private var habitat: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(red: 228 / 255, green: 221 / 255, blue: 211 / 255))

                Image("pet_play_placeholder")
                    .resizable()
                    .frame(width: 28, height: 24)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    .accessibilityLabel("사육장 사진 자리")
                    .accessibilityIdentifier("cohabitation.habitat.placeholder")

                // The Figma frame reserves these three positions for character art.
                // The art itself is intentionally blank in this preview.
                Color.clear
                    .frame(width: 62.055, height: 69.083)
                    .rotationEffect(.degrees(30))
                    .position(x: 30.2 + 31.03, y: 119 + 34.54)
                    .accessibilityLabel("비어 있는 캐릭터 자리 1")
                    .accessibilityIdentifier("cohabitation.characterSlot.1")
                Color.clear
                    .frame(width: 52.298, height: 63.056)
                    .rotationEffect(.degrees(-20))
                    .position(x: 179 + 26.149, y: 56.69 + 31.528)
                    .accessibilityLabel("비어 있는 캐릭터 자리 2")
                    .accessibilityIdentifier("cohabitation.characterSlot.2")
                Color.clear
                    .frame(width: 60.448, height: 54.298)
                    .rotationEffect(.degrees(60))
                    .position(x: 185.35 + 30.224, y: 169 + 27.149)
                    .accessibilityLabel("비어 있는 캐릭터 자리 3")
                    .accessibilityIdentifier("cohabitation.characterSlot.3")
            }
        }
        .frame(height: 300)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("cohabitation.habitat")
    }

    private var creaturePicker: some View {
        HStack(spacing: 8) {
            ForEach(names, id: \.self) { name in
                let isSelected = selectedNames.contains(name)
                Button {
                    toggle(name)
                } label: {
                    Text(name)
                        .font(.custom("Jua", size: 12, relativeTo: .body))
                        .foregroundStyle(isSelected ? CohabitationPalette.ink : CohabitationPalette.secondary)
                        .padding(.horizontal, isSelected ? 12 : 14)
                        .padding(.vertical, 7)
                        .background {
                            if isSelected {
                                Capsule().fill(Color.white)
                            } else {
                                Capsule().fill(.ultraThinMaterial)
                                    .overlay {
                                        Capsule().fill(
                                            LinearGradient(
                                                colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    }
                            }
                        }
                        .overlay(Capsule().strokeBorder(isSelected ? CohabitationPalette.pillBorder : .white, lineWidth: 1))
                        .shadow(color: CohabitationPalette.shadow.opacity(isSelected ? 0.10 : 0), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("cohabitation.creature.\(name)")
            }
        }
    }

    private var disclaimer: some View {
        Text("실제 합사를 권하는 것은 아니에요 · 화면에서만 함께 보여요")
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CohabitationPalette.warning)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [CohabitationPalette.glass.opacity(0.88), CohabitationPalette.warningWash.opacity(0.75)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white, lineWidth: 1)
            }
            .shadow(color: CohabitationPalette.shadow.opacity(0.06), radius: 12, x: 0, y: 4)
            .accessibilityIdentifier("cohabitation.disclaimer")
    }

    private func toggle(_ name: String) {
        var updatedSelection = selectedNames
        if updatedSelection.contains(name) {
            updatedSelection.remove(name)
        } else if updatedSelection.count < 4 {
            updatedSelection.insert(name)
        }
        selectedNames = updatedSelection
    }
}

private enum CohabitationPalette {
    static let ink = Color(red: 47 / 255, green: 45 / 255, blue: 40 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let glass = Color(red: 255 / 255, green: 255 / 255, blue: 255 / 255)
    static let shadow = Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255)
    static let pillBorder = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255).opacity(0.9)
    static let warning = Color(red: 150 / 255, green: 87 / 255, blue: 12 / 255)
    static let warningWash = Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255)
}

#if DEBUG
struct CohabitationPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                CohabitationPreviewView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("12-3 · 합사 보기")
                        .font(.custom("Jua", size: 18, relativeTo: .headline))
                        .foregroundStyle(CohabitationPalette.ink)
                        .accessibilityIdentifier("cohabitation.preview.disclosure")

                    Text("선택한 개체와 사육장은 화면 예시예요. 실제 합사나 개체 정보 변경은 일어나지 않아요.")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(CohabitationPalette.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Button("다시 열기") { isShowingScreen = true }
                        .font(.custom("Jua", size: 16, relativeTo: .headline))
                        .accessibilityIdentifier("cohabitation.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CohabitationPalette.ink.opacity(0.04).ignoresSafeArea())
            }
        }
        .preferredColorScheme(.light)
    }
}
#endif
