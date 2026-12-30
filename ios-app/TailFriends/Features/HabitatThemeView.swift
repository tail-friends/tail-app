import SwiftUI

struct HabitatThemeView: View {
    @Environment(\.dismiss) private var dismiss
    private let onBack: (() -> Void)?
    private let toastDismissOverride: TimeInterval?
    @State private var toast: HabitatThemeToast?
    @State private var toastTimerID = UUID()

    private let themes = HabitatTheme.allCases
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    init(onBack: (() -> Void)? = nil, toastDismissOverride: TimeInterval? = nil) {
        self.onBack = onBack
        self.toastDismissOverride = toastDismissOverride
    }

    var body: some View {
        ZStack(alignment: .top) {
            HabitatThemePalette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                navigationHeader
                    .padding(.top, 4)

                Text("개체 상세 맨 위 사육장 배경이 바뀌어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HabitatThemePalette.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 17)
                    .padding(.bottom, 20)

                LazyVGrid(columns: columns, alignment: .center, spacing: 12) {
                    ForEach(themes) { theme in
                        themeCard(theme)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)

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
            VStack(spacing: 8) {
                Capsule()
                    .fill(HabitatThemePalette.pink)
                    .frame(width: 28, height: 2)
                Text("사육장 테마")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(HabitatThemePalette.title)
            }

            HStack {
                Button {
                    if let onBack { onBack() } else { dismiss() }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(HabitatThemePalette.title)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("habitatTheme.back")

                Spacer()
            }
        }
        .frame(height: 60)
    }

    private func themeCard(_ theme: HabitatTheme) -> some View {
        Button {
            guard theme != .desert else { return }
            let presentation: HabitatThemeToast =
                theme == .rainforest || theme == .customPhoto ? .figmaComingSoon : .legacyUnavailable
            showToast(presentation)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(HabitatThemePalette.imageWell)
                    Image(systemName: theme == .customPhoto ? "photo" : "photo")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(HabitatThemePalette.imageMark)
                }
                .frame(height: 91)

                HStack(spacing: 4) {
                    Text(theme.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Text(theme.status)
                        .font(.custom("Jua", size: 10, relativeTo: .caption2))
                        .fixedSize()
                }
                .foregroundStyle(HabitatThemePalette.title)
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(.white, in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(HabitatThemePalette.border.opacity(theme == .desert ? 0.0 : 0.5), lineWidth: 1)
            }
            .opacity(theme.isAvailable ? 1 : 0.45)
            .frame(height: 145)
            .contentShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(theme.title), \(theme.status)")
        .accessibilityIdentifier("habitatTheme.\(theme.rawValue)")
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

    var isAvailable: Bool { self == .desert }
}

private enum HabitatThemePalette {
    static let background = LinearGradient(
        colors: [Color(red: 0.99, green: 0.98, blue: 0.95), Color(red: 0.96, green: 0.97, blue: 0.91), Color(red: 0.99, green: 0.98, blue: 0.95)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
    static let tertiary = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    static let imageWell = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255).opacity(0.9)
    static let imageMark = Color(red: 0.70, green: 0.67, blue: 0.61)
    static let border = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    static let pink = Color(red: 0.94, green: 0.28, blue: 0.70)
}
