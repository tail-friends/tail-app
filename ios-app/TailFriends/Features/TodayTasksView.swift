import SwiftUI

struct TodayTasksView: View {
    let onMultiSelect: () -> Void
    let onHealthWarning: () -> Void
    let onCompleted: () -> Void
    let onTabSelected: (MainTab) -> Void

    @State private var completedSchedules: Set<TodaySchedule.ID> = []

    var body: some View {
        TodayTasksScaffold(idPrefix: "todayTasks", warmY: 570) {
            Button(action: onMultiSelect) {
                CreatureDetailPill(title: "여러 개 선택", color: CreatureDetailStyle.secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("여러 개 선택")
            .accessibilityIdentifier("todayTasks.multiSelect")
        } content: {
            TodayTasksSection(title: "지난 급여", count: "1") {
                TodayTasksCard {
                    taskRow(.leo, status: .overdue)
                }
            }

            TodayTasksSection(title: "오늘 급여", count: "2") {
                TodayTasksCard {
                    VStack(spacing: 0) {
                        taskRow(.wook, status: .due)
                        TodayTasksDivider()
                        taskRow(.haru, status: .due)
                    }
                }
            }

            TodayTasksSection(title: "오늘 일정", count: "2") {
                TodayTasksCard {
                    VStack(spacing: 0) {
                        scheduleRow(.calcium)
                        TodayTasksDivider()
                        scheduleRow(.uvb)
                    }
                }
            }

            TodayTasksSection(
                title: "건강 경고",
                count: "1",
                action: onHealthWarning,
                actionIdentifier: "todayTasks.healthWarning"
            ) {
                TodayTasksCard {
                    taskRow(.chito, status: .warning)
                }
            }

            TodayTasksSection(
                title: "완료",
                count: "1",
                action: onCompleted,
                actionIdentifier: "todayTasks.completed"
            ) {
                TodayTasksCard {
                    taskRow(.sera, isComplete: true)
                }
            }
        } bar: {
            TodayTasksTabBar(onSelect: onTabSelected)
        }
    }

    private func taskRow(_ task: TodayTaskSample, status: TodayTaskStatus? = nil, isComplete: Bool = false) -> some View {
        HStack(spacing: 12) {
            FigmaPetAvatar(initial: task.initial, isPlain: isComplete)
            FigmaRowText(
                title: task.name,
                detail: task.detail,
                titleIdentifier: "todayTasks.row.\(task.id).name",
                detailIdentifier: "todayTasks.row.\(task.id).detail"
            )

            if isComplete {
                Image("today_tasks_done")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            } else if let status {
                FigmaStatusBadge(title: status.title, tone: status.tone)
                    .accessibilityIdentifier("todayTasks.row.\(task.id).status")
            }
        }
        .padding(.vertical, 14)
        .opacity(isComplete ? 0.55 : 1)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.row.\(task.id)")
    }

    private func scheduleRow(_ schedule: TodaySchedule) -> some View {
        let isCompleted = completedSchedules.contains(schedule.id)

        return Button {
            if isCompleted {
                completedSchedules.remove(schedule.id)
            } else {
                completedSchedules.insert(schedule.id)
            }
        } label: {
            HStack(spacing: 12) {
                FigmaPetAvatar(initial: schedule.initial)
                FigmaRowText(title: schedule.title, detail: schedule.detail)

                Image(isCompleted ? "today_tasks_done" : "batch_record_selection_unselected")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(schedule.title), \(schedule.detail)")
        .accessibilityValue(isCompleted ? "완료" : "미완료")
        .accessibilityAddTraits(isCompleted ? .isSelected : [])
        .accessibilityIdentifier("todayTasks.schedule.\(schedule.id.rawValue)")
    }
}

/// 오늘 할 일(10), 다 챙김(10-1), 일괄 선택(10-2)이 함께 쓰는 Figma 화면 틀.
struct TodayTasksScaffold<Trailing: View, Content: View, Bar: View>: View {
    let idPrefix: String
    var warmY: CGFloat = 500
    @ViewBuilder let trailing: () -> Trailing
    @ViewBuilder let content: () -> Content
    @ViewBuilder let bar: () -> Bar

    private let canvas = Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255)

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    content()
                }
                .padding(.horizontal, 24)
                // Figma에서 머리글은 화면 위에서 62pt 아래에 있다.
                .padding(.top, max(3, 62 - geometry.safeAreaInsets.top))
                .padding(.bottom, 24)
                .frame(maxWidth: 390)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                bar()
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 6)
                    // Figma의 아래 막대는 화면 아래에서 24pt 위에 있다.
                    .padding(.bottom, 24 - geometry.safeAreaInsets.bottom)
                    .frame(maxWidth: .infinity)
                    .background {
                        LinearGradient(
                            colors: [canvas.opacity(0), canvas.opacity(0.94)], startPoint: .top, endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    }
            }
        }
        .background { FigmaBackground(warmY: warmY).ignoresSafeArea() }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("\(idPrefix).date")

