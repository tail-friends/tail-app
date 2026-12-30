import SwiftUI

struct LoginView: View {
    var showsLoginFailure = false
#if DEBUG
    @State private var isConsentPresented = false
    @State private var isFirstVisitHomePresented = false
#endif

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let topInset = geometry.safeAreaInsets.top
                let bottomShift = max(0, geometry.safeAreaInsets.bottom - 24)
                let isCompactHeight = geometry.size.height < 750
                let characterTopGap = isCompactHeight ? 72 : max(96, 244 - topInset - bottomShift)
                let characterSlotHeight = isCompactHeight ? 48 : 94.5
                let brandGapHeight = isCompactHeight ? 32 : 72.75
                // Figma E-5는 01보다 버튼이 9 아래에 있고 약관 문구 위치는 같다.
                let providerGapHeight: CGFloat = isCompactHeight ? 88 : (showsLoginFailure ? 148 : 139)

                ZStack(alignment: .top) {
                    Color(hex: 0xFAF7F0)
                        .ignoresSafeArea()

                    Image("privacy_policy_background")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .ignoresSafeArea()
                        .accessibilityHidden(true)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            Color.clear
                                .frame(height: characterTopGap)

                            Color.clear
                                .frame(width: 63, height: characterSlotHeight)
                                .accessibilityHidden(true)

                            Color.clear
                                .frame(height: brandGapHeight)

                            brand

                            Color.clear
                                .frame(height: providerGapHeight)

                            providerButtons

                            Color.clear
                                .frame(height: 12)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: geometry.size.height, alignment: .top)
                        .padding(.horizontal, 24)
                    }
                    .accessibilityIdentifier("login.scroll")

                    if showsLoginFailure {
                        FailureToast(
                            message: "로그인하지 못했어요 · 다시 시도해 주세요",
                            identifier: "login.failureToast"
                        )
                        .padding(.bottom, 27)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .ignoresSafeArea()
                    }
                }

#if DEBUG
                if isConsentPresented {
                    Color(hex: 0x2F6B57)
                        .opacity(0.2)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture { }
                        .transition(.opacity)
                        .zIndex(1)

                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.76), .white.opacity(0.24)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .strokeBorder(.white.opacity(0.7), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
                        .frame(width: 160, height: 180)
                        .padding(.leading, 115)
                        .padding(.top, max(0, 218 - geometry.safeAreaInsets.top))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                        .zIndex(1.5)

                    VStack(spacing: 0) {
                        Spacer(minLength: 0)

                        ConsentPreviewSheet {
                            withAnimation(.easeOut(duration: 0.2)) {
                                isConsentPresented = false
                                isFirstVisitHomePresented = true
                            }
                        }
                        .frame(height: 517)
                        .background(
                            .white,
                            in: UnevenRoundedRectangle(
                                topLeadingRadius: 32,
                                bottomLeadingRadius: 0,
                                bottomTrailingRadius: 0,
                                topTrailingRadius: 32,
                                style: .continuous
                            )
                        )
                        .overlay {
                            UnevenRoundedRectangle(
                                topLeadingRadius: 32,
                                bottomLeadingRadius: 0,
                                bottomTrailingRadius: 0,
                                topTrailingRadius: 32,
                                style: .continuous
                            )
                            .strokeBorder(.white.opacity(0.75), lineWidth: 1)
                        }
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 18)
                                .onEnded { value in
                                    if value.translation.height > 100 {
                                        withAnimation(.easeOut(duration: 0.2)) {
                                            isConsentPresented = false
                                        }
                                    }
                                }
                        )
                        .transition(.move(edge: .bottom))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea(.container, edges: .bottom)
                    .zIndex(2)
                }
#endif
            }
#if DEBUG
            .animation(.easeOut(duration: 0.2), value: isConsentPresented)
#endif
            .toolbar(.hidden, for: .navigationBar)
