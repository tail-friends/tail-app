import SwiftUI

struct HomeView: View {
    var firstVisit = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var showsBottomNavigation = true
    var onAllRecordsTap: (() -> Void)? = nil
    var onRegisterTap: (() -> Void)? = nil
    var onNotificationsTap: (() -> Void)? = nil
    var showsMoltSavePreview = false
    var moltPreviewTopInset: CGFloat = 0
    var onMoltSavePreviewUndo: (() -> Void)? = nil
    var onMoltSavePreviewAllRecordsTap: (() -> Void)? = nil
    var onMoltSavePreviewTabTap: ((MainTab) -> Void)? = nil

    private var navigationMinimumHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 82 : 54
    }

    var body: some View {
        Group {
            if showsMoltSavePreview {
                moltSaveCompletionPreview
            } else if firstVisit {
                firstVisitHome
            } else {
                defaultHome
            }
        }
        .preferredColorScheme(.light)
    }

    /// 배경은 Figma처럼 내용과 함께 스크롤되고, 화면보다 짧으면 화면을 채운다.
    private func homeScroll<Content: View>(
        identifier: String, warmY: CGFloat, figmaHeight: CGFloat, topPadding: CGFloat, bottomPadding: CGFloat,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0, content: content)
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, topPadding)
                    .padding(.bottom, bottomPadding)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geometry.size.height + geometry.safeAreaInsets.bottom, alignment: .top)
                    .background {
                        FigmaBackground(warmY: warmY, figmaHeight: figmaHeight)
                            .padding(.top, -geometry.safeAreaInsets.top)
                    }
            }
            .accessibilityIdentifier(identifier)
            .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255).ignoresSafeArea())
            .overlay(alignment: .bottom) {
                VStack(spacing: 12) {
                    if showsMoltSavePreview { savedToast }
                    if showsBottomNavigation { bottomNavigation }
                }
                .padding(.horizontal, 24)
                .offset(y: geometry.safeAreaInsets.bottom - 24)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var firstVisitHome: some View {
        homeScroll(
            identifier: "home.firstVisit.scroll", warmY: 500, figmaHeight: 844,
            topPadding: 1, bottomPadding: navigationMinimumHeight + 24
        ) {
            firstVisitHeader
                .padding(.bottom, 40)
            firstVisitEmptyCard
                .padding(.bottom, 18)
            firstVisitFeaturesCard
        }
    }

    private var firstVisitHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("home.firstVisit.date")
                Text("반가워요, 민준님")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .tracking(-0.3)
                    .foregroundStyle(HomePalette.primary)
                    .frame(minHeight: 22)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("home.firstVisit.greeting")
            }
            Spacer(minLength: 0)
            HomeBellButton(identifier: "home.firstVisit.notification", action: onNotificationsTap)
        }
        .frame(minHeight: 36)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.firstVisit.header")
    }

    private var firstVisitEmptyCard: some View {
        VStack(spacing: 14) {
            Circle()
                .strokeBorder(
                    HomePalette.line,
                    style: StrokeStyle(lineWidth: 1, dash: [3, 4])
                )
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text("아직 함께하는 친구가 없어요")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(HomePalette.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : 22)
                    .accessibilityIdentifier("home.firstVisit.emptyTitle")
                Text("사진 한 장이면 우리 아이 캐릭터가 만들어져요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : 14)
                    .accessibilityIdentifier("home.firstVisit.emptySubtitle")
            }

            FigmaPrimaryButton(title: "첫 친구 등록하기", identifier: "home.firstVisit.register") { onRegisterTap?() }
                .accessibilityHint("개체 등록 화면을 엽니다.")
        }
        .padding(.horizontal, 25)
        .padding(.top, 37)
        .padding(.bottom, 25)
        .frame(maxWidth: .infinity)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 24), isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.firstVisit.empty")
    }

    private var firstVisitFeaturesCard: some View {
        VStack(spacing: 0) {
            firstVisitFeatureRow(
                icon: "home_record",
                identifier: "record",
                title: "기록하면 캐릭터가 반응해요",
                subtitle: "급여·탈피·체중을 남겨 보세요"
            )
            Rectangle().fill(HomePalette.line).frame(height: 1).accessibilityHidden(true)
            firstVisitFeatureRow(
                icon: "home_bell",
                identifier: "bell",
                title: "돌봄 주기를 알려드려요",
                subtitle: "급여일과 탈피 예정일 알림"
            )
            Rectangle().fill(HomePalette.line).frame(height: 1).accessibilityHidden(true)
            firstVisitFeatureRow(
                icon: "icon/weight",
                identifier: "weight",
                title: "성장을 한눈에",
                subtitle: "체중 변화를 그래프로 확인"
            )
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 5)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.firstVisit.features")
    }

    private func firstVisitFeatureRow(icon: String, identifier featureID: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .frame(width: 34, height: 34)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                    .foregroundStyle(HomePalette.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : 19, alignment: .leading)
                    .accessibilityIdentifier("home.firstVisit.feature.\(featureID).title")
                Text(subtitle)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : 14, alignment: .leading)
                    .accessibilityIdentifier("home.firstVisit.feature.\(featureID).subtitle")
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 02 홈.
    private var defaultHome: some View {
        homeScroll(
            identifier: "home.scroll", warmY: 549.75, figmaHeight: 949,
            topPadding: 14, bottomPadding: navigationMinimumHeight + 72
        ) {
            HomeDashboardHeader(identifier: "home.header", onNotificationsTap: onNotificationsTap)
                .padding(.bottom, 28)
            HomeDashboardHero(sample: .hungry, idPrefix: "home")
                .padding(.bottom, 24)
            HomeDashboardFeedingCard(sample: .hungry, identifier: "home.feeding.notice")
                .padding(.bottom, 24)
            HomeDashboardMetrics(isCompact: false, idPrefix: "home")
                .padding(.bottom, 16)
            HomeDashboardRecords(
                idPrefix: "home", allIdentifier: "home.records.all", spacing: 10, onAllTap: onAllRecordsTap
            )
        }
    }

    /// 04-3 저장 완료.
    private var moltSaveCompletionPreview: some View {
        homeScroll(
            identifier: "home.moltSavePreview.scroll", warmY: 557.85, figmaHeight: 961,
            topPadding: 7 + moltPreviewTopInset, bottomPadding: navigationMinimumHeight + 62
        ) {
            HomeDashboardHeader(identifier: "home.moltSavePreview.header")
                .padding(.bottom, 40)
            HomeDashboardHero(sample: .fed, idPrefix: "home.moltSavePreview")
                .padding(.bottom, 18)
            HomeDashboardFeedingCard(sample: .fed, identifier: "home.moltSavePreview.feedingCTA")
                .padding(.bottom, 18)
            HomeDashboardMetrics(isCompact: true, idPrefix: "home.moltSavePreview")
                .padding(.bottom, 18)
            HomeDashboardRecords(
                idPrefix: "home.moltSavePreview", allIdentifier: "home.moltSavePreview.allRecords",
                spacing: 18, onAllTap: onMoltSavePreviewAllRecordsTap
            )
        }
    }

    private var savedToast: some View {
        HStack(spacing: 10) {
            Image("toast_check")
                .accessibilityHidden(true)
            Text("급여 기록을 저장했어요")
                .font(.custom("Jua", size: 13, relativeTo: .subheadline))
                .tracking(-0.1)
                .foregroundStyle(.white)
                .frame(minHeight: 19)
                .accessibilityIdentifier("home.moltSavePreview.toastTitle")
            Button(action: { onMoltSavePreviewUndo?() }) {
                Text("되돌리기")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(.white)
                    .frame(minHeight: 16)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.14), in: Capsule())
                    .contentShape(Rectangle().inset(by: -8))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.moltSavePreview.undo")
        }
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background {
            Capsule()
                .fill(HomePalette.primary)
                .shadow(color: Color(red: 31 / 255, green: 28 / 255, blue: 26 / 255).opacity(0.2), radius: 12, y: 10)
        }
        // Figma 토스트에는 없는 안내라 화면에는 그리지 않고 VoiceOver에만 남긴다.
        .overlay(alignment: .leading) {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityLabel("실제 기록은 저장되지 않았어요")
                .accessibilityAddTraits(.isStaticText)
                .accessibilityIdentifier("home.moltSavePreview.disclosure")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.toast")
    }

    private var bottomNavigation: some View {
        HStack(spacing: 8) {
            ForEach([MainTab.habitat, .records, .pets, .profile], id: \.self) { navigationItem($0) }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: 342, minHeight: navigationMinimumHeight)
        .figmaGlass(in: RoundedRectangle(cornerRadius: 28), from: 0.94, to: 0.64, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.bottomNavigation")
    }

    @ViewBuilder
    private func navigationItem(_ tab: MainTab) -> some View {
        let isSelected = tab == .habitat
        let label = MainTabLabel(tab: tab, isSelected: isSelected)
            .frame(minHeight: 44)
            .contentShape(RoundedRectangle(cornerRadius: 22))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(tab.title)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityIdentifier("home.bottomNavigation.\(tab.rawValue)")

        if let onMoltSavePreviewTabTap {
            Button { onMoltSavePreviewTabTap(tab) } label: { label }
                .buttonStyle(.plain)
        } else {
            label
        }
    }
}

private enum HomePalette {
    static let forest = Color(
        .sRGB,
        red: 47.0 / 255.0,
        green: 107.0 / 255.0,
        blue: 87.0 / 255.0,
        opacity: 1
    )
    static let primary = Color(
        .sRGB,
        red: 43.0 / 255.0,
        green: 42.0 / 255.0,
        blue: 38.0 / 255.0,
        opacity: 1
    )
    static let secondary = Color(
        .sRGB,
        red: 107.0 / 255.0,
        green: 103.0 / 255.0,
        blue: 94.0 / 255.0,
        opacity: 1
    )
    static let tertiary = Color(
        .sRGB,
        red: 115.0 / 255.0,
        green: 110.0 / 255.0,
        blue: 101.0 / 255.0,
        opacity: 1
    )
    static let line = Color(
        .sRGB,
        red: 230.0 / 255.0,
        green: 225.0 / 255.0,
        blue: 214.0 / 255.0,
        opacity: 1
    )
}
