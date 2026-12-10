import SwiftUI

struct ScheduleInventoryView: View {
    var onBack: () -> Void

    @State private var selectedTab: ScheduleInventoryTab = .recurring
    @State private var isShowingAddNotice = false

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
        .alert("추가 안내", isPresented: $isShowingAddNotice) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("일정 추가 기능은 아직 연결되지 않았어요.")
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
                isShowingAddNotice = true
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
