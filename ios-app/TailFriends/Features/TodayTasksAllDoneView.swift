import SwiftUI

struct TodayTasksAllDoneView: View {
    private let onBack: () -> Void
    @State private var noticeMessage: String?

    init(onBack: @escaping () -> Void = {}) {
        self.onBack = onBack
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                TodayTasksPalette.canvas
                    .ignoresSafeArea()

                Image("today_tasks_all_done_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VStack(spacing: 0) {
                    header
                    completionHero
                        .padding(.top, 16)
                    completedHeading
                        .padding(.top, 16)
                    completedList
                        .padding(.top, 16)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 24)
                .padding(.top, 11)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                previewTabBar
                    .padding(.horizontal, 24)
                    .offset(y: geometry.safeAreaInsets.bottom - 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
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

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("10월 20일 화요일")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(TodayTasksPalette.tertiary)
                    .accessibilityIdentifier("todayTasks.date")

                Text("오늘 할 일")
                    .offset(y: 3)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(TodayTasksPalette.ink)
                    .accessibilityIdentifier("todayTasks.title")
            }

            Spacer(minLength: 8)

            Button {
                noticeMessage = "여러 개 선택은 화면 미리보기용 버튼이며 아직 연결되지 않았어요."
            } label: {
                Text("여러 개 선택")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(TodayTasksPalette.secondary)
                    .padding(.horizontal, 14)
                    .frame(height: 32)
                    .background {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Capsule().fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.94), .white.opacity(0.64)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            }
                    }
                    .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .frame(minWidth: 44, minHeight: 44)
            .accessibilityLabel("여러 개 선택, 미리보기")
            .accessibilityIdentifier("todayTasks.multiSelect")
        }
        .frame(height: 33)
    }

    private var completionHero: some View {
        VStack(spacing: 14) {
            HStack(spacing: -10) {
                ForEach(["욱", "레", "하", "치"], id: \.self) { initial in
                    Text(initial)
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(TodayTasksPalette.forest, in: Circle())
                        .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                        .accessibilityHidden(true)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("완료한 개체 예시: 욱, 레, 하, 치")
            .accessibilityIdentifier("todayTasks.avatarGroup")

            Text("오늘은 다 챙겼어요")
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .foregroundStyle(TodayTasksPalette.ink)
                .accessibilityIdentifier("todayTasks.allDone")

            Text("휴면 중인 토토는 목록에서 빠졌어요")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(TodayTasksPalette.tertiary)
                .accessibilityIdentifier("todayTasks.dormantNotice")
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
        .frame(height: 160, alignment: .top)
    }

    private var completedHeading: some View {
        HStack(alignment: .center) {
            Text("완료")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .foregroundStyle(TodayTasksPalette.secondary)

            Spacer()

            Text("4")
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(TodayTasksPalette.tertiary)
                .accessibilityIdentifier("todayTasks.completedCount")
        }
        .padding(.top, 4)
        .frame(height: 23)
    }

    private var completedList: some View {
        VStack(spacing: 0) {
            ForEach(Array(TodayTaskPreview.samples.enumerated()), id: \.element.id) { index, task in
                completedRow(task)
                if index < TodayTaskPreview.samples.count - 1 {
                    Rectangle()
                        .fill(TodayTasksPalette.separator)
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
        .frame(height: 265)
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
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .shadow(color: Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.completedList")
    }

    private func completedRow(_ task: TodayTaskPreview) -> some View {
        HStack(spacing: 12) {
            Text(task.initial)
                .font(.custom("Jua", size: 10, relativeTo: .caption))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(TodayTasksPalette.forest, in: Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 1))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.name)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(TodayTasksPalette.ink)
                    .accessibilityIdentifier("todayTasks.row.\(task.id).name")

                Text(task.detail)
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(TodayTasksPalette.tertiary)
                    .accessibilityIdentifier("todayTasks.row.\(task.id).detail")
            }

            Spacer(minLength: 8)

            Image("today_tasks_done")
                .resizable()
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 64)
        .opacity(0.6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.row.\(task.id)")
    }

    private var previewTabBar: some View {
        HStack(spacing: 8) {
            tab(title: "사육장", icon: "icon/home", isSelected: true)
            tab(title: "기록", icon: "icon/record")
            tab(title: "내 아이들", icon: "icon/egg")
            tab(title: "마이", icon: "icon/user")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .frame(maxWidth: 342)
        .frame(height: 54)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().fill(
                        LinearGradient(
                            colors: [.white.opacity(0.94), .white.opacity(0.64)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
        }
        .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
        .shadow(color: Color(red: 61 / 255.0, green: 51 / 255.0, blue: 41 / 255.0).opacity(0.08), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todayTasks.bottomNavigation")
    }

    private func tab(title: String, icon: String, isSelected: Bool = false) -> some View {
        Button {
            guard !isSelected else { return }
            noticeMessage = "다른 탭은 이 화면 미리보기에서 열리지 않아요."
        } label: {
            VStack(spacing: 0) {
                Image(icon)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .accessibilityHidden(true)

                Text(title)
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? TodayTasksPalette.ink : TodayTasksPalette.tertiary)
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .background {
                if isSelected {
                    Capsule()
                        .fill(.white.opacity(0.92))
                        .shadow(color: .black.opacity(0.2), radius: 3, x: 1, y: 2)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .frame(minWidth: 44, minHeight: 44)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("todayTasks.tab.\(title)")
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

private enum TodayTasksPalette {
    static let canvas = Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0)
    static let ink = Color(red: 43 / 255.0, green: 42 / 255.0, blue: 38 / 255.0)
    static let secondary = Color(red: 107 / 255.0, green: 103 / 255.0, blue: 94 / 255.0)
    static let tertiary = Color(red: 115 / 255.0, green: 110 / 255.0, blue: 101 / 255.0)
    static let forest = Color(red: 47 / 255.0, green: 107 / 255.0, blue: 87 / 255.0)
    static let separator = Color(red: 230 / 255.0, green: 225 / 255.0, blue: 214 / 255.0)
}
