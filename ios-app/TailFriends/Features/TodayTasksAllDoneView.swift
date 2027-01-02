import SwiftUI

struct TodayTasksAllDoneView: View {
    private let onBack: () -> Void
    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        TodayTasksScaffold(idPrefix: "todayTasks") {
            Button {
                noticeMessage = "여러 개 선택은 화면 미리보기용 버튼이며 아직 연결되지 않았어요."
            } label: {
                CreatureDetailPill(title: "여러 개 선택", color: CreatureDetailStyle.secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("여러 개 선택, 미리보기")
            .accessibilityIdentifier("todayTasks.multiSelect")
        } content: {
            completionHero

            TodayTasksSection(title: "완료", count: "4") {
                TodayTasksCard {
                    ForEach(TodayTaskPreview.samples) { task in
                        if task.id != TodayTaskPreview.samples.first?.id { TodayTasksDivider().opacity(0.6) }
                        completedRow(task)
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("todayTasks.completedList")
            }
        } bar: {
            TodayTasksTabBar { tab in
                guard tab != .habitat else { return }
                noticeMessage = "다른 탭은 이 화면 미리보기에서 열리지 않아요."
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    guard value.startLocation.x <= 18,
                          value.translation.width >= 90,
                          abs(value.translation.height) <= 50 else { return }
                    onBack()
                }
        )
        .accessibilityAction(.escape, onBack)
        .alert("미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private var completionHero: some View {
        VStack(spacing: 14) {
            HStack(spacing: -10) {
                ForEach(["욱", "레", "하", "치"], id: \.self) { FigmaPetAvatar(initial: $0) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("완료한 개체 예시: 욱, 레, 하, 치")
            .accessibilityIdentifier("todayTasks.avatarGroup")

            Text("오늘은 다 챙겼어요")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .tracking(-0.3)
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 22)
                .accessibilityIdentifier("todayTasks.allDone")

            Text("휴면 중인 토토는 목록에서 빠졌어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 14)
                .accessibilityIdentifier("todayTasks.dormantNotice")
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private func completedRow(_ task: TodayTaskPreview) -> some View {
        HStack(spacing: 12) {
            FigmaPetAvatar(initial: task.initial)
            FigmaRowText(
                title: task.name,
                detail: task.detail,
                titleIdentifier: "todayTasks.row.\(task.id).name",
                detailIdentifier: "todayTasks.row.\(task.id).detail"
            )
            Image("today_tasks_done")
                .resizable()
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .opacity(0.6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.row.\(task.id)")
    }
}

private struct TodayTaskPreview: Identifiable {
    let id: String
    let initial: String
    let name: String
    let detail: String

    static let samples = [
        TodayTaskPreview(id: "wook", initial: "욱", name: "욱이", detail: "급여 · 귀뚜라미 5마리"),
        TodayTaskPreview(id: "leo", initial: "레", name: "레오", detail: "급여 · 귀뚜라미 4마리"),
        TodayTaskPreview(id: "haru", initial: "하", name: "하루", detail: "칼슘 더스팅"),
        TodayTaskPreview(id: "chito", initial: "치", name: "치토", detail: "UVB 램프 점검")
    ]
}
