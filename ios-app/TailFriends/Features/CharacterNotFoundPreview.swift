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

    var body: some View {
        FigmaScreen(
            title: "캐릭터 만들기", idPrefix: "characterNotFound", titleIdentifier: "characterNotFound.screenTitle",
            spacing: 20, isClose: true, onBack: onClose
        ) {
            EmptyView()
        } content: {
            warningCard
            previewCard
            actions
        } bottom: {
            EmptyView()
        }
        .overlay {
            if reason == .reptileNotFound {
                unsupportedFileToast
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(.leading, 52)
                    .padding(.bottom, 34)
                    .ignoresSafeArea()
            }
        }
    }

    private var warningCard: some View {
        FigmaRowText(
            title: reason.title,
            detail: reason.message,
            titleColor: CreatureDetailStyle.warning,
            detailColor: CreatureDetailStyle.secondary,
            titleIdentifier: "characterNotFound.title"
        )
        .padding(.horizontal, 15)
        .padding(.vertical, 13)
        .figmaAmberGlass(shadowOpacity: 0.06)
    }

    private var previewCard: some View {
        Color.clear
            .frame(height: 210)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("캐릭터 미리보기")
            .accessibilityIdentifier("characterNotFound.preview")
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if reason == .creationFailed {
                // Figma E-7에 연결된 동작이 없어 모양만 표시한다.
                Text("다시 시도")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .tracking(-0.2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background {
                        Capsule()
                            .fill(CreatureDetailStyle.green)
                            .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.18), radius: 10, y: 8)
                    }
                    .accessibilityIdentifier("characterCreationFailed.retry")
            } else {
                FigmaPrimaryButton(title: "직접 고치기", identifier: "characterNotFound.directEdit", height: 50) {
                    onDirectEdit?()
                }
                .disabled(onDirectEdit == nil)
            }

            FigmaGlassButton(
                title: "다른 사진 고르기", identifier: "characterNotFound.chooseAnotherPhoto",
                isSubtle: true, action: onChooseAnotherPhoto
            )
        }
    }

    private var unsupportedFileToast: some View {
        Text("열 수 없는 파일이에요 · JPG나 PNG 사진을 골라 주세요")
            .font(.custom("Jua", size: 13, relativeTo: .caption))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(height: 39)
            .background(CreatureDetailStyle.ink, in: Capsule())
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
