import SwiftUI

struct HealthManagementView: View {
    let onBack: () -> Void
    let onOpenChitoWarning: () -> Void
    @State private var isShowingUnavailableNotice = false
    @State private var unavailableNoticeID = UUID()

    init(onBack: @escaping () -> Void = {}, onOpenChitoWarning: @escaping () -> Void = {}) {
        self.onBack = onBack
        self.onOpenChitoWarning = onOpenChitoWarning
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("health_management_background")
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped().ignoresSafeArea().accessibilityHidden(true)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        categories
                        chitoWarning
                        leoWarning
                        pastWarnings
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 390)
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
        .statusBarHidden(true)
        .overlay(alignment: .top) { statusBar.offset(y: -38) }
        .overlay(alignment: .bottom) {
            if isShowingUnavailableNotice {
                Button(action: dismissUnavailableNotice) {
                    Text("준비 중인 기능이에요 · 다음 업데이트에서 만나요")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("healthOverview.toast")
                .padding(.bottom, 20)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private var statusBar: some View {
        HStack {
            Text("9:41").font(.custom("Jua", size: 16)).foregroundStyle(HealthOverviewPalette.ink)
            Spacer()
            Image("health_management_indicators").resizable().frame(width: 68, height: 13)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 38)
        .padding(.top, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("9:41")
        .accessibilityIdentifier("healthOverview.statusBar")
    }

    private var header: some View {
        ZStack {
            Text("건강 관리").font(.custom("Jua", size: 14)).foregroundStyle(HealthOverviewPalette.ink)
                .accessibilityIdentifier("healthOverview.title")
            HStack {
                Button(action: onBack) {
                    Image("health_care_list_back").resizable().frame(width: 16, height: 16)
                        .frame(width: 36, height: 36).background(.white.opacity(0.76), in: Circle())
                }.buttonStyle(.plain).accessibilityLabel("뒤로").accessibilityIdentifier("healthOverview.back")
                Spacer()
                Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
            }
        }.frame(height: 44).padding(.top, 5)
    }

    private var categories: some View {
        HStack(spacing: 0) {
            ForEach(["경고", "사진 체크", "진료", "온습도"], id: \.self) { item in
                Button { showUnavailableNotice() } label: {
                    HStack(spacing: 3) {
                        Text(item).font(.custom("Jua", size: 12)).lineLimit(1)
                        if item == "진료" {
                            Text("준비 중").font(.custom("Jua", size: 10)).foregroundStyle(HealthOverviewPalette.secondary)
                                .padding(.horizontal, 7).padding(.vertical, 2)
                                .background(HealthOverviewPalette.badge, in: Capsule())
                                .accessibilityIdentifier("healthOverview.tab.vet.badge")
                        }
                    }
                    .foregroundStyle(item == "경고" ? HealthOverviewPalette.ink : HealthOverviewPalette.muted)
                    .frame(maxWidth: .infinity).frame(height: 42)
                    .background {
                        if item == "경고" {
                            Capsule()
                                .fill(HealthOverviewPalette.surface)
                                .overlay(Capsule().strokeBorder(HealthOverviewPalette.divider.opacity(0.9), lineWidth: 1))
                                .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(0.06), radius: 2, x: 0, y: 1)
                                .shadow(color: Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(0.10), radius: 8, x: 0, y: 2)
                        }
                    }
                }.buttonStyle(.plain).accessibilityIdentifier("healthOverview.tab.\(item)")
            }
        }
        .padding(3).background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .accessibilityElement(children: .contain).accessibilityIdentifier("healthOverview.tabs")
    }

    private var chitoWarning: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                petAvatar("치", background: HealthOverviewPalette.green, foreground: .white, fontSize: 10)
                VStack(alignment: .leading, spacing: 2) {
                    Text("치토 · 체중 12% 감소").font(.custom("Jua", size: 13)).foregroundStyle(HealthOverviewPalette.clay)
                        .frame(height: 19, alignment: .leading)
                        .accessibilityIdentifier("healthOverview.warning.치토.title")
                    Text("최근 30일 468g → 412g").font(.custom("Jua", size: 11)).foregroundStyle(HealthOverviewPalette.secondary)
                        .frame(height: 14, alignment: .leading)
                }
                Spacer(minLength: 0)
                Button(action: onOpenChitoWarning) {
                    confirmationPill
                }.buttonStyle(.plain).accessibilityIdentifier("healthOverview.chito.confirm")
            }
            HStack(spacing: 8) {
                Button { showUnavailableNotice() } label: { actionPill("진료 기록") }
                    .buttonStyle(.plain).accessibilityIdentifier("healthOverview.vetRecord.치토")
                Button { showUnavailableNotice() } label: { actionPill("사육 가이드") }
                    .buttonStyle(.plain).accessibilityIdentifier("healthOverview.guide.치토")
            }
        }
        .padding(15).background(HealthOverviewGlassCard(gradient: HealthOverviewPalette.alertGradient, shadow: HealthOverviewPalette.alertShadow, shadowRadius: 24, shadowY: 8))
        .accessibilityElement(children: .contain).accessibilityIdentifier("healthOverview.warning.치토")
    }

