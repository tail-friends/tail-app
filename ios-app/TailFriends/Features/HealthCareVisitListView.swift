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
        FigmaScreen(title: "건강 관리", idPrefix: "healthCare", onBack: onBack) {
            HealthCareHeaderPill(title: "추가", identifier: "healthCare.add", action: showUnavailableNotice)
        } content: {
            HealthCareCategoryPicker(selected: .vetVisit, idPrefix: "healthCare", onSelectOther: showUnavailableNotice)
            nextVisitCard
            visitList
        } bottom: {
            EmptyView()
        }
        .alert("미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private var nextVisitCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("다음 방문")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 16)
                .accessibilityIdentifier("healthCare.nextVisit.label")

            Text("11월 1일 (일) · 해든 특수동물병원")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 20)
                .accessibilityIdentifier("healthCare.nextVisit.title")

            Text("치토 · 하루 전에 알려드려요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 16)
                .accessibilityIdentifier("healthCare.nextVisit.detail")
        }
        .padding(19)
        .frame(maxWidth: .infinity, alignment: .leading)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthCare.nextVisit")
    }

    private var visitList: some View {
        VStack(spacing: 0) {
            ForEach(visits) { visit in
                if visit.id != visits.first?.id {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }

                Button(action: showUnavailableNotice) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(visit.title)
                                .font(.custom("Jua", size: 13, relativeTo: .body))
                                .foregroundStyle(CreatureDetailStyle.ink)
                                .frame(minHeight: 18)
                                .accessibilityIdentifier("healthCare.visit.\(visit.id).title")
                            Text(visit.detail)
                                .font(.custom("Jua", size: 11, relativeTo: .caption))
                                .foregroundStyle(CreatureDetailStyle.tertiary)
                                .frame(minHeight: 16)
                                .accessibilityIdentifier("healthCare.visit.\(visit.id).detail")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Image("health_care_list_chevron_right")
                            .resizable()
                            .frame(width: 14, height: 14)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(visit.title), \(visit.detail)")
                .accessibilityIdentifier("healthCare.visit.\(visit.id)")
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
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

/// 11-3, 11-4 머리글 오른쪽의 작은 유리 버튼(높이 35).
private struct HealthCareHeaderPill: View {
    let title: String
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: 17)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                .contentShape(Rectangle().inset(by: -5))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}

/// 건강 관리 분류 바. 다른 분류는 아직 연결되지 않아 안내만 띄운다.
private struct HealthCareCategoryPicker: View {
    let selected: HealthCareCategory
    let idPrefix: String
    let onSelectOther: () -> Void

    var body: some View {
        FigmaSegmentedControl(
            options: HealthCareCategory.allCases.map {
                (value: $0, title: $0.title, identifier: "\(idPrefix).category.\($0.id)")
            },
            selection: Binding(get: { selected }, set: { if $0 != selected { onSelectOther() } }),
            isOnWhite: false,
            isAccent: true
        )
    }
}

private extension View {
    /// 11-4 카드: 그라데이션 없는 반투명 흰색. Figma에서 그림자는 카드 틀에 잘려 보이지 않는다.
    func healthClimateCard() -> some View {
        background(.white.opacity(0.55), in: CreatureDetailStyle.card)
            .overlay { CreatureDetailStyle.card.strokeBorder(.white, lineWidth: 1).allowsHitTesting(false) }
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
                        .foregroundStyle(CreatureDetailStyle.ink)

                    Text(disclosure)
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(CreatureDetailStyle.secondary)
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
        FigmaScreen(title: "건강 관리", idPrefix: "healthClimate", onBack: onBack) {
            HealthCareHeaderPill(title: "기록", identifier: "healthClimate.record", action: showUnavailableNotice)
        } content: {
            HealthCareCategoryPicker(selected: .temperature, idPrefix: "healthClimate", onSelectOther: showUnavailableNotice)
            currentCard
            weekCard
            historyCard
        } bottom: {
            EmptyView()
        }
        .alert("예시 미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: { Text(noticeMessage ?? "") }
    }

    private var currentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("현재 환경")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .frame(height: 16, alignment: .top)
                    Text("욱이 사육장 · 오늘 오전 9:00")
                        .font(.custom("Jua", size: 14))
                        .foregroundStyle(CreatureDetailStyle.ink)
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
        .healthClimateCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthClimate.current")
    }

    private func metric(title: String, value: String, id: String) -> some View {
        let isCoolZone = id == "cool"
        return VStack(spacing: 6) {
            Text(title).font(.custom("Jua", size: 11)).foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(height: 14)
            Text(value).font(.custom("Jua", size: 16)).foregroundStyle(CreatureDetailStyle.ink).minimumScaleFactor(0.8).lineLimit(1)
                .frame(height: 23)
                .accessibilityIdentifier("healthClimate.metric.\(id)")
        }
        .padding(.top, 9)
        .frame(maxWidth: .infinity).frame(height: 70, alignment: .top)
        .background(isCoolZone ? Color(red: 243 / 255.0, green: 226 / 255.0, blue: 194 / 255.0) : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.72), lineWidth: 1))
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("최근 7일").font(.custom("Jua", size: 15)).foregroundStyle(CreatureDetailStyle.ink)
                Spacer()
                Text("쿨존 온도").font(.custom("Jua", size: 11)).foregroundStyle(CreatureDetailStyle.secondary)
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
                Text("초록 띠는 적정 범위(24–27°C)예요").font(.custom("Jua", size: 11)).foregroundStyle(CreatureDetailStyle.secondary)
                    .accessibilityIdentifier("healthClimate.idealRange")
            }
            .frame(height: 18)
            .padding(.top, 12)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .frame(height: 176, alignment: .top)
        .healthClimateCard()
    }

    private var historyCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(ClimateSample.rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: 0) {
                    Text(row.date).font(.custom("Jua", size: 12)).foregroundStyle(CreatureDetailStyle.ink)
                        .frame(width: 92, alignment: .leading)
                    Spacer(minLength: 4)
                    Text("핫 \(row.hot) · 쿨 \(row.cool) · \(row.humidity)")
                        .font(.custom("Jua", size: 11))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(width: 214, alignment: .trailing)
                }
                .frame(height: 36)
                .padding(.bottom, 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.date), 핫존 \(row.hot), 쿨존 \(row.cool), 습도 \(row.humidity)")
                .accessibilityIdentifier("healthClimate.row.\(row.id)")
                if index < ClimateSample.rows.count - 1 { Rectangle().fill(CreatureDetailStyle.line).frame(height: 1) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .frame(height: 150, alignment: .top)
        .healthClimateCard()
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
                    Text("11-4 · 건강 관리 · 온습도").font(.custom("Jua", size: 18)).foregroundStyle(CreatureDetailStyle.ink)
                    Text(disclosure).font(.custom("Jua", size: 12)).foregroundStyle(CreatureDetailStyle.secondary).multilineTextAlignment(.center).padding(.horizontal, 32).accessibilityIdentifier("healthClimate.preview.disclosure")
                    Button("다시 열기") { isShowingScreen = true }.font(.custom("Jua", size: 16)).accessibilityIdentifier("healthClimate.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250/255, green: 247/255, blue: 240/255))
            }
        }
        .preferredColorScheme(.light)
    }
}
