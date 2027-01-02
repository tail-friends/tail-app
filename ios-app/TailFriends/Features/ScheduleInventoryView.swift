import SwiftUI

struct ScheduleInventoryView: View {
    var onBack: () -> Void

    @State private var selectedTab: ScheduleInventoryTab = .recurring
    @State private var isShowingScheduleAdd = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                    .padding(.bottom, 18)

                ScheduleInventorySegmentedControl(selection: $selectedTab)
                    .padding(.bottom, 18)

                ScheduleInventoryListCard(rows: ScheduleInventoryExamples.schedules, sectionID: "schedules")

                Text("먹이 재고")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .foregroundStyle(ScheduleInventoryPalette.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 18)
                    .padding(.bottom, 16)
                    .accessibilityIdentifier("scheduleInventory.inventory.title")

                ScheduleInventoryListCard(rows: ScheduleInventoryExamples.inventory, sectionID: "inventory")
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .background {
            FigmaBackground()
                .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .fullScreenCover(isPresented: $isShowingScheduleAdd) {
            ScheduleAddView(onBack: { isShowingScheduleAdd = false }, onSave: { isShowingScheduleAdd = false })
        }
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("growth_album_back")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background(glassPill(radius: 18))
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("scheduleInventory.back")

            Spacer(minLength: 0)

            Button {
                isShowingScheduleAdd = true
            } label: {
                Text("추가")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(ScheduleInventoryPalette.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(glassPill(radius: 20))
                    .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 1))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("scheduleInventory.add")
        }
        .frame(height: 44)
        .overlay {
            Text("일정 · 재고")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline))
                .foregroundStyle(ScheduleInventoryPalette.ink)
                .accessibilityIdentifier("scheduleInventory.title")
                .allowsHitTesting(false)
        }
    }

    private func glassPill(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(LinearGradient(
                        colors: [.white.opacity(0.94), .white.opacity(0.64)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
            }
    }
}

private struct ScheduleAddView: View {
    var onBack: () -> Void
    var onSave: () -> Void

    @State private var name = "칼슘 더스팅"
    @State private var recurrence: Recurrence = .weekdays
    @State private var selectedWeekdays: Set<Int> = [0, 3]
    @State private var selectedPets: Set<String> = ["욱이", "하루"]
    @State private var notificationTime = Calendar.current.date(from: DateComponents(hour: 20)) ?? .now
    @State private var endDate: Date?
    @State private var isChoosingTime = false
    @State private var isChoosingEndDate = false
    @State private var hasAttemptedSave = false
    @FocusState private var isNameFocused: Bool

    private let weekdays = ["월", "화", "수", "목", "금", "토", "일"]
    private let pets = ["욱이", "하루", "레오", "치토"]
    private let ink = CreatureDetailStyle.ink
    private let secondary = CreatureDetailStyle.secondary
    private let green = CreatureDetailStyle.green

    private enum Recurrence: String, CaseIterable {
        case interval = "n일마다"
        case weekdays = "요일 지정"
    }

    var body: some View {
        FigmaScreen(title: "반복 일정 추가", idPrefix: "scheduleAdd", onBack: onBack) {
            EmptyView()
        } content: {
            nameField
            recurrenceField
            petField
            optionsCard
        } bottom: {
            FigmaPrimaryButton(title: "저장", identifier: "scheduleAdd.save", height: 50, action: save)
        }
        .sheet(isPresented: $isChoosingTime) {
            timePicker
                .presentationDetents([.height(300)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isChoosingEndDate) {
            endDatePicker
                .presentationDetents([.height(360)])
                .presentationDragIndicator(.visible)
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("일정 이름")
            TextField("일정 이름", text: $name)
                .font(.custom("Jua", size: 13, relativeTo: .body)).foregroundStyle(ink)
                .padding(.horizontal, 17).frame(minHeight: 48)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 14), from: 0.94, to: 0.64)
                .focused($isNameFocused).submitLabel(.done)
                .accessibilityIdentifier("scheduleAdd.name")
            if hasAttemptedSave && name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("일정 이름을 입력해 주세요")
                    .font(.custom("Jua", size: 11, relativeTo: .caption)).foregroundStyle(.red)
            }
        }
    }

    private var recurrenceField: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("반복")
            HStack(spacing: 0) {
                ForEach(Recurrence.allCases, id: \.self) { option in
                    Button { recurrence = option } label: {
                        Text(option.rawValue)
                            .font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(recurrence == option ? .white : CreatureDetailStyle.tertiary)
                            .frame(maxWidth: .infinity, minHeight: 37)
                            .background {
                                if recurrence == option { Color.clear.figmaSelectedSurface(in: Capsule(), fill: green) }
                            }
                            .contentShape(Rectangle().inset(by: -4))
                    }.buttonStyle(.plain)
                    .accessibilityAddTraits(recurrence == option ? .isSelected : [])
                    .accessibilityIdentifier("scheduleAdd.recurrence.\(option.rawValue)")
                }
            }
            .padding(4)
            .figmaGlass(in: Capsule())
            if recurrence == .weekdays {
                HStack(spacing: 6) {
                    ForEach(weekdays.indices, id: \.self) { index in
                        let selected = selectedWeekdays.contains(index)
                        Button {
                            if selected { selectedWeekdays.remove(index) } else { selectedWeekdays.insert(index) }
                        } label: {
                            Text(weekdays[index]).font(.custom("Jua", size: 12, relativeTo: .caption))
                                .foregroundStyle(selected ? .white : secondary)
                                .frame(width: 40, height: 40)
                                .figmaAccentSurface(in: Circle(), isSelected: selected)
                                .contentShape(Rectangle().inset(by: -3))
                        }.buttonStyle(.plain)
                            .accessibilityAddTraits(selected ? .isSelected : [])
                            .accessibilityIdentifier("scheduleAdd.weekday.\(index)")
                    }
                }
            } else {
                HStack(spacing: 8) {
                    Text("매")
                    Stepper("\(intervalDays)일마다", value: $intervalDays, in: 1...365)
                        .labelsHidden()
                    Text("\(intervalDays)일마다")
                }
                .font(.custom("Jua", size: 12, relativeTo: .caption)).foregroundStyle(secondary)
                .padding(10).figmaGlass(in: RoundedRectangle(cornerRadius: 14), from: 0.94, to: 0.64)
            }
        }
    }

    @State private var intervalDays = 4

    private var petField: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("대상 개체")
            HStack(spacing: 8) {
                ForEach(pets, id: \.self) { pet in
                    let selected = selectedPets.contains(pet)
                    Button {
                        if selected { selectedPets.remove(pet) } else { selectedPets.insert(pet) }
                    } label: {
                        FigmaAccentPill(title: pet, isSelected: selected)
                    }.buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                        .accessibilityIdentifier("scheduleAdd.pet.\(pet)")
                }
            }
            Text(selectedPets.isEmpty ? "모든 개체 공통 일정이에요" : "고르지 않으면 모든 개체 공통 일정이 돼요")
                .font(.custom("Jua", size: 11, relativeTo: .caption)).foregroundStyle(CreatureDetailStyle.tertiary)
                .frame(minHeight: 16)
        }
    }

    private var optionsCard: some View {
        VStack(spacing: 0) {
            Button { isChoosingTime = true } label: {
                optionRow(
                    title: "알림 시간",
                    value: notificationTime.formatted(
                        .dateTime.hour(.defaultDigits(amPM: .abbreviated)).minute(.twoDigits)
                            .locale(Locale(identifier: "ko_KR"))
                    )
                )
            }.buttonStyle(.plain).accessibilityIdentifier("scheduleAdd.notificationTime")
            CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
            Button { isChoosingEndDate = true } label: {
                optionRow(
                    title: "종료일",
                    subtitle: "지나면 자동으로 끝나요",
                    value: endDate?.formatted(
                        .verbatim(
                            "\(year: .defaultDigits).\(month: .twoDigits).\(day: .twoDigits)",
                            timeZone: .current, calendar: Calendar(identifier: .gregorian)
                        )
                    ) ?? "없음"
                )
            }.buttonStyle(.plain).accessibilityIdentifier("scheduleAdd.endDate")
        }
        .padding(.horizontal, 17).padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
    }

    private func optionRow(title: String, subtitle: String? = nil, value: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).foregroundStyle(ink).frame(minHeight: 18)
                if let subtitle {
                    Text(subtitle)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .frame(minHeight: 16)
                }
            }
            Spacer()
            Text(value).foregroundStyle(secondary)
        }
        .font(.custom("Jua", size: 13, relativeTo: .body))
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private var timePicker: some View {
        VStack(spacing: 16) {
            Text("알림 시간").font(.custom("Jua", size: 16)).foregroundStyle(ink)
            DatePicker("알림 시간", selection: $notificationTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel).labelsHidden()
            Button("완료") { isChoosingTime = false }.font(.custom("Jua", size: 15)).foregroundStyle(green)
        }.padding()
    }

    private var endDatePicker: some View {
        VStack(spacing: 12) {
            HStack {
                Button("없음") { endDate = nil; isChoosingEndDate = false }
                Spacer()
                Text("종료일").font(.custom("Jua", size: 16)).foregroundStyle(ink)
                Spacer()
                Button("완료") { isChoosingEndDate = false }
            }.font(.custom("Jua", size: 14)).foregroundStyle(green)
            DatePicker("종료일", selection: Binding(get: { endDate ?? .now }, set: { endDate = $0 }), in: Date.now..., displayedComponents: .date)
                .datePickerStyle(.graphical).labelsHidden()
        }.padding()
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.custom("Jua", size: 12, relativeTo: .caption)).foregroundStyle(secondary)
            .frame(minHeight: 17)
    }

    private func save() {
        isNameFocused = false
        hasAttemptedSave = true
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        onSave()
    }
}

struct ScheduleInventoryPreviewHost: View {
    @State private var isShowingScheduleInventory = true

    var body: some View {
        Group {
            if isShowingScheduleInventory {
                ScheduleInventoryView(onBack: { isShowingScheduleInventory = false })
            } else {
                VStack(spacing: 12) {
                    Text("14 · 일정 · 재고")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(ScheduleInventoryPalette.ink)

                    Text("일정과 수량은 Figma 예시예요. 일정 추가, 알림, 재고 차감은 아직 연결되지 않았어요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(ScheduleInventoryPalette.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("scheduleInventory.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScheduleInventory = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("scheduleInventory.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255, green: 247 / 255, blue: 240 / 255))
            }
        }
        .preferredColorScheme(.light)
    }
}

#Preview {
    ScheduleInventoryView(onBack: {})
}
