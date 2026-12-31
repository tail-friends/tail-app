import SwiftUI

struct TodayTasksView: View {
    let onMultiSelect: () -> Void
    let onHealthWarning: () -> Void
    let onCompleted: () -> Void
    let onTabSelected: (MainTab) -> Void

    @State private var completedSchedules: Set<TodaySchedule.ID> = []

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                FigmaBackground(warmY: 570)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header

                        section(title: "지난 급여", count: "1") {
                            taskCard {
                                taskRow(.leo, status: .overdue)
                            }
                        }

                        section(title: "오늘 급여", count: "2") {
                            taskCard {
                                VStack(spacing: 0) {
                                    taskRow(.wook, status: .due)
                                    rowDivider
                                    taskRow(.haru, status: .due)
                                }
                            }
                        }

                        section(title: "오늘 일정", count: "2") {
                            taskCard {
                                VStack(spacing: 0) {
                                    scheduleRow(.calcium)
                                    rowDivider
                                    scheduleRow(.uvb)
                                }
                            }
                        }

                        section(
                            title: "건강 경고",
                            count: "1",
                            action: onHealthWarning,
                            actionIdentifier: "todayTasks.healthWarning"
                        ) {
                            taskCard {
                                taskRow(.chito, status: .warning)
                            }
                        }

                        section(
                            title: "완료",
                            count: "1",
                            action: onCompleted,
                            actionIdentifier: "todayTasks.completed"
                        ) {
                            taskCard {
                                taskRow(.sera, isComplete: true)
                            }
                        }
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
                    tabBar
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                        // Figma의 탭 바는 화면 아래에서 24pt 위에 있다.
                        .padding(.bottom, 24 - geometry.safeAreaInsets.bottom)
                        .background {
                            LinearGradient(
                                colors: [Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255).opacity(0), Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255).opacity(0.94)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .ignoresSafeArea()
                        }
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .frame(minHeight: 14)
                    .accessibilityIdentifier("todayTasks.date")

                Text("오늘 할 일")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("todayTasks.title")
            }

            Spacer(minLength: 8)

            Button(action: onMultiSelect) {
                CreatureDetailPill(title: "여러 개 선택", color: CreatureDetailStyle.secondary)
                    .contentShape(Rectangle().inset(by: -6))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("여러 개 선택")
            .accessibilityIdentifier("todayTasks.multiSelect")
        }
        .frame(height: 33)
    }

    private func section<Content: View>(
        title: String,
        count: String,
        action: (() -> Void)? = nil,
        actionIdentifier: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 16) {
            HStack(alignment: .center) {
                if let action {
                    Button(action: action) {
                        FigmaSectionTitle(title: title, identifier: "todayTasks.section.\(title)")
                            .contentShape(Rectangle().inset(by: -10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(actionIdentifier ?? "todayTasks.section.\(title)")
                } else {
                    FigmaSectionTitle(title: title, identifier: "todayTasks.section.\(title)")
                }

                Spacer()

                Text(count)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.tertiary)
                    .padding(.top, 4)
                    .accessibilityIdentifier("todayTasks.sectionCount.\(title)")
            }

            content()
        }
    }

    private func taskCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.horizontal, 17)
            .padding(.vertical, 3)
            .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(CreatureDetailStyle.line)
            .frame(height: 1)
            .accessibilityHidden(true)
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

    private var tabBar: some View {
        HStack(spacing: 8) {
            tab(.habitat, selected: true)
            tab(.records)
            tab(.pets)
            tab(.profile)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .frame(maxWidth: 342)
        .frame(height: 54)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().fill(LinearGradient(
                        colors: [.white.opacity(0.94), .white.opacity(0.64)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                }
        }
        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .shadow(color: Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.bottomNavigation")
    }

    private func tab(_ tab: MainTab, selected: Bool = false) -> some View {
        Button {
            onTabSelected(tab)
        } label: {
            VStack(spacing: 0) {
                Image(tab.icon)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .accessibilityHidden(true)

                Text(tab.title)
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(selected ? CreatureDetailStyle.ink : CreatureDetailStyle.tertiary)
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .background {
                if selected {
                    Capsule()
                        .fill(.white.opacity(0.92))
                        .shadow(color: .black.opacity(0.2), radius: 3, x: 1, y: 2)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .frame(minWidth: 44, minHeight: 44)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("todayTasks.tab.\(tab.rawValue)")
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
