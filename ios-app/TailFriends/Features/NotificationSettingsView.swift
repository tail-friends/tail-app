import SwiftUI

struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    private let permissionOffPreviewEnabled: Bool
    @State private var showsPermissionOffPreview: Bool
    @State private var feedingEnabled = true
    @State private var sheddingEnabled = true
    @State private var weightEnabled = false
    @State private var growthNewsEnabled = true
    @State private var eventNewsEnabled = false
    @State private var feedingTime = Calendar.current.date(
        from: DateComponents(hour: 20, minute: 0)
    ) ?? .now
    @State private var quietStart = Calendar.current.date(
        from: DateComponents(hour: 22, minute: 0)
    ) ?? .now
    @State private var quietEnd = Calendar.current.date(
        from: DateComponents(hour: 8, minute: 0)
    ) ?? .now
    @State private var activeTimeSheet: NotificationTimeSheet?

    init(
        startsWithPermissionOffPreview: Bool = false,
        permissionOffPreviewEnabled: Bool = false
    ) {
        self.permissionOffPreviewEnabled = permissionOffPreviewEnabled
        _showsPermissionOffPreview = State(initialValue: startsWithPermissionOffPreview)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                NotificationPalette.background
                    .ignoresSafeArea()

                if showsPermissionOffPreview {
                    permissionOffContent(geometry: geometry)
                } else {
                    normalContent
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.light)
        .sheet(item: $activeTimeSheet) { sheet in
            timePickerSheet(sheet)
                .presentationDetents([.height(sheet == .feeding ? 330 : 620)])
                .presentationDragIndicator(.visible)
        }
    }

    private var normalContent: some View {
        VStack(spacing: 0) {
            navigationHeader
                .padding(.top, 4)
                .padding(.bottom, 34)

            ScrollView(showsIndicators: false) {
                notificationSections(spacing: 24, permissionOff: false)
                    .padding(.bottom, 28)
            }
            .accessibilityIdentifier("notification.scroll")
        }
        .frame(maxWidth: 342)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, 24)
    }

    private func permissionOffContent(geometry: GeometryProxy) -> some View {
        ZStack(alignment: .top) {
            Image("notification_background")
                .resizable()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
                .accessibilityHidden(true)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    permissionOffNavigationHeader
                    permissionBanner
                    notificationSections(spacing: 20, permissionOff: true)
                }
                .frame(maxWidth: 342)
                .padding(.horizontal, 24)
                .padding(.top, 58)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("notificationPermissionOff.scroll")
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .ignoresSafeArea()
    }

    private func notificationSections(spacing: CGFloat, permissionOff: Bool) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            section(title: "돌봄 알림", permissionOff: permissionOff) {
                NotificationCard(permissionOffStyle: permissionOff) {
                    VStack(spacing: 0) {
                        toggleRow(
                            title: "급여 알림",
                            subtitle: "급여 주기에 맞춰 알려드려요",
                            isOn: permissionOffPreviewEnabled ? feedingToggleBinding : $feedingEnabled,
                            identifier: "notification.feeding",
                            isDisabled: permissionOff
                        )
                        divider
                        timeRow(
                            title: "알림 시간",
                            value: permissionOff
                                ? "오후 8:00"
                                : feedingTime.formatted(
                                    .dateTime.hour(.defaultDigits(amPM: .abbreviated)).minute(.twoDigits)
                                ),
                            identifier: "notification.feedingTime",
                            isDisabled: permissionOff
                        ) {
                            activeTimeSheet = .feeding
                        }
                        divider
                        toggleRow(
                            title: "탈피 예정 알림",
                            subtitle: "예상일 3일 전",
                            isOn: $sheddingEnabled,
                            identifier: "notification.shedding",
                            isDisabled: permissionOff
                        )
                        divider
                        toggleRow(
                            title: "체중 측정 알림",
                            subtitle: "매주 화요일",
                            isOn: $weightEnabled,
                            identifier: "notification.weight",
                            isDisabled: permissionOff
                        )
                    }
                }
            }

            section(title: "소식", permissionOff: permissionOff) {
                NotificationCard(permissionOffStyle: permissionOff) {
                    VStack(spacing: 0) {
                        toggleRow(
                            title: "캐릭터 성장 소식",
                            isOn: $growthNewsEnabled,
                            identifier: "notification.growthNews",
                            isDisabled: permissionOff
                        )
                        divider
                        toggleRow(
                            title: "이벤트·혜택",
                            isOn: $eventNewsEnabled,
                            identifier: "notification.events",
                            isDisabled: permissionOff
                        )
                    }
                }
            }

            section(title: "방해 금지", permissionOff: permissionOff) {
                NotificationCard(permissionOffStyle: permissionOff) {
                    Button {
                        activeTimeSheet = .quietHours
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("방해 금지 시간")
                                    .font(.custom("Jua", size: 14, relativeTo: .body))
                                    .foregroundStyle(NotificationPalette.title)
                                Text("이 시간에는 알림을 보내지 않아요")
                                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                                    .foregroundStyle(NotificationPalette.secondary)
                            }

                            Spacer(minLength: 0)

                            Text("\(quietStart.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))) – \(quietEnd.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)))")
                                .font(.custom("Jua", size: 13, relativeTo: .body))
                                .foregroundStyle(NotificationPalette.secondary)
                                .fixedSize()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(NotificationPalette.secondary)
                        }
                        .frame(minHeight: 72)
                        .padding(.horizontal, 20)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(permissionOff)
                    .accessibilityLabel("방해 금지 시간, \(quietStart.formatted(date: .omitted, time: .shortened))부터 \(quietEnd.formatted(date: .omitted, time: .shortened))까지")
                    .accessibilityIdentifier("notification.quietHours")
                }
            }
        }
    }

    private var feedingToggleBinding: Binding<Bool> {
        Binding(
            get: { feedingEnabled },
            set: { value in
                if permissionOffPreviewEnabled, value != feedingEnabled {
                    showsPermissionOffPreview = true
                } else {
                    feedingEnabled = value
                }
            }
        )
    }

    private var permissionOffNavigationHeader: some View {
        HStack {
            permissionOffBackButton
            Spacer(minLength: 0)
            Text("알림 설정")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .tracking(-0.2)
                .foregroundStyle(NotificationPalette.title)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("notificationPermissionOff.title")
            Spacer(minLength: 0)
            Color.clear
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)
        }
        .frame(height: 44)
    }

    private var permissionOffBackButton: some View {
        Button(action: returnToNormalSettings) {
            permissionOffBackButtonLabel
        }
        .buttonStyle(.plain)
        .accessibilityLabel("뒤로")
        .accessibilityIdentifier("notificationPermissionOff.back")
    }

    private var permissionOffBackButtonLabel: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.72))
            Circle().strokeBorder(Color.white, lineWidth: 1)
            Image("notification_chevron")
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
        }
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
    }

    private func returnToNormalSettings() {
        showsPermissionOffPreview = false
    }

    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("알림이 꺼져 있어요")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(NotificationPalette.toggleOn)
                .accessibilityIdentifier("notificationPermissionOff.banner.title")

            Text("기기 설정에서 알림을 켜야 급여일과 탈피 예정일을 알려드릴 수 있어요")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(NotificationPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("notificationPermissionOff.banner.message")

            Button {
                showsPermissionOffPreview = false
            } label: {
                Text("기기 설정으로 가기")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(NotificationPalette.toggleOn, in: Capsule())
                    .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
                    .shadow(color: Color(red: 20 / 255, green: 18 / 255, blue: 15 / 255).opacity(0.20), radius: 12, x: 0, y: 10)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("notificationPermissionOff.openSettings")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.88),
                                    Color(red: 243 / 255, green: 226 / 255, blue: 194 / 255).opacity(0.75)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(.white, lineWidth: 1)
                        .allowsHitTesting(false)
                }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("notificationPermissionOff.banner")
    }

    private var navigationHeader: some View {
        ZStack {
            VStack(spacing: 8) {
                Capsule()
                    .fill(NotificationPalette.pink)
                    .frame(width: 28, height: 2)
                Text("알림 설정")
                    .font(.custom("Jua", size: 16, relativeTo: .headline))
                    .foregroundStyle(NotificationPalette.title)
                    .accessibilityIdentifier("notification.title")
            }

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(NotificationPalette.title)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로")
                .accessibilityIdentifier("notification.back")

                Spacer()
            }
        }
        .frame(height: 60)
        .overlay(alignment: .bottom) {
            Capsule()
                .fill(NotificationPalette.pink)
                .frame(width: 28, height: 2)
                .offset(y: 10)
                .accessibilityHidden(true)
        }
    }

    private func section<Content: View>(
        title: String,
        permissionOff: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(NotificationPalette.secondary)
                .padding(.leading, 0)
            content()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(permissionOff ? "notificationPermissionOff.section.\(title)" : "notification.section.\(title)")
    }

    private func toggleRow(
        title: String,
        subtitle: String? = nil,
        isOn: Binding<Bool>,
        identifier: String,
        isDisabled: Bool = false
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.custom("Jua", size: 14, relativeTo: .body))
                    .foregroundStyle(NotificationPalette.title)
                if let subtitle {
                    Text(subtitle)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(NotificationPalette.secondary)
                }
            }
            Spacer(minLength: 0)
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .tint(NotificationPalette.toggleOn)
                .disabled(isDisabled)
                .opacity(isDisabled ? 0 : 1)
                .overlay {
                    if isDisabled {
                        Image(isOn.wrappedValue ? "notification_permission_switch_on" : "notification_permission_switch_off")
                            .resizable()
                            .frame(width: 40, height: 24)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel(title)
                .accessibilityIdentifier(identifier)
                .frame(minWidth: 44, minHeight: 44)
        }
        .frame(minHeight: subtitle == nil ? 52 : 70)
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func timeRow(
        title: String,
        value: String,
        identifier: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        if isDisabled {
            timeRowContent(title: title, value: value)
                .accessibilityIdentifier(identifier)
        } else {
            Button(action: action) {
                timeRowContent(title: title, value: value)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(identifier)
        }
    }

    private func timeRowContent(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(NotificationPalette.title)
            Spacer()
            Text(value)
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(NotificationPalette.secondary)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(NotificationPalette.secondary)
        }
        .frame(minHeight: 54)
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
    }

    private var divider: some View {
        Rectangle()
            .fill(NotificationPalette.divider)
            .frame(height: 1)
            .padding(.horizontal, 1)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private func timePickerSheet(_ sheet: NotificationTimeSheet) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text(sheet == .feeding ? "알림 시간" : "방해 금지 시간")
                    .font(.custom("Jua", size: 18, relativeTo: .title3))
                    .foregroundStyle(NotificationPalette.title)
                Spacer()
                Button("완료") { activeTimeSheet = nil }
                    .font(.custom("Jua", size: 15, relativeTo: .body))
                    .foregroundStyle(NotificationPalette.toggleOn)
                    .accessibilityIdentifier("notification.time.done")
            }
            .padding(.horizontal, 24)
            .padding(.top, 22)

            if sheet == .feeding {
                DatePicker("알림 시간", selection: $feedingTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .accessibilityIdentifier("notification.time.feedingPicker")
            } else {
                VStack(spacing: 0) {
                    DatePicker("시작", selection: $quietStart, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .accessibilityIdentifier("notification.time.quietStartPicker")
                    DatePicker("종료", selection: $quietEnd, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .accessibilityIdentifier("notification.time.quietEndPicker")
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(NotificationPalette.background.ignoresSafeArea())
    }
}

private struct NotificationCard<Content: View>: View {
    let permissionOffStyle: Bool
    let content: Content

    init(permissionOffStyle: Bool = false, @ViewBuilder content: () -> Content) {
        self.permissionOffStyle = permissionOffStyle
        self.content = content()
    }

    var body: some View {
        content
            .background {
                if permissionOffStyle {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.78), .white.opacity(0.40)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                } else {
                    Color.white.opacity(0.91)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: permissionOffStyle ? 22 : 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: permissionOffStyle ? 22 : 24, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .shadow(
                color: Color(red: 61 / 255, green: 51 / 255, blue: 41 / 255).opacity(0.08),
                radius: permissionOffStyle ? 32 : 16,
                x: 0,
                y: permissionOffStyle ? 12 : 10
            )
    }
}

private enum NotificationTimeSheet: String, Identifiable {
    case feeding
    case quietHours

    var id: String { rawValue }
}

private enum NotificationPalette {
    static let background = LinearGradient(
        colors: [Color(red: 0.99, green: 0.98, blue: 0.95), Color(red: 0.96, green: 0.97, blue: 0.91), Color(red: 0.99, green: 0.98, blue: 0.95)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
    static let secondary = Color(red: 0.48, green: 0.47, blue: 0.42)
    static let divider = Color(red: 0.87, green: 0.85, blue: 0.79).opacity(0.65)
    static let toggleOn = Color(red: 0.19, green: 0.43, blue: 0.36)
    static let pink = Color(red: 0.94, green: 0.28, blue: 0.70)
}