    private var leoWarning: some View {
        HStack(spacing: 10) {
            petAvatar("레", background: HealthOverviewPalette.green, foreground: .white, fontSize: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text("레오 · 습도 범위 밖").font(.custom("Jua", size: 13)).foregroundStyle(HealthOverviewPalette.warning)
                    .frame(height: 19, alignment: .leading)
                    .accessibilityIdentifier("healthOverview.warning.레오.title")
                Text("38% · 적정 60–80%").font(.custom("Jua", size: 11)).foregroundStyle(HealthOverviewPalette.secondary)
                    .frame(height: 14, alignment: .leading)
            }
            Spacer(minLength: 0)
            confirmationPill
                .accessibilityIdentifier("healthOverview.leo.confirm")
        }
        .padding(15).background(HealthOverviewGlassCard(gradient: HealthOverviewPalette.alertGradient, shadow: HealthOverviewPalette.alertShadow, shadowRadius: 24, shadowY: 8))
        .accessibilityElement(children: .contain).accessibilityIdentifier("healthOverview.warning.레오")
    }

    private var confirmationPill: some View {
        Text("확인").font(.custom("Jua", size: 12)).foregroundStyle(HealthOverviewPalette.secondary)
            .frame(height: 16)
            .padding(.horizontal, 14).padding(.vertical, 7)
            .frame(height: 32)
            .background(.ultraThinMaterial, in: Capsule())
            .background { Capsule().fill(LinearGradient(colors: [.white.opacity(0.94), .white.opacity(0.64)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
            .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
    }

    private func petAvatar(_ initial: String, background: Color, foreground: Color, fontSize: CGFloat) -> some View {
        Text(initial).font(.custom("Jua", size: fontSize)).foregroundStyle(foreground)
            .frame(width: 36, height: 36).background(background, in: Circle())
            .overlay(Circle().strokeBorder(HealthOverviewPalette.glassBorder, lineWidth: 1))
            .accessibilityHidden(true)
    }

    private func actionPill(_ title: String) -> some View {
        Text(title).font(.custom("Jua", size: 12)).foregroundStyle(HealthOverviewPalette.secondary)
            .frame(height: 16)
            .padding(.horizontal, 14).padding(.vertical, 7)
            .frame(height: 32)
            .background(.ultraThinMaterial, in: Capsule())
            .background { Capsule().fill(LinearGradient(colors: [.white.opacity(0.94), .white.opacity(0.64)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
            .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
            .opacity(0.45)
    }

    private func showUnavailableNotice() {
        let currentNoticeID = UUID()
        unavailableNoticeID = currentNoticeID
        withAnimation(.easeOut(duration: 0.2)) { isShowingUnavailableNotice = true }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.5))
            guard unavailableNoticeID == currentNoticeID else { return }
            withAnimation(.easeIn(duration: 0.2)) { isShowingUnavailableNotice = false }
        }
    }

    private func dismissUnavailableNotice() {
        unavailableNoticeID = UUID()
        withAnimation(.easeIn(duration: 0.2)) { isShowingUnavailableNotice = false }
    }

    private var pastWarnings: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("지난 경고").font(.custom("Jua", size: 13)).foregroundStyle(HealthOverviewPalette.secondary)
                .frame(height: 19, alignment: .leading)
                .accessibilityIdentifier("healthOverview.past.title")
                .padding(.bottom, 18)
            VStack(spacing: 0) {
                pastRow(name: "욱이", title: "거식 3번 연속", date: "9월 2일 · 해제", isWook: true)
                Rectangle().fill(HealthOverviewPalette.divider).frame(height: 1)
                pastRow(name: "세라", title: "묽은 변 2번 연속", date: "8월 14일 · 해제", isWook: false)
            }
            .padding(.horizontal, 17).padding(.vertical, 3)
            .background(HealthOverviewGlassCard(gradient: HealthOverviewPalette.historyGradient, shadow: HealthOverviewPalette.historyShadow, shadowRadius: 32, shadowY: 12))
            .accessibilityIdentifier("healthOverview.history")
        }
        .padding(.top, 4)
        .accessibilityElement(children: .contain).accessibilityIdentifier("healthOverview.past")
    }

    private func pastRow(name: String, title: String, date: String, isWook: Bool) -> some View {
        HStack(spacing: 12) {
            petAvatar(isWook ? "욱" : "세", background: isWook ? HealthOverviewPalette.green : .white, foreground: isWook ? .white : HealthOverviewPalette.ink, fontSize: isWook ? 10 : 13)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(name) · \(title)").font(.custom("Jua", size: 13)).foregroundStyle(HealthOverviewPalette.ink)
                    .frame(height: 19, alignment: .leading)
                Text(date).font(.custom("Jua", size: 11)).foregroundStyle(HealthOverviewPalette.muted)
                    .frame(height: 14, alignment: .leading)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .opacity(0.65)
    }
}

private enum HealthOverviewPalette {
    static let ink = Color(red: 43 / 255, green: 42 / 255, blue: 38 / 255)
    static let secondary = Color(red: 107 / 255, green: 103 / 255, blue: 94 / 255)
    static let muted = Color(red: 115 / 255, green: 110 / 255, blue: 101 / 255)
    static let green = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
    static let surface = Color.white
    static let clay = Color(red: 178 / 255, green: 59 / 255, blue: 48 / 255)
    static let warning = Color(red: 150 / 255, green: 87 / 255, blue: 12 / 255)
    static let divider = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
    static let badge = Color(red: 243 / 255, green: 239 / 255, blue: 230 / 255)
    static let glassBorder = Color.white.opacity(0.9)
    static let alertShadow = Color(red: 61 / 255, green: 46 / 255, blue: 31 / 255).opacity(15 / 255)
    static let historyShadow = Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(20 / 255)
    static let alertGradient = LinearGradient(colors: [.white.opacity(0.88), Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255).opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let historyGradient = LinearGradient(colors: [.white.opacity(0.78), .white.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
}

private struct HealthOverviewGlassCard: View {
    let gradient: LinearGradient
    var shadow: Color
    var shadowRadius: CGFloat
    var shadowY: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous).fill(.ultraThinMaterial)
            .overlay { RoundedRectangle(cornerRadius: 22).fill(gradient) }
            .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(.white, lineWidth: 1) }
            .shadow(color: shadow, radius: shadowRadius, x: 0, y: shadowY)
            .accessibilityHidden(true)
    }
}

#Preview { HealthManagementView() }
