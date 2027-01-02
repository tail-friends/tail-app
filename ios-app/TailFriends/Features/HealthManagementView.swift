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
        FigmaScreen(title: "건강 관리", idPrefix: "healthOverview", onBack: onBack) {
            EmptyView()
        } content: {
            categories
            chitoWarning
            leoWarning
            FigmaSectionTitle(title: "지난 경고", identifier: "healthOverview.past.title")
            pastWarnings
        } bottom: {}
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

    /// Figma에서 "준비 중" 배지는 진료와 온습도 사이의 위쪽에 따로 놓인다.
    private var categories: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(["경고", "사진 체크", "진료", "온습도"], id: \.self) { item in
                let isSelected = item == "경고"
                Button(action: showUnavailableNotice) {
                    Text(item)
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .foregroundStyle(isSelected ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 16)
                        .padding(.vertical, isSelected ? 9 : 8)
                        .background {
                            if isSelected { Color.clear.figmaSelectedSurface(in: Capsule()) }
                        }
                        .contentShape(Rectangle().inset(by: -5))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("healthOverview.tab.\(item)")

                if item == "진료" {
                    Text("준비 중")
                        .font(.custom("Jua", size: 10))
                        .foregroundStyle(CreatureDetailStyle.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(CreatureDetailStyle.badge, in: Capsule())
                        .fixedSize()
                        .accessibilityIdentifier("healthOverview.tab.vet.badge")
                }
            }
        }
        .padding(4)
        .figmaGlass(in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthOverview.tabs")
    }

    private var chitoWarning: some View {
        VStack(alignment: .leading, spacing: 10) {
            warningRow(
                initial: "치", name: "치토", title: "체중 12% 감소", detail: "최근 30일 468g → 412g",
                color: CreatureDetailStyle.clay
            ) {
                Button(action: onOpenChitoWarning) {
                    CreatureDetailPill(title: "확인", color: CreatureDetailStyle.secondary)
                        .contentShape(Rectangle().inset(by: -6))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("healthOverview.chito.confirm")
            }
            HStack(spacing: 8) {
                unavailableButton("진료 기록", identifier: "healthOverview.vetRecord.치토")
                unavailableButton("사육 가이드", identifier: "healthOverview.guide.치토")
            }
        }
        .padding(15)
        .figmaAmberGlass(shadowOpacity: 0.06)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthOverview.warning.치토")
    }

    private var leoWarning: some View {
        warningRow(
            initial: "레", name: "레오", title: "습도 범위 밖", detail: "38% · 적정 60–80%",
            color: CreatureDetailStyle.warning
        ) {
            CreatureDetailPill(title: "확인", color: CreatureDetailStyle.secondary)
                .accessibilityIdentifier("healthOverview.leo.confirm")
        }
        .padding(15)
        .figmaAmberGlass(shadowOpacity: 0.06)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthOverview.warning.레오")
    }

    private func warningRow<Trailing: View>(
        initial: String, name: String, title: String, detail: String, color: Color,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 10) {
            FigmaPetAvatar(initial: initial)
            FigmaRowText(
                title: "\(name) · \(title)", detail: detail,
                titleColor: color, detailColor: CreatureDetailStyle.secondary,
                titleIdentifier: "healthOverview.warning.\(name).title"
            )
            trailing()
        }
    }

    private func unavailableButton(_ title: String, identifier: String) -> some View {
        Button(action: showUnavailableNotice) {
            CreatureDetailPill(title: title, color: CreatureDetailStyle.secondary)
                .opacity(0.45)
                .contentShape(Rectangle().inset(by: -6))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private var pastWarnings: some View {
        VStack(spacing: 0) {
            pastRow(initial: "욱", title: "욱이 · 거식 3번 연속", date: "9월 2일 · 해제")
            CreatureDetailStyle.line.frame(height: 1).opacity(0.65).accessibilityHidden(true)
            pastRow(initial: "세", title: "세라 · 묽은 변 2번 연속", date: "8월 14일 · 해제", isPlain: true)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 3)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("healthOverview.history")
    }

    private func pastRow(initial: String, title: String, date: String, isPlain: Bool = false) -> some View {
        HStack(spacing: 12) {
            FigmaPetAvatar(initial: initial, isPlain: isPlain)
            FigmaRowText(title: title, detail: date)
        }
        .padding(.vertical, 14)
        .opacity(0.65)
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
}

#Preview { HealthManagementView() }
