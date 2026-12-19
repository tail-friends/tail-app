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

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일 EEEE"
        return formatter.string(from: Date.now)
    }

    private var heroHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 260 : 214
    }

    private var metricCardHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 172 : 140
    }

    private var navigationMinimumHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 82 : 54
    }

    private var scrollBottomPadding: CGFloat {
        navigationMinimumHeight + 24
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

    private var firstVisitHome: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                HomePalette.canvas.ignoresSafeArea()
                Image("home_background")
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped().ignoresSafeArea().accessibilityHidden(true)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        firstVisitHeader
                        Color.clear.frame(height: 4).accessibilityHidden(true)
                        firstVisitEmptyCard
                        firstVisitFeaturesCard
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 6)
                    .padding(.bottom, scrollBottomPadding)
                    .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier("home.firstVisit.scroll")
            }
            .overlay(alignment: .bottom) {
                if showsBottomNavigation {
                    bottomNavigation
                        .padding(.horizontal, 24)
                        .padding(.bottom, max(4, geometry.safeAreaInsets.bottom))
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var firstVisitHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                    .accessibilityIdentifier("home.firstVisit.date")
                Text("반가워요, 민준님")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(HomePalette.primary)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("home.firstVisit.greeting")
            }
            Spacer(minLength: 0)
            Button {
                onNotificationsTap?()
            } label: {
                Image(systemName: "bell")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(HomePalette.primary)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("알림")
            .accessibilityIdentifier("home.firstVisit.notification")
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

            Button {
                onRegisterTap?()
            } label: {
                Text("첫 친구 등록하기")
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? 56 : 48)
                    .background(HomePalette.forest, in: Capsule())
                    .overlay(Capsule().strokeBorder(.white.opacity(0.18), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .accessibilityHint("개체 등록 화면을 엽니다.")
            .accessibilityIdentifier("home.firstVisit.register")
        }
        .padding(.horizontal, 24)
        .padding(.top, 36)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white, lineWidth: 1))
        .shadow(color: HomePalette.shadow.opacity(0.65), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.firstVisit.empty")
    }

    private var firstVisitFeaturesCard: some View {
        VStack(spacing: 0) {
            firstVisitFeatureRow(
                icon: "icon/record",
                title: "기록하면 캐릭터가 반응해요",
                subtitle: "급여·탈피·체중을 남겨 보세요"
            )
            Rectangle().fill(HomePalette.line).frame(height: 1).padding(.leading, 46)
            firstVisitFeatureRow(
                icon: "bell",
                title: "돌봄 주기를 알려드려요",
                subtitle: "급여일과 탈피 예정일 알림"
            )
            Rectangle().fill(HomePalette.line).frame(height: 1).padding(.leading, 46)
            firstVisitFeatureRow(
                icon: "icon/weight",
                title: "성장을 한눈에",
                subtitle: "체중 변화를 그래프로 확인"
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.white, lineWidth: 1))
        .shadow(color: HomePalette.shadow.opacity(0.65), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.firstVisit.features")
    }

    private func firstVisitFeatureRow(icon: String, title: String, subtitle: String) -> some View {
        let featureID = icon.split(separator: "/").last.map(String.init) ?? icon
        return HStack(spacing: 12) {
            Group {
                if icon == "bell" {
                    Image(systemName: "bell")
                } else {
                    Image(icon).resizable().scaledToFit()
                }
            }
                .frame(width: 16, height: 16)
                .frame(width: 34, height: 34)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white, lineWidth: 1))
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

    private var defaultHome: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                HomePalette.canvas
                    .ignoresSafeArea()

                Image("home_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        header
                            .padding(.bottom, 25)

                        heroCard
                            .frame(height: heroHeight)
                            .padding(.bottom, 33)

                        feedingCallToAction
                            .padding(.bottom, 40)

                        metrics
                            .padding(.bottom, 12)

                        recentRecords
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
                    .padding(.bottom, scrollBottomPadding)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("home.scroll")
            }
            .overlay(alignment: .bottom) {
                if showsBottomNavigation {
                    bottomNavigation
                        .padding(.horizontal, 24)
                        .padding(.bottom, max(4, geometry.safeAreaInsets.bottom))
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var moltSaveCompletionPreview: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                HomePalette.canvas.ignoresSafeArea()
                Image("home_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        moltPreviewHeader
                            .padding(.bottom, 25)
                        moltPreviewHero
                            .frame(height: 232)
                            .padding(.bottom, 18)
                        moltPreviewFeedingCTA
                            .padding(.bottom, 18)
                        moltPreviewMetrics
                            .padding(.bottom, 12)
                        moltPreviewRecentRecords
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, max(0, max(geometry.safeAreaInsets.top, moltPreviewTopInset) - 12))
                    .padding(.bottom, 150)
                    .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier("home.moltSavePreview.scroll")
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 12) {
                    moltPreviewToast
                    bottomNavigation
                }
                .padding(.horizontal, 24)
                .offset(y: geometry.safeAreaInsets.bottom - 24)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var moltPreviewHeader: some View {
        HStack(spacing: 10) {
            Text("욱")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(HomePalette.forest, in: Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 1) }

            VStack(alignment: .leading, spacing: 1) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                Text("욱이의 하루")
                    .font(.custom("Jua", size: 20, relativeTo: .title2))
                    .foregroundStyle(HomePalette.forest)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "bell")
                .font(.system(size: 16))
                .foregroundStyle(HomePalette.primary)
                .frame(width: 36, height: 36)
                .background(.ultraThinMaterial, in: Circle())
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.header")
    }

    private var moltPreviewHero: some View {
        HomeGlassCard {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("욱이")
                            .font(.custom("Jua", size: 19, relativeTo: .title2))
                            .foregroundStyle(HomePalette.primary)
                        Text("레오파드 게코 · 2살 3개월")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(HomePalette.secondary)
                    }
                    Spacer(minLength: 4)
                    Text("냠냠, 잘 먹었어요")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HomePalette.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.78), in: Capsule())
                }
                Spacer(minLength: 8)
                HStack(spacing: 6) {
                    Circle().fill(HomePalette.muted).frame(width: 6, height: 6)
                    Text("배부름")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(HomePalette.primary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(.white.opacity(0.78), in: Capsule())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.hero")
    }

    private var moltPreviewFeedingCTA: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("다음 급여는 10월 24일이에요")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(.white)
                Text("오늘 급여 완료 · 귀뚜라미 5마리")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.softText)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(HomePalette.forest)
                .frame(width: 34, height: 34)
                .background(.white, in: Circle())
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 59)
        .background(HomePalette.forest, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.moltSavePreview.feedingCTA")
    }

    private var moltPreviewMetrics: some View {
        HStack(alignment: .top, spacing: 8) {
            HomeGlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("체중")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(HomePalette.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("52").font(.custom("Jua", size: 28, relativeTo: .title))
                        Text("g").font(.custom("Jua", size: 12, relativeTo: .caption))
                    }
                    .foregroundStyle(HomePalette.primary)
                    GeometryReader { proxy in
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: proxy.size.height * 0.75))
                            path.addCurve(
                                to: CGPoint(x: proxy.size.width, y: proxy.size.height * 0.28),
                                control1: CGPoint(x: proxy.size.width * 0.35, y: proxy.size.height * 0.72),
                                control2: CGPoint(x: proxy.size.width * 0.7, y: proxy.size.height * 0.38)
                            )
                        }
                        .stroke(HomePalette.secondary, style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                    }
                    .frame(height: 22)
                    Text("지난주보다 +2g")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HomePalette.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 140)
            .accessibilityIdentifier("home.moltSavePreview.weight")

            HomeGlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("탈피")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(HomePalette.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("12").font(.custom("Jua", size: 28, relativeTo: .title))
                        Text("일 전").font(.custom("Jua", size: 12, relativeTo: .caption))
                    }
                    .foregroundStyle(HomePalette.primary)
                    HStack(spacing: 3) {
                        ForEach(0..<7) { index in
                            Capsule()
                                .fill(index < 4 ? HomePalette.primary : HomePalette.line)
                                .frame(height: 4)
                        }
                    }
                    .frame(height: 22)
                    HStack(spacing: 5) {
                        Text("예상")
                            .font(.custom("Jua", size: 10, relativeTo: .caption2))
                            .foregroundStyle(HomePalette.forest)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(HomePalette.highlight, in: Capsule())
                        Text("약 9일 뒤 탈피")
                            .font(.custom("Jua", size: 10, relativeTo: .caption2))
                            .foregroundStyle(HomePalette.tertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 140)
            .accessibilityIdentifier("home.moltSavePreview.molting")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.metrics")
    }

    private var moltPreviewRecentRecords: some View {
        VStack(spacing: 8) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(HomePalette.primary)
                Spacer()
                if let onMoltSavePreviewAllRecordsTap {
                    Button("전체", action: onMoltSavePreviewAllRecordsTap)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HomePalette.secondary)
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("home.moltSavePreview.allRecords")
                } else {
                    Text("전체")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HomePalette.secondary)
                }
            }

            HomeGlassCard {
                VStack(spacing: 0) {
                    previewRecordRow(icon: "icon/feed", title: "급여", detail: "귀뚜라미 5마리 · 잘 받아먹음", date: "10.17")
                    Rectangle()
                        .fill(HomePalette.line.opacity(0.8))
                        .frame(height: 1)
                    previewRecordRow(icon: "icon/weight", title: "체중", detail: "52g · +1g", date: "10.13")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.records")
    }

    private func previewRecordRow(icon: String, title: String, detail: String, date: String) -> some View {
        HStack(spacing: 14) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(HomePalette.primary)
                Text(detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(date)
                .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                .foregroundStyle(HomePalette.tertiary)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private var moltPreviewToast: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(HomePalette.softText)
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(HomePalette.forest)
            }
            .frame(width: 18, height: 18)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("급여 기록을 저장했어요")
                    .font(.custom("Jua", size: 12, relativeTo: .subheadline))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("home.moltSavePreview.toastTitle")
                Text("실제 기록은 저장되지 않았어요")
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(.white.opacity(0.95))
                    .accessibilityIdentifier("home.moltSavePreview.disclosure")
            }
            Button("되돌리기", action: { onMoltSavePreviewUndo?() })
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .frame(minHeight: 32)
                .background(.white.opacity(0.14), in: Capsule())
                .accessibilityIdentifier("home.moltSavePreview.undo")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(HomePalette.primary, in: Capsule())
        .shadow(color: HomePalette.shadow, radius: 12, x: 0, y: 8)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.moltSavePreview.toast")
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("—")
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(HomePalette.forest, in: Circle())
                .overlay {
                    Circle()
                        .strokeBorder(.white, lineWidth: 1)
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text(dateText)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)

                Text("오늘의 사육장")
                    .font(.custom("Jua", size: 20, relativeTo: .title2))
                    .foregroundStyle(HomePalette.forest)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "bell")
                .font(.system(size: 16))
                .foregroundStyle(HomePalette.primary)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
                .overlay {
                    Circle()
                        .strokeBorder(.white.opacity(0.8), lineWidth: 1)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("알림, 준비 중")
                .accessibilityIdentifier("home.notification")
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.header")
    }

    private var heroCard: some View {
        HomeGlassCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("등록된 친구가 없어요")
                    .font(.custom("Jua", size: 19, relativeTo: .title2))
                    .foregroundStyle(HomePalette.primary)
                    .fixedSize(horizontal: false, vertical: true)

                Text("친구를 등록하면 여기에 표시돼요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                Color.clear
                    .frame(width: 92, height: 80)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)

                Spacer(minLength: 8)

                HStack(spacing: 6) {
                    Circle()
                        .fill(HomePalette.muted)
                        .frame(width: 6, height: 6)
                        .accessibilityHidden(true)

                    Text("기록 없음")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(HomePalette.primary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.8), lineWidth: 1)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("home.status")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.hero")
    }

    private var feedingCallToAction: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("급여 기록이 없어요")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text("친구를 등록하면 일정을 확인할 수 있어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.softText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(HomePalette.forest)
                .frame(width: 34, height: 34)
                .background(.white, in: Circle())
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 59)
        .background(HomePalette.forest, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("급여 기록이 없어요. 친구를 등록하면 일정을 확인할 수 있어요. 준비 중")
        .accessibilityIdentifier("home.feeding.notice")
    }

    private var metrics: some View {
        HStack(alignment: .top, spacing: 8) {
            metricCard(title: "체중", identifier: "home.weight")
            metricCard(title: "탈피", identifier: "home.molting")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.metrics")
    }

    private func metricCard(title: String, identifier: String) -> some View {
        HomeGlassCard {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 4) {
                    Text(title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(HomePalette.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(HomePalette.tertiary)
                        .accessibilityHidden(true)
                }

                Spacer(minLength: 4)

                Text("기록 없음")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                Spacer(minLength: 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity)
        .frame(height: metricCardHeight)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), 기록 없음. 준비 중")
        .accessibilityIdentifier(identifier)
    }

    private var recentRecords: some View {
        VStack(spacing: 0) {
            HStack {
                Text("최근 기록")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(HomePalette.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let onAllRecordsTap {
                    Button(action: onAllRecordsTap) {
                        Text("전체")
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(HomePalette.secondary)
                            .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("전체 기록 보기")
                    .accessibilityIdentifier("home.records.all")
                } else {
                    Text("전체")
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(HomePalette.secondary)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                        .accessibilityLabel("전체 기록 보기. 준비 중")
                        .accessibilityIdentifier("home.records.all")
                }
            }

            HomeGlassCard {
                Text("아직 기록이 없어요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(HomePalette.tertiary)
                    .frame(maxWidth: .infinity, minHeight: 90)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("home.records.empty")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.records")
    }

    private var bottomNavigation: some View {
        HStack(spacing: 8) {
            navigationItem(
                title: "사육장",
                icon: "icon/home",
                selected: true,
                identifier: "habitat",
                onTap: onMoltSavePreviewTabTap.map { action in { action(.habitat) } }
            )
            navigationItem(
                title: "기록",
                icon: "icon/record",
                selected: false,
                identifier: "records",
                onTap: onMoltSavePreviewTabTap.map { action in { action(.records) } }
            )
            navigationItem(
                title: "내 아이들",
                icon: "icon/egg",
                selected: false,
                identifier: "pets",
                onTap: onMoltSavePreviewTabTap.map { action in { action(.pets) } }
            )
            navigationItem(
                title: "마이",
                icon: "icon/user",
                selected: false,
                identifier: "profile",
                onTap: onMoltSavePreviewTabTap.map { action in { action(.profile) } }
            )
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: 342, minHeight: navigationMinimumHeight)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.76),
                                    .white.opacity(0.38)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(.white.opacity(0.86), lineWidth: 1)
        }
        .shadow(color: HomePalette.shadow, radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.bottomNavigation")
    }

    @ViewBuilder
    private func navigationItem(
        title: String,
        icon: String,
        selected: Bool,
        identifier: String,
        onTap: (() -> Void)? = nil
    ) -> some View {
        let label = VStack(spacing: 2) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .accessibilityHidden(true)

            Text(title)
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(selected ? HomePalette.forest : HomePalette.tertiary)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background {
            if selected {
                RoundedRectangle(cornerRadius: 22)
                    .fill(.white.opacity(0.88))
                    .shadow(color: HomePalette.shadow, radius: 3, x: 1, y: 2)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("home.bottomNavigation.\(identifier)")

        if let onTap {
            Button(action: onTap) { label }
                .buttonStyle(.plain)
        } else {
            label
        }
    }
}

private struct HomeGlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(17)
            .background {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.76),
                                        .white.opacity(0.38)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(.white.opacity(0.86), lineWidth: 1)
            }
            .shadow(color: HomePalette.shadow, radius: 16, x: 0, y: 12)
    }
}

private enum HomePalette {
    static let canvas = Color(
        .sRGB,
        red: 250.0 / 255.0,
        green: 247.0 / 255.0,
        blue: 240.0 / 255.0,
        opacity: 1
    )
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
    static let muted = Color(
        .sRGB,
        red: 171.0 / 255.0,
        green: 164.0 / 255.0,
        blue: 152.0 / 255.0,
        opacity: 1
    )
    static let line = Color(
        .sRGB,
        red: 230.0 / 255.0,
        green: 225.0 / 255.0,
        blue: 214.0 / 255.0,
        opacity: 1
    )
    static let highlight = Color(
        .sRGB,
        red: 243.0 / 255.0,
        green: 226.0 / 255.0,
        blue: 194.0 / 255.0,
        opacity: 1
    )
    static let softText = Color(
        .sRGB,
        red: 215.0 / 255.0,
        green: 230.0 / 255.0,
        blue: 220.0 / 255.0,
        opacity: 1
    )
    static let shadow = Color(
        .sRGB,
        red: 61.0 / 255.0,
        green: 51.0 / 255.0,
        blue: 41.0 / 255.0,
        opacity: 0.08
    )
}
