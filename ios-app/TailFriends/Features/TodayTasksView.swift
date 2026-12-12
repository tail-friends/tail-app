import SwiftUI

struct TodayTasksView: View {
    let onMultiSelect: () -> Void
    let onHealthWarning: () -> Void
    let onCompleted: () -> Void
    let onTabSelected: (MainTab) -> Void

    @State private var completedSchedules: Set<TodaySchedule.ID> = [.calcium]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                TodayTasksHomePalette.canvas
                    .ignoresSafeArea()

                Image("today_tasks_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .blur(radius: 24)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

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
                    .padding(.top, 11)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    tabBar
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                        .padding(.bottom, 6)
                        .background {
                            LinearGradient(
                                colors: [TodayTasksHomePalette.canvas.opacity(0), TodayTasksHomePalette.canvas.opacity(0.94)],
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
                    .foregroundStyle(TodayTasksHomePalette.tertiary)
                    .accessibilityIdentifier("todayTasks.date")

                Text("오늘 할 일")
                    .offset(y: 3)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(TodayTasksHomePalette.ink)
                    .accessibilityIdentifier("todayTasks.title")
            }

            Spacer(minLength: 8)

            Button(action: onMultiSelect) {
                Text("여러 개 선택")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(TodayTasksHomePalette.secondary)
                    .padding(.horizontal, 14)
                    .frame(height: 32)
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
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .frame(minWidth: 44, minHeight: 44)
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
                        Text(title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .foregroundStyle(TodayTasksHomePalette.secondary)
                            .contentShape(Rectangle())
                            .accessibilityIdentifier("todayTasks.section.\(title)")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(actionIdentifier ?? "todayTasks.section.\(title)")
                } else {
                    Text(title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(TodayTasksHomePalette.secondary)
                        .accessibilityIdentifier("todayTasks.section.\(title)")
                }

                Spacer()

                Text(count)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(TodayTasksHomePalette.tertiary)
                    .accessibilityIdentifier("todayTasks.sectionCount.\(title)")
            }
            .padding(.top, 4)
            .frame(height: 23)

            content()
        }
    }

    private func taskCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        taskCardContent(content: content)
    }

    private func taskCardContent<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.horizontal, 16)
            .padding(.vertical, 2)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(LinearGradient(
                                colors: [.white.opacity(0.78), .white.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            }
            .shadow(color: Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08), radius: 16, x: 0, y: 12)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(TodayTasksHomePalette.separator)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func taskRow(_ task: TodayTaskSample, status: TodayTaskStatus? = nil, isComplete: Bool = false) -> some View {
        HStack(spacing: 12) {
            Text(task.initial)
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(isComplete ? TodayTasksHomePalette.tertiary : .white)
                .frame(width: 36, height: 36)
                .background(isComplete ? Color.white.opacity(0.86) : TodayTasksHomePalette.forest, in: Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(TodayTasksHomePalette.ink)
                    .accessibilityIdentifier("todayTasks.row.\(task.id).name")

                Text(task.detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(TodayTasksHomePalette.tertiary)
                    .accessibilityIdentifier("todayTasks.row.\(task.id).detail")
            }

            Spacer(minLength: 8)

            if isComplete {
                Image("today_tasks_done")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            } else if let status {
                Text(status.title)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(status.foreground)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(status.background, in: Capsule())
                    .accessibilityIdentifier("todayTasks.row.\(task.id).status")
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 64)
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
                Text(schedule.initial)
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(TodayTasksHomePalette.forest, in: Circle())
                    .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(schedule.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(TodayTasksHomePalette.ink)

                    Text(schedule.detail)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(TodayTasksHomePalette.tertiary)
                }

                Spacer(minLength: 8)

                Image(isCompleted ? "today_tasks_done" : "batch_record_selection_unselected")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 64)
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
            .foregroundStyle(selected ? TodayTasksHomePalette.ink : TodayTasksHomePalette.tertiary)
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

    var foreground: Color {
        switch self {
        case .overdue, .warning: Color(red: 178 / 255.0, green: 59 / 255.0, blue: 48 / 255.0)
        case .due: Color(red: 150 / 255.0, green: 87 / 255.0, blue: 12 / 255.0)
        }
    }

    var background: Color {
        switch self {
        case .overdue, .warning: Color(red: 251 / 255.0, green: 227 / 255.0, blue: 223 / 255.0)
        case .due: Color(red: 251 / 255.0, green: 235 / 255.0, blue: 211 / 255.0)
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

private enum TodayTasksHomePalette {
    static let canvas = Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let tertiary = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let forest = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let separator = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
}