#if DEBUG
            .navigationDestination(isPresented: $isFirstVisitHomePresented) {
                HomeView()
                    .toolbar(.hidden, for: .navigationBar)
            }
#endif
        }
        .preferredColorScheme(.light)
#if DEBUG
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("--preview-consent") {
                isConsentPresented = true
            }
        }
#endif
    }

    private func presentConsentPreview() {
#if DEBUG
        isConsentPresented = true
#endif
    }

    private var brand: some View {
        VStack(spacing: 15) {
            Text("Tail")
                .font(.custom("Jua", size: 24, relativeTo: .title2))
                .foregroundStyle(Color(hex: 0x2B2A26))
                .frame(minHeight: 32)
                .accessibilityIdentifier("login.brand")

            Text("기록할수록 닮아가는 나의 파충류")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(Color(hex: 0x6B675E))
                .frame(minHeight: 19)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("login.tagline")
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 73)
    }

    private var providerButtons: some View {
        VStack(spacing: 8) {
            LoginProviderButton(
                title: "Apple로 계속하기",
                identifier: "login.apple.button",
                provider: .apple,
                background: Color(hex: 0x2F6B57),
                foreground: .white,
                action: { presentConsentPreview() }
            )

            LoginProviderButton(
                title: "카카오로 계속하기",
                identifier: "login.kakao.button",
                provider: .kakao,
                background: Color(hex: 0xFEE500),
                foreground: Color(hex: 0x3B3631),
                action: { presentConsentPreview() }
            )

            LoginProviderButton(
                title: "Google로 계속하기",
                identifier: "login.google.button",
                provider: .google,
                background: .white,
                foreground: Color(hex: 0x3B3631),
                border: Color(hex: 0xDEDAD2),
                action: { presentConsentPreview() }
            )

            Text("계속하면 이용약관 및 개인정보처리방침에 동의하게 됩니다")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(Color(hex: 0x736E65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, showsLoginFailure ? 0 : 9)
                .accessibilityIdentifier("login.terms")
        }
        .frame(maxWidth: 342)
    }
}

