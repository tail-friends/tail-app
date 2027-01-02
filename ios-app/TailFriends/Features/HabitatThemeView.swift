import SwiftUI

struct HabitatThemeView: View {
    @Environment(\.dismiss) private var dismiss
    private let onBack: (() -> Void)?
    private let toastDismissOverride: TimeInterval?
    @State private var toast: HabitatThemeToast?
    @State private var toastTimerID = UUID()

    private let themes = HabitatTheme.allCases
    private let columns = [
        GridItem(.flexible(), spacing: 10, alignment: .top),
        GridItem(.flexible(), spacing: 10, alignment: .top)
    ]

    init(onBack: (() -> Void)? = nil, toastDismissOverride: TimeInterval? = nil) {
        self.onBack = onBack
        self.toastDismissOverride = toastDismissOverride
    }

    var body: some View {
        ZStack(alignment: .top) {
            FigmaBackground().ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                navigationHeader

                Text("개체 상세 맨 위 사육장 배경이 바뀌어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HabitatThemePalette.tertiary)
                    .frame(minHeight: 14)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(themes) { theme in
                        themeCard(theme)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 11)
        }
        .overlay {
            toastOverlay
        }
        .task(id: toastTimerID) {
            await dismissToastAfterDelay(for: toastTimerID)
        }
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private var toastOverlay: some View {
        if let toast {
            GeometryReader { geometry in
                if toast == .figmaComingSoon {
                    Button(action: dismissToast) {
                        Text("준비 중인 기능이에요 · 다음 업데이트에서 만나요")
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .tracking(-0.1)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .frame(width: 268)
                            .background(Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255), in: Capsule())
                            .overlay {
                                Capsule()
                                    .strokeBorder(.white.opacity(0.14), lineWidth: 1)
                                    .mask(
                                        LinearGradient(
                                            stops: [
                                                .init(color: .white, location: 0),
                                                .init(color: .clear, location: 0.55)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .frame(width: 268)
                    .position(x: geometry.size.width / 2, y: geometry.size.height - 132)
                    .transition(.opacity)
                    .accessibilityIdentifier("habitatTheme.toast")
                } else {
                    Text("준비 중")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .frame(height: 40)
                        .background(Color.black.opacity(0.76), in: Capsule())
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 34)
                        .transition(.opacity)
                        .accessibilityIdentifier("habitatTheme.toast")
                }
            }
            .ignoresSafeArea()
        }
    }

    private var navigationHeader: some View {
        ZStack {
            Text("사육장 테마")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(HabitatThemePalette.title)

            HStack {
                FigmaBackButton(identifier: "habitatTheme.back") {
                    if let onBack { onBack() } else { dismiss() }
                }
                Spacer()
            }
        }
        .frame(height: 44)
    }

    private func themeCard(_ theme: HabitatTheme) -> some View {
        Button {
            guard theme != .desert else { return }
            let presentation: HabitatThemeToast =
                theme == .rainforest || theme == .customPhoto ? .figmaComingSoon : .legacyUnavailable
            showToast(presentation)
        } label: {
            if theme == .desert {
                themeCardContent(theme)
                    .padding(11)
                    .figmaSelectedSurface(
                        in: RoundedRectangle(cornerRadius: 22), shadowY: 4, shadowBlur: 14, shadowOpacity: 0.12
                    )
            } else {
                themeCardContent(theme)
                    .padding(13)
                    .figmaGlass(in: RoundedRectangle(cornerRadius: 22))
                    .opacity(theme.isFaded ? 0.45 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(theme.title), \(theme.status)")
        .accessibilityIdentifier("habitatTheme.\(theme.rawValue)")
    }

    private func themeCardContent(_ theme: HabitatTheme) -> some View {
        VStack(spacing: 8) {
            Image("habitat_purchase_photo_icon")
                .frame(maxWidth: .infinity)
                .frame(height: 96)
                .background(HabitatThemePalette.imageWell, in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    if theme == .customPhoto {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(
                                HabitatThemePalette.dash, style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                            )
                    }
                }

            HStack(spacing: 4) {
                Text(theme.title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(theme == .desert ? HabitatThemePalette.title : HabitatThemePalette.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Text(theme.status)
                    .font(.custom("Jua", size: theme == .desert ? 13 : 11, relativeTo: .caption))
                    .tracking(theme == .desert ? -0.1 : 0)
                    .foregroundStyle(theme == .desert ? HabitatThemePalette.title : HabitatThemePalette.tertiary)
                    .fixedSize()
            }
            .frame(minHeight: 19)
        }
        .contentShape(RoundedRectangle(cornerRadius: 22))
    }

    private func showToast(_ presentation: HabitatThemeToast) {
        withAnimation(.easeInOut(duration: 0.2)) {
            toast = presentation
        }
        toastTimerID = UUID()
    }

    private func dismissToast() {
        withAnimation(.easeInOut(duration: 0.2)) {
            toast = nil
        }
        toastTimerID = UUID()
    }

    private func dismissToastAfterDelay(for timerID: UUID) async {
        guard let presentation = toast else { return }
        let duration = toastDismissOverride ?? presentation.dismissDuration

        do {
            try await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        } catch {
            return
        }

        guard !Task.isCancelled, toastTimerID == timerID else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            toast = nil
        }
    }
}

enum HabitatThemeToast: Equatable {
    case legacyUnavailable
    case figmaComingSoon

    var dismissDuration: TimeInterval {
        switch self {
        case .legacyUnavailable: 1.5
        case .figmaComingSoon: 1.6
        }
    }
}

private enum HabitatTheme: String, CaseIterable, Identifiable {
    case desert, rainforest, rockyCanyon, waterside, moonlitNight, customPhoto

    var id: String { rawValue }

    var title: String {
        switch self {
        case .desert: "사막"
        case .rainforest: "열대우림"
        case .rockyCanyon: "바위 협곡"
        case .waterside: "물가"
        case .moonlitNight: "달밤"
        case .customPhoto: "내 사육장 사진으로"
        }
    }

    var status: String {
        switch self {
        case .desert: "사용 중"
        case .customPhoto: "확장"
        default: "미리보기"
        }
    }

    /// Figma에서 흐리게 표시한 테마.
    var isFaded: Bool { self == .rainforest || self == .customPhoto }
}

private enum HabitatThemePalette {
    static let title = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    static let imageWell = Color(red: 228 / 255, green: 221 / 255, blue: 211 / 255)
    static let dash = Color(red: 211 / 255, green: 204 / 255, blue: 190 / 255)
}
