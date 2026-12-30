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
            Image("schedule_inventory_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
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
    private let ink = ScheduleInventoryPalette.ink
    private let secondary = ScheduleInventoryPalette.secondary
    private let green = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)

    private enum Recurrence: String, CaseIterable {
        case interval = "n일마다"
        case weekdays = "요일 지정"
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image("schedule_inventory_background")
                    .resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped().ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            header
                            nameField
                            recurrenceField
                            petField
                            optionsCard
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 4)
                        .padding(.bottom, 20)
                    }
                    Button(action: save) {
                        Text("저장")
                            .font(.custom("Jua", size: 14, relativeTo: .body))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(green, in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.15), lineWidth: 1))
                            .shadow(color: ink.opacity(0.18), radius: 6, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("scheduleAdd.save")
                    .padding(.horizontal, 24)
                    .padding(.bottom, max(geometry.safeAreaInsets.bottom, 34))
                }
            }
        }
        .preferredColorScheme(.light)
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

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("growth_album_back").resizable().frame(width: 16, height: 16)
                    .frame(width: 36, height: 36).background(glass(radius: 18))
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
                    .frame(width: 44, height: 44, alignment: .leading)
            }
            .buttonStyle(.plain).accessibilityLabel("뒤로가기")
            .accessibilityIdentifier("scheduleAdd.back")
            Spacer()
            Text("반복 일정 추가")
                .font(.custom("Jua", size: 14, relativeTo: .subheadline)).foregroundStyle(ink)
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .frame(height: 44)
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("일정 이름")
            TextField("일정 이름", text: $name)
                .font(.custom("Jua", size: 13, relativeTo: .body)).foregroundStyle(ink)
                .padding(.horizontal, 16).frame(height: 46)
                .background(glass(radius: 14)).overlay(RoundedRectangle(cornerRadius: 14).stroke(.white, lineWidth: 1))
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
                            .foregroundStyle(recurrence == option ? .white : secondary)
                            .frame(maxWidth: .infinity).frame(height: 35)
                            .background {
                                if recurrence == option { Capsule().fill(green).shadow(color: ink.opacity(0.1), radius: 4, x: 0, y: 2) }
                            }
                    }.buttonStyle(.plain)
                    .accessibilityIdentifier("scheduleAdd.recurrence.\(option.rawValue)")
                }
            }
            .padding(3).background(glass(radius: 22)).overlay(Capsule().stroke(.white, lineWidth: 1))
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
                                .background(selected ? green : Color.clear, in: RoundedRectangle(cornerRadius: 20))
                                .background { if !selected { glass(radius: 20) } }
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.9), lineWidth: 1))
                        }.buttonStyle(.plain)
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
                .padding(10).background(glass(radius: 14))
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
                        Text(pet).font(.custom("Jua", size: 12, relativeTo: .caption))
                            .foregroundStyle(selected ? .white : secondary)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(selected ? green : Color.clear, in: Capsule())
                            .background { if !selected { glass(radius: 999) } }
                            .overlay(Capsule().stroke(.white, lineWidth: 1))
                    }.buttonStyle(.plain)
                        .accessibilityIdentifier("scheduleAdd.pet.\(pet)")
                }
            }
            Text(selectedPets.isEmpty ? "모든 개체 공통 일정이에요" : "고르지 않으면 모든 개체 공통 일정이 돼요")
                .font(.custom("Jua", size: 11, relativeTo: .caption)).foregroundStyle(secondary)
        }
    }

    private var optionsCard: some View {
        VStack(spacing: 0) {
            Button { isChoosingTime = true } label: {
                HStack {
                    Text("알림 시간").foregroundStyle(ink)
                    Spacer()
                    Text(notificationTime.formatted(date: .omitted, time: .shortened)).foregroundStyle(secondary)
                }.font(.custom("Jua", size: 13, relativeTo: .body)).padding(.vertical, 14)
            }.buttonStyle(.plain).accessibilityIdentifier("scheduleAdd.notificationTime")
            Rectangle().fill(ScheduleInventoryPalette.border).frame(height: 1)
            Button { isChoosingEndDate = true } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("종료일").foregroundStyle(ink)
                        Text("지나면 자동으로 끝나요").font(.custom("Jua", size: 11, relativeTo: .caption)).foregroundStyle(secondary)
                    }
                    Spacer()
                    Text(endDate?.formatted(date: .numeric, time: .omitted) ?? "없음").foregroundStyle(secondary)
                }.font(.custom("Jua", size: 13, relativeTo: .body)).padding(.vertical, 14)
            }.buttonStyle(.plain).accessibilityIdentifier("scheduleAdd.endDate")
        }
        .padding(.horizontal, 16).padding(.vertical, 4)
        .background(glass(radius: 22)).overlay(RoundedRectangle(cornerRadius: 22).stroke(.white, lineWidth: 1))
        .shadow(color: ink.opacity(0.08), radius: 12, x: 0, y: 8)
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
    }

    private func glass(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous).fill(.ultraThinMaterial)
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(LinearGradient(colors: [.white.opacity(0.94), .white.opacity(0.64)], startPoint: .topLeading, endPoint: .bottomTrailing)))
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