private struct LoginProviderButton: View {
    let title: String
    let identifier: String
    let provider: Provider
    let background: Color
    let foreground: Color
    var border: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(foreground)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)

                HStack {
                    icon
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .background(background, in: Capsule())
            .overlay {
                if let border {
                    Capsule()
                        .strokeBorder(border, lineWidth: 1)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier(identifier)
        .frame(minHeight: 50)
    }

    @ViewBuilder
    private var icon: some View {
        switch provider {
        case .apple:
            Image("social_apple")
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
        case .kakao:
            Image("social_kakao")
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
        case .google:
            Image("social_google")
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
        }
    }

    enum Provider {
        case apple
        case kakao
        case google
    }
}

private struct ConsentPreviewSheet: View {
    @State private var selectedConsents: Set<ConsentKind> = Set(ConsentKind.requiredCases)

    let onContinue: () -> Void

    private var allSelected: Bool {
        selectedConsents.count == ConsentKind.allCases.count
    }

    private var canContinue: Bool {
        ConsentKind.requiredCases.allSatisfy(selectedConsents.contains)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color(hex: 0xE5E0D7))
                .frame(width: 32, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .accessibilityHidden(true)

            Text("개인정보 동의")
                .font(.custom("Jua", size: 13, relativeTo: .headline))
                .foregroundStyle(Color(hex: 0x2B2A26))
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("consent.title")

            Text("꼬리친구를 시작하려면 필수 항목에 동의해 주세요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(Color(hex: 0x6B675E))
                .lineSpacing(1)
                .padding(.top, 4)
                .padding(.bottom, 20)

            consentControl(
                title: "전체 동의",
                kind: nil,
                detail: nil
            )
            .padding(.bottom, 20)

            Rectangle()
                .fill(Color(hex: 0xE6E0D6))
                .frame(height: 1)
                .padding(.bottom, 20)
                .accessibilityHidden(true)

            VStack(spacing: 20) {
                ForEach(ConsentKind.allCases) { kind in
                    consentControl(title: kind.title, kind: kind, detail: kind.detail)
                }
            }
            .padding(.horizontal, 16)

        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.white)
        .overlay(alignment: .bottom) {
            Button(action: onContinue) {
                Text("동의하고 시작하기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(
                        canContinue ? Color(hex: 0x2F6B57) : Color(hex: 0xBDD3CA),
                        in: Capsule()
                    )
            }
            .buttonStyle(.plain)
            .disabled(!canContinue)
            .accessibilityIdentifier("consent.continue")
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
            .shadow(color: Color(hex: 0x14120F).opacity(0.18), radius: 10, x: 0, y: 8)
        }
    }

    private func consentControl(title: String, kind: ConsentKind?, detail: String?) -> some View {
        let isSelected = kind.map(selectedConsents.contains) ?? allSelected
        return Button {
            if let kind {
                if selectedConsents.contains(kind) {
                    selectedConsents.remove(kind)
                } else {
                    selectedConsents.insert(kind)
                }
            } else if allSelected {
                selectedConsents.removeAll()
            } else {
                selectedConsents = Set(ConsentKind.allCases)
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isSelected ? Color(hex: 0x2F6B57) : .white)
                    .frame(width: 20, height: 20)
                    .overlay {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(isSelected ? Color(hex: 0x2F6B57) : Color(hex: 0xD9D2C7), lineWidth: 1)
                    }
                    .overlay {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.top, 1)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 7) {
                        if let kind {
                            Text(kind.isRequired ? "필수" : "선택")
                                .font(.custom("Jua", size: 11, relativeTo: .caption2))
                                .foregroundStyle(kind.isRequired ? Color(hex: 0x2F6B57) : Color(hex: 0x6B675E))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(kind.isRequired ? Color(hex: 0xE8F1EC) : Color(hex: 0xF1EEE8), in: Capsule())
                        }

                        Text(title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .lineSpacing(2)
                            .foregroundStyle(Color(hex: 0x2B2A26))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let detail {
                        Text(detail)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(Color(hex: 0x6B675E))
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, kind == nil ? 16 : 0)
        .padding(.vertical, kind == nil ? 14 : 0)
        .background {
            if kind == nil {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.36))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(.white.opacity(0.72), lineWidth: 1)
                    }
            }
        }
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityIdentifier(kind?.accessibilityID ?? "consent.selectAll")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private enum ConsentKind: String, CaseIterable, Identifiable {
    case personalInformation
    case imageAnalysis
    case originalPhotoStorage
    case notifications

    static let requiredCases: [ConsentKind] = [.personalInformation, .imageAnalysis]

    var id: String { rawValue }
    var isRequired: Bool { Self.requiredCases.contains(self) }

    var title: String {
        switch self {
        case .personalInformation: "개인정보 수집 및 이용 동의"
        case .imageAnalysis: "사진 분석을 위한 이미지 전송 동의"
        case .originalPhotoStorage: "원본 사진 보관 동의"
        case .notifications: "알림 수신 동의"
        }
    }

    var detail: String {
        switch self {
        case .personalInformation: "계정 식별자, 닉네임, 개체·사육 기록을 서비스 제공에 사용해요"
        case .imageAnalysis: "캐릭터 생성을 위해 사진을 AI 분석 서버로 보내요"
        case .originalPhotoStorage: "나중에 실사풍 캐릭터로 바꿀 때 다시 올리지 않아도 돼요. 설정에서 언제든 끄고 지울 수 있어요"
        case .notifications: "급여일·탈피 예정일을 알려드려요"
        }
    }

    var accessibilityID: String {
        switch self {
        case .personalInformation: "consent.required.personalInformation"
        case .imageAnalysis: "consent.required.imageAnalysis"
        case .originalPhotoStorage: "consent.optional.originalPhotoStorage"
        case .notifications: "consent.optional.notifications"
        }
    }
}

private extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
