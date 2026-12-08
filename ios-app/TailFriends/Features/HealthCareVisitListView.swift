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
            .shadow(color: HealthCarePalette.shadow.opacity(0.08), radius: 16, x: 0, y: 6)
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
