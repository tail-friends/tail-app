import SwiftUI

struct FeedingCycleSettingsView: View {
    let onClose: () -> Void
    let onSave: () -> Void
    let isTimePickerPresented: Bool
    let onReminderTimeTap: () -> Void
    @Binding var reminderTime: Date

    @State private var cycleDays = 4
    private let ink = Color(cycleSettingsHex: 0x2B2A26)
    private let muted = Color(cycleSettingsHex: 0xB8B3AA)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.16).ignoresSafeArea().accessibilityHidden(true)

            VStack(spacing: 0) {
                Capsule().fill(Color(cycleSettingsHex: 0xE6E1D6)).frame(width: 32, height: 4).padding(.top, 12)
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("급여 주기").font(.custom("Jua", size: 14, relativeTo: .headline)).foregroundStyle(ink)
                            .accessibilityIdentifier("cycleSettings.title")
                        Text("주기에 맞춰 급여 알림을 보내드려요")
                            .font(.custom("Jua", size: 11, relativeTo: .caption)).foregroundStyle(Color(cycleSettingsHex: 0x736E65))
                    }
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(ink)
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("닫기").accessibilityIdentifier("cycleSettings.close")
                }
                .padding(.horizontal, 24).padding(.top, 10)

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(1...21, id: \.self) { day in
                                Button {
                                    cycleDays = day
                                    withAnimation(.easeOut(duration: 0.2)) { proxy.scrollTo(day, anchor: .center) }
                                } label: {
                                    Text("\(day)일마다")
                                        .font(.custom("Jua", size: 13, relativeTo: .body))
                                        .foregroundStyle(cycleDays == day ? ink : muted)
                                        .frame(maxWidth: .infinity, minHeight: 38)
                                        .background {
                                            if cycleDays == day {
                                                Capsule().fill(.white.opacity(0.96))
                                                    .overlay(Capsule().stroke(Color(cycleSettingsHex: 0xE6E1D6), lineWidth: 1))
                                                    .shadow(color: ink.opacity(0.08), radius: 6, y: 3)
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                                .accessibilityValue(cycleDays == day ? "선택됨" : "선택 안 됨")
                                .accessibilityIdentifier("cycleSettings.day.\(day)")
                                .id(day)
                            }
                        }
                        .padding(.horizontal, 24).padding(.top, 8)
                    }
                    .frame(maxHeight: 290)
                    .onAppear { proxy.scrollTo(cycleDays, anchor: .center) }
                }

                VStack(spacing: 0) {
                    Button(action: onReminderTimeTap) {
                        HStack {
                            Text("알림 시간").foregroundStyle(Color(cycleSettingsHex: 0x6B675E))
                            Spacer()
                            Text(reminderTimeLabel).foregroundStyle(ink)
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color(cycleSettingsHex: 0x736E65))
                        }
                        .font(.custom("Jua", size: 12, relativeTo: .caption))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
                    .accessibilityValue(isTimePickerPresented ? "시간 선택 열림" : "시간 선택 닫힘")
                    .accessibilityIdentifier("cycleSettings.reminderTime")

                    Rectangle().fill(Color(cycleSettingsHex: 0xE6E1D6)).frame(height: 1)
                    HStack {
                        Text("다음 급여").foregroundStyle(Color(cycleSettingsHex: 0x6B675E))
                        Spacer()
                        Text(nextFeedingLabel).foregroundStyle(ink).accessibilityIdentifier("cycleSettings.nextFeeding")
                    }.font(.custom("Jua", size: 12, relativeTo: .caption)).frame(minHeight: 48)
                }
                .padding(.horizontal, 42).padding(.top, 4)

                Button(action: onSave) {
                    Text("저장").font(.custom("Jua", size: 14, relativeTo: .body)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 50).background(Color(cycleSettingsHex: 0x2F6B57), in: Capsule())
                }.buttonStyle(.plain).accessibilityIdentifier("cycleSettings.save")
                    .padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 34)
            }
            .frame(maxWidth: 390).background(.regularMaterial, in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(edges: .bottom)

        }
        .preferredColorScheme(.light)
    }

    private var nextFeedingLabel: String {
        let base = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 10, day: 20)) ?? .now
        let date = Calendar(identifier: .gregorian).date(byAdding: .day, value: cycleDays, to: base) ?? base
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "ko_KR"); formatter.calendar = Calendar(identifier: .gregorian); formatter.dateFormat = "M월 d일 (E)"
        return formatter.string(from: date)
    }

    private var reminderTimeLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: reminderTime)
    }
}

private extension Color {
    init(cycleSettingsHex hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xff) / 255, green: Double((hex >> 8) & 0xff) / 255, blue: Double(hex & 0xff) / 255)
    }
}
