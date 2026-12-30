import SwiftUI

struct HealthCareVisitListView: View {
    private let onBack: () -> Void

    @State private var noticeMessage: String?

    private let visits = [
        HealthCareVisitSample(
            id: "parasite",
            title: "10월 18일  치토 · 장내 기생충",
            detail: "구충제 5일분 · 투약 일정 진행 중"
        ),
        HealthCareVisitSample(
            id: "checkup",
            title: "7월 2일  욱이 · 정기 검진",
            detail: "이상 없음"
        ),
        HealthCareVisitSample(
            id: "shed",
            title: "4월 11일  레오 · 탈피 부전",
            detail: "발가락 허물 제거"
        )
    ]

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("health_care_list_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 18) {
                    navigationHeader
                    categoryPicker
                    nextVisitCard
                    visitList
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 390, maxHeight: .infinity, alignment: .top)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                .offset(y: 14)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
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
            Text("건강 관리")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(HealthCarePalette.ink)
                .accessibilityIdentifier("healthCare.title")

            HStack {
                Button(action: onBack) {
                    Image("health_care_list_back")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.76), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("healthCare.back")

                Spacer(minLength: 0)

                Button {
                    showUnavailableNotice()
                } label: {
                    Text("추가")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(HealthCarePalette.secondary)
                        .padding(.horizontal, 14)
                        .frame(height: 35)
                        .background(.white.opacity(0.76), in: Capsule())
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
                        .frame(minWidth: 50, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("healthCare.add")
            }
        }
        .frame(height: 44)
    }