                Text("오늘 할 일")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(idPrefix).title")
            }

            Spacer(minLength: 8)

            trailing()
        }
        .frame(height: 33)
    }
}

/// 제목과 개수가 달린 할 일 묶음.
struct TodayTasksSection<Content: View>: View {
    let title: String
    let count: String
    var idPrefix = "todayTasks"
    var action: (() -> Void)?
    var actionIdentifier: String?
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                if let action {
                    Button(action: action) {
                        sectionTitle.contentShape(Rectangle().inset(by: -10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(actionIdentifier ?? "\(idPrefix).section.\(title)")
                } else {
                    sectionTitle
                }

                Spacer()

                Text(count)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .padding(.top, 4)
                    .accessibilityIdentifier("\(idPrefix).sectionCount.\(title)")
            }

            content()
        }
    }

    private var sectionTitle: some View {
        FigmaSectionTitle(title: title, identifier: "\(idPrefix).section.\(title)")
    }
}

struct TodayTasksCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0, content: content)
            .padding(.horizontal, 17)
            .padding(.vertical, 3)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }
}

struct TodayTasksDivider: View {
    var body: some View {
        CreatureDetailStyle.line
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

/// 사육장 탭이 선택된 하단 탭 바.
struct TodayTasksTabBar: View {
    let onSelect: (MainTab) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach([MainTab.habitat, .records, .pets, .profile], id: \.self) { tab in
                let isSelected = tab == .habitat

                Button { onSelect(tab) } label: {
                    MainTabLabel(tab: tab, isSelected: isSelected)
                        .contentShape(Capsule().inset(by: -4))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("todayTasks.tab.\(tab.rawValue)")
            }
        }
        .padding(.horizontal, 11)
        .frame(height: 54)
        .figmaGlass(in: Capsule(), from: 0.94, to: 0.64, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.bottomNavigation")
    }
}

private enum TodayTaskStatus {
    case overdue
    case due
    case warning

    var title: String {
        switch self {
        case .overdue: "2일 지남"
        case .due: "오늘 급여"
        case .warning: "확인 필요"
        }
    }

    var tone: FigmaStatusBadge.Tone {
        switch self {
        case .overdue, .warning: .danger
        case .due: .warning
        }
    }
}

private struct TodayTaskSample {
    let id: String
    let initial: String
    let name: String
    let detail: String

    static let leo = TodayTaskSample(id: "leo", initial: "레", name: "레오", detail: "크레스티드 게코 · 귀뚜라미 4마리")
    static let wook = TodayTaskSample(id: "wook", initial: "욱", name: "욱이", detail: "레오파드 게코 · 귀뚜라미 5마리")
    static let haru = TodayTaskSample(id: "haru", initial: "하", name: "하루", detail: "펫테일 게코 · 밀웜 3마리")
    static let chito = TodayTaskSample(id: "chito", initial: "치", name: "치토", detail: "최근 30일 체중 12% 감소")
    static let sera = TodayTaskSample(id: "sera", initial: "세", name: "세라", detail: "급여 · 냉동 마우스 1마리")
}

private struct TodaySchedule: Identifiable {
    enum ID: String, Hashable {
        case calcium
        case uvb
    }

    let id: ID
    let initial: String
    let title: String
    let detail: String

    static let calcium = TodaySchedule(id: .calcium, initial: "욱", title: "칼슘 더스팅", detail: "욱이 · 하루 · 매주 월·목")
    static let uvb = TodaySchedule(id: .uvb, initial: "치", title: "UVB 램프 점검", detail: "치토 · 180일마다")
}
