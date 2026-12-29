import SwiftUI

/// Local preview for the photo flow when no reptile is detected or creation fails.
struct CharacterNotFoundPreview: View {
    enum Reason {
        case reptileNotFound
        case creationFailed

        var title: String {
            switch self {
            case .reptileNotFound: "사진에서 파충류를 찾지 못했어요"
            case .creationFailed: "캐릭터를 만들지 못했어요"
            }
        }

        var message: String {
            switch self {
            case .reptileNotFound: "사진 색으로 만든 캐릭터예요. 아래에서 직접 고쳐 주세요"
            case .creationFailed: "서버가 잠시 바빠요. 잠시 후 다시 시도해 주세요"
            }
        }
    }

    var reason: Reason = .reptileNotFound
    let onClose: () -> Void
    let onChooseAnotherPhoto: () -> Void
    let onDirectEdit: (() -> Void)?

    private let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    private let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    private let forest = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if reason == .creationFailed {
                    FigmaBackground()
                } else {
                    Image("character_not_found_background")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                }

                statusBar
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 24)
                        .padding(.top, 58)

                    VStack(spacing: 20) {
                        warningCard
                        previewCard
                        actions
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 21)

                    Spacer(minLength: 0)
                }

                if reason == .reptileNotFound {
                    unsupportedFileToast
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                        .padding(.leading, 52)
                        .padding(.bottom, 34)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .preferredColorScheme(.light)
    }

    private var statusBar: some View {
        HStack {
            Text("9:41")
                .font(.custom("Jua", size: 16, relativeTo: .body))
                .foregroundStyle(ink)
            Spacer()
            Image("character_generation_indicators")
                .resizable()
                .frame(width: 68, height: 13)
        }
        .padding(.leading, 36)
        .padding(.trailing, 28)
        .padding(.top, 19)
        .frame(height: 54, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("오전 9시 41분, 상태 표시")
    }

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image("character_generation_close")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.72), in: Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("닫기")
            .accessibilityIdentifier("characterNotFound.close")

            Spacer()

            Text("캐릭터 만들기")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(ink)
                .accessibilityAddTraits(.isHeader)

            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .frame(height: 44)
    }

    private var warningCard: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(reason.title)
                .font(.custom("Jua", size: 13, relativeTo: .headline))
                .foregroundStyle(Color(red: 150 / 255, green: 87 / 255, blue: 12 / 255))
                .frame(height: 19, alignment: .center)
                .accessibilityIdentifier("characterNotFound.title")
            Text(reason.message)
                .font(.custom("Jua", size: 11, relativeTo: .subheadline))
                .foregroundStyle(secondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: 14, alignment: .center)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.88), Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255).opacity(0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white, lineWidth: 1))
        .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(0.06), radius: 12, y: 4)
    }

    private var previewCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.78), .white.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.9), lineWidth: 1)

        }
        .frame(height: 210)
        .shadow(color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(0.08), radius: 16, y: 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("캐릭터 미리보기")
        .accessibilityIdentifier("characterNotFound.preview")
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if reason == .creationFailed {
                // Figma E-7에 연결된 동작이 없어 모양만 표시한다.
                primaryLabel("다시 시도")
                    .accessibilityIdentifier("characterCreationFailed.retry")
            } else {
                Button(action: { onDirectEdit?() }) {
                    primaryLabel("직접 고치기")
                }
                .buttonStyle(.plain)
                .disabled(onDirectEdit == nil)
                .accessibilityIdentifier("characterNotFound.directEdit")
            }

            Button(action: onChooseAnotherPhoto) {
                Text("다른 사진 고르기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.7), .white.opacity(0.35)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay(Capsule().stroke(.white, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("characterNotFound.chooseAnotherPhoto")
        }
    }

    private func primaryLabel(_ title: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 14, relativeTo: .body))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(forest, in: Capsule())
            .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 5, y: 4)
    }

    private var unsupportedFileToast: some View {
        Text("열 수 없는 파일이에요 · JPG나 PNG 사진을 골라 주세요")
            .font(.custom("Jua", size: 13, relativeTo: .caption))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(height: 39)
            .background(ink, in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.14), lineWidth: 1))
            .accessibilityIdentifier("characterNotFound.unsupportedFileToast")
    }
}

struct CharacterNotFoundPreviewHost: View {
    var reason: CharacterNotFoundPreview.Reason = .reptileNotFound

    private enum Destination {
        case fallback
        case result
        case registration
        case photoAdd
        case creatureDetail
    }

    private enum RouteTransition {
        case fade
        case pushLeft

        var view: AnyTransition {
            switch self {
            case .fade:
                .opacity
            case .pushLeft:
                .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading))
            }
        }

        var duration: Double {
            switch self {
            case .fade: 0.2
            case .pushLeft: 0.3
            }
        }
    }

    @State private var destination: Destination = .fallback
    @State private var routeTransition: RouteTransition = .fade

    var body: some View {
        Group {
            switch destination {
            case .fallback:
                CharacterNotFoundPreview(
                    reason: reason,
                    onClose: { navigate(to: .registration, using: .pushLeft) },
                    onChooseAnotherPhoto: { navigate(to: .photoAdd, using: .fade) },
                    onDirectEdit: { navigate(to: .result, using: .fade) }
                )
                .transition(routeTransition.view)
            case .result:
                CharacterCreationResultPreview(
                    onClose: { navigate(to: .registration, using: .pushLeft) },
                    onSave: { navigate(to: .creatureDetail, using: .pushLeft) },
                    onOtherPhoto: { navigate(to: .photoAdd, using: .fade) }
                )
                .transition(routeTransition.view)
            case .registration:
                RegistrationView()
                    .transition(routeTransition.view)
            case .photoAdd:
                RegistrationView(photoSheetInitiallyPresented: true)
                    .transition(routeTransition.view)
            case .creatureDetail:
                CreatureDetailRecordEmptyView(onBack: { navigate(to: .result, using: .pushLeft) })
                    .transition(routeTransition.view)
            }
        }
        .preferredColorScheme(.light)
    }

    private func navigate(to destination: Destination, using transition: RouteTransition) {
        withAnimation(.easeOut(duration: transition.duration)) {
            routeTransition = transition
            self.destination = destination
        }
    }
}