    private var categoryPicker: some View {
        HStack(spacing: 0) {
            ForEach(HealthCareCategory.allCases) { category in
                Button {
                    guard category != .vetVisit else { return }
                    showUnavailableNotice()
                } label: {
                    Text(category.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(category == .vetVisit ? .white : HealthCarePalette.muted)
                        .frame(maxWidth: .infinity)
                        .frame(height: 37)
                        .background {
                            if category == .vetVisit {
                                Capsule()
                                    .fill(HealthCarePalette.green)
                                    .overlay {
                                        Capsule()
                                            .strokeBorder(HealthCarePalette.divider.opacity(0.9), lineWidth: 1)
                                    }
                                    .shadow(
                                        color: Color(red: 61 / 255.0, green: 46 / 255.0, blue: 31 / 255.0).opacity(0.06),
                                        radius: 2,
                                        x: 0,
                                        y: 1
                                    )
                                    .shadow(
                                        color: Color(red: 61 / 255.0, green: 46 / 255.0, blue: 31 / 255.0).opacity(0.1),
                                        radius: 8,
                                        x: 0,
                                        y: 2
                                    )
                            }
                        }
                        .frame(height: 43)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category.title)
                .accessibilityValue(category == .vetVisit ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("healthCare.category.\(category.id)")
            }
        }
        .padding(3)
        .background(.ultraThinMaterial, in: Capsule())
        .background {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.78), .white.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .frame(height: 45)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthCare.categories")
    }

    private var nextVisitCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("방문 예시")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(HealthCarePalette.muted)
                .accessibilityIdentifier("healthCare.nextVisit.label")

            Text("11월 1일 (일) · 해든 특수동물병원")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(HealthCarePalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .accessibilityIdentifier("healthCare.nextVisit.title")

            Text("치토 · 알림 미연결")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(HealthCarePalette.secondary)
                .accessibilityIdentifier("healthCare.nextVisit.detail")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .frame(height: 102)
        .background(HealthCareGlassCard(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthCare.nextVisit")
    }

    private var visitList: some View {
        VStack(spacing: 0) {
            ForEach(Array(visits.enumerated()), id: \.element.id) { index, visit in
                Button {
                    showUnavailableNotice()
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(visit.title)
                                .font(.custom("Jua", size: 13, relativeTo: .body))
                                .foregroundStyle(HealthCarePalette.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .accessibilityIdentifier("healthCare.visit.\(visit.id).title")

                            Text(visit.detail)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(HealthCarePalette.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .accessibilityIdentifier("healthCare.visit.\(visit.id).detail")
                        }

                        Spacer(minLength: 0)

                        Image("health_care_list_chevron_right")
                            .resizable()
                            .frame(width: 14, height: 14)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 1)
                    .frame(maxWidth: .infinity)
                    .frame(height: 65, alignment: .center)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(visit.title), \(visit.detail)")
                .accessibilityIdentifier("healthCare.visit.\(visit.id)")

                if index < visits.count - 1 {
                    Rectangle()
                        .fill(HealthCarePalette.divider)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .frame(height: 207)
        .background(HealthCareGlassCard(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthCare.visits")
    }

    private func showUnavailableNotice() {
        noticeMessage = "이 화면은 예시예요. 진료 기록을 불러오거나 추가하는 기능은 아직 연결되지 않았어요."
    }
}

private struct HealthCareVisitSample: Identifiable {
    let id: String
    let title: String
    let detail: String
}

private enum HealthCareCategory: String, CaseIterable, Identifiable {
    case warning
    case photoCheck
    case vetVisit
    case temperature

    var id: String { rawValue }

    var title: String {
        switch self {
        case .warning: "경고"
        case .photoCheck: "사진 체크"
        case .vetVisit: "진료"
        case .temperature: "온습도"
        }
    }
}

private enum HealthCarePalette {
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let muted = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let green = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let divider = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
    static let shadow = Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0)
}

private struct HealthCareGlassCard: View {
    let cornerRadius: CGFloat
    var shadowOpacity: Double = 0.08

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .shadow(color: HealthCarePalette.shadow.opacity(shadowOpacity), radius: 16, x: 0, y: 6)
            .accessibilityHidden(true)
    }
}

struct HealthCareVisitListPreviewHost: View {
    @State private var isShowingScreen = true
    @State private var isDisclosurePresented = true

    private let disclosure = "방문 날짜, 병원, 기록은 Figma 예시예요. 실제 진료 이력이나 진단이 아니며, 방문 일정과 알림은 연결되지 않았어요."

    var body: some View {
        Group {
            if isShowingScreen {
                HealthCareVisitListView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("11-3 · 건강 관리 · 진료")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(HealthCarePalette.ink)

                    Text(disclosure)
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(HealthCarePalette.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("healthCare.preview.disclosure")

                    Button("다시 열기") { isShowingScreen = true }
                        .font(.custom("Jua", size: 16))
                        .accessibilityIdentifier("healthCare.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
            }
        }
        .preferredColorScheme(.light)
        .alert("예시 미리보기", isPresented: $isDisclosurePresented) {
            Button("계속 보기", role: .cancel) {}
        } message: {
            Text(disclosure)
        }
    }
}

#Preview {
    HealthCareVisitListView()
}

struct HealthCareTemperatureHumidityView: View {
    private let onBack: () -> Void
    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) { self.onBack = onBack }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                Image("health_care_temperature_humidity_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 18) {
                    header
                    categories
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 18) {
                            currentCard
                            weekCard
                            historyCard
                        }
                        .padding(.bottom, 18)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .frame(maxWidth: 390, maxHeight: .infinity, alignment: .top)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
        .alert("예시 미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: { Text(noticeMessage ?? "") }
    }

    private var header: some View {
        ZStack {
            Text("건강 관리")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(HealthCarePalette.ink)
                .accessibilityIdentifier("healthClimate.title")
            HStack {
                Button(action: onBack) {
                    Image("health_care_temperature_humidity_back")
                        .resizable().frame(width: 16, height: 16)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.76), in: Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("healthClimate.back")
                Spacer(minLength: 0)
                Button { showUnavailableNotice() } label: {
                    Text("기록")
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(HealthCarePalette.secondary)
                        .padding(.horizontal, 14)
                        .frame(height: 35)
                        .background(.white.opacity(0.76), in: Capsule())
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
                        .frame(minWidth: 50, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("healthClimate.record")
            }
        }
        .frame(height: 44)
    }

    private var categories: some View {
        HStack(spacing: 0) {
            ForEach(HealthCareCategory.allCases) { category in
                Button {
                    guard category == .temperature else { showUnavailableNotice(); return }
                } label: {
                    Text(category.title)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(category == .temperature ? .white : HealthCarePalette.muted)
                        .frame(maxWidth: .infinity).frame(height: 37)
                        .background {
                            if category == .temperature {
                                Capsule().fill(HealthCarePalette.green)
                                    .overlay(Capsule().strokeBorder(HealthCarePalette.divider.opacity(0.9), lineWidth: 1))
                                    .shadow(color: Color(red: 61/255, green: 46/255, blue: 31/255).opacity(0.06), radius: 2, x: 0, y: 1)
                                    .shadow(color: Color(red: 61/255, green: 46/255, blue: 31/255).opacity(0.1), radius: 8, x: 0, y: 2)
                            }
                        }
                        .frame(height: 43)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category.title)
                .accessibilityValue(category == .temperature ? "선택됨" : "선택 안 됨")
                .accessibilityIdentifier("healthClimate.category.\(category.id)")
            }
        }
        .padding(3)
        .background(.ultraThinMaterial, in: Capsule())
        .background(Capsule().fill(LinearGradient(colors: [.white.opacity(0.78), .white.opacity(0.40)], startPoint: .topLeading, endPoint: .bottomTrailing)))
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .frame(height: 45)
    }

    private var currentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("현재 환경")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(HealthCarePalette.muted)
                        .frame(height: 16, alignment: .top)
                    Text("욱이 사육장 · 오늘 오전 9:00")
                        .font(.custom("Jua", size: 14))
                        .foregroundStyle(HealthCarePalette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(height: 20, alignment: .top)
                }
                Spacer(minLength: 4)
                Text("쿨존 낮음")
                    .font(.custom("Jua", size: 11)).foregroundStyle(Color(red: 51 / 255.0, green: 107 / 255.0, blue: 65 / 255.0))
                    .frame(width: 76, height: 25)
                    .background(Color(red: 243 / 255.0, green: 226 / 255.0, blue: 194 / 255.0), in: Capsule())
                    .offset(y: 1)
                    .accessibilityIdentifier("healthClimate.alert")
            }
            .padding(.horizontal, 2)
            HStack(spacing: 8) {
                metric(title: "핫존", value: "31.5°C", id: "hot")
                metric(title: "쿨존", value: "22.0°C", id: "cool")
                metric(title: "습도", value: "38%", id: "humidity")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .frame(height: 142)
        .background(HealthCareGlassCard(cornerRadius: 22, shadowOpacity: 0.05))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthClimate.current")
    }

    private func metric(title: String, value: String, id: String) -> some View {
        let isCoolZone = id == "cool"
        return VStack(spacing: 5) {
            Text(title).font(.custom("Jua", size: 11)).foregroundStyle(HealthCarePalette.muted)
            Text(value).font(.custom("Jua", size: 16)).foregroundStyle(HealthCarePalette.ink).minimumScaleFactor(0.8).lineLimit(1)
                .accessibilityIdentifier("healthClimate.metric.\(id)")
        }
        .frame(maxWidth: .infinity).frame(height: 70)
        .background(isCoolZone ? Color(red: 243 / 255.0, green: 226 / 255.0, blue: 194 / 255.0) : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.72), lineWidth: 1))
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("최근 7일").font(.custom("Jua", size: 15)).foregroundStyle(HealthCarePalette.ink)
                Spacer()
                Text("쿨존 온도").font(.custom("Jua", size: 11)).foregroundStyle(HealthCarePalette.secondary)
            }
            .frame(height: 22)
            .padding(.bottom, 10)
            GeometryReader { chart in
                ZStack(alignment: .topLeading) {
                    Image("health_care_temperature_range")
                        .resizable()
                        .frame(width: chart.size.width, height: 30)
                        .position(x: chart.size.width / 2, y: 34)
                    Image("health_care_temperature_line")
                        .resizable()
                        .frame(width: chart.size.width - 16, height: 38.5)
                        .position(x: chart.size.width / 2, y: 46.5)
                    Image("health_care_temperature_marker")
                        .resizable()
                        .frame(width: 8, height: 8)
                        .position(x: chart.size.width - 8, y: 64)
                }
            }
            .frame(height: 76)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("최근 7일 쿨존 온도 변화 예시 그래프")
            .accessibilityIdentifier("healthClimate.chart")
            HStack(spacing: 5) {
                Circle().fill(Color(red: 51 / 255.0, green: 107 / 255.0, blue: 65 / 255.0)).frame(width: 7, height: 7)
                Text("초록 띠는 적정 범위(24–27°C)예요").font(.custom("Jua", size: 11)).foregroundStyle(HealthCarePalette.secondary)
                    .accessibilityIdentifier("healthClimate.idealRange")
            }
            .frame(height: 18)
            .padding(.top, 12)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .frame(height: 176, alignment: .top)
        .background(HealthCareGlassCard(cornerRadius: 22, shadowOpacity: 0.05))
    }

    private var historyCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(ClimateSample.rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: 0) {
                    Text(row.date).font(.custom("Jua", size: 12)).foregroundStyle(HealthCarePalette.ink)
                        .frame(width: 92, alignment: .leading)
                    Spacer(minLength: 4)
                    Text("핫 \(row.hot) · 쿨 \(row.cool) · \(row.humidity)")
                        .font(.custom("Jua", size: 11))
                        .foregroundStyle(HealthCarePalette.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(width: 214, alignment: .trailing)
                }
                .frame(height: 38)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.date), 핫존 \(row.hot), 쿨존 \(row.cool), 습도 \(row.humidity)")
                .accessibilityIdentifier("healthClimate.row.\(row.id)")
                if index < ClimateSample.rows.count - 1 { Rectangle().fill(HealthCarePalette.divider).frame(height: 1) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .frame(height: 150, alignment: .top)
        .background(HealthCareGlassCard(cornerRadius: 22, shadowOpacity: 0.05))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthClimate.history")
    }

    private func showUnavailableNotice() {
        noticeMessage = "온습도와 기록은 Figma 예시예요. 실제 센서 측정, 저장, 다른 건강 관리 화면 연결은 아직 준비되지 않았어요."
    }
}

private struct ClimateSample {
    let id: String
    let date: String
    let hot: String
    let cool: String
    let humidity: String
    static let rows = [
        ClimateSample(id: "oct20", date: "10월 20일", hot: "31.5°C", cool: "22.0°C", humidity: "38%"),
        ClimateSample(id: "oct19", date: "10월 19일", hot: "31.0°C", cool: "23.5°C", humidity: "36%"),
        ClimateSample(id: "oct18", date: "10월 18일", hot: "30.5°C", cool: "25.0°C", humidity: "35%")
    ]
}

struct HealthCareTemperatureHumidityPreviewHost: View {
    @State private var isShowingScreen = true
    private let disclosure = "개체 이름과 온습도 수치는 Figma 예시예요. 실제 센서 측정이나 건강 조언이 아니며, 기록 저장과 센서 연결은 동작하지 않아요."

    var body: some View {
        Group {
            if isShowingScreen {
                HealthCareTemperatureHumidityView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("11-4 · 건강 관리 · 온습도").font(.custom("Jua", size: 18)).foregroundStyle(HealthCarePalette.ink)
                    Text(disclosure).font(.custom("Jua", size: 12)).foregroundStyle(HealthCarePalette.secondary).multilineTextAlignment(.center).padding(.horizontal, 32).accessibilityIdentifier("healthClimate.preview.disclosure")
                    Button("다시 열기") { isShowingScreen = true }.font(.custom("Jua", size: 16)).accessibilityIdentifier("healthClimate.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250/255, green: 247/255, blue: 240/255))
            }
        }
        .preferredColorScheme(.light)
    }
}
