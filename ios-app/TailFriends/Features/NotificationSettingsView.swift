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
    @State private var isFeedingTimePickerPresented = false
    @State private var draftFeedingPeriod: FeedingNotificationPeriod = .pm
    @State private var draftFeedingHour = 8
    @State private var draftFeedingMinute = "00"

    init(
        startsWithPermissionOffPreview: Bool = false,
        permissionOffPreviewEnabled: Bool = false
    ) {
        self.permissionOffPreviewEnabled = permissionOffPreviewEnabled
        _showsPermissionOffPreview = State(initialValue: startsWithPermissionOffPreview)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                navigationHeader

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        if showsPermissionOffPreview { permissionBanner }
                        notificationSections(permissionOff: showsPermissionOffPreview)
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 28)
                    .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier(showsPermissionOffPreview ? "notificationPermissionOff.scroll" : "notification.scroll")
            }
            // Figma에서 머리글은 화면 위에서 58pt 아래에 있다.
            .padding(.top, max(4, 58 - geometry.safeAreaInsets.top))
        }
        .background { FigmaBackground().ignoresSafeArea() }
        .figmaBottomSheet(isPresented: $isFeedingTimePickerPresented) { feedingTimeSheet }
        .preferredColorScheme(.light)
        .sheet(item: $activeTimeSheet) { _ in
            quietHoursTimePickerSheet
                .presentationDetents([.height(620)])
                .presentationDragIndicator(.visible)
        }
    }

    private func notificationSections(permissionOff: Bool) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            section(title: "돌봄 알림", titleSize: 12, permissionOff: permissionOff) {
                NotificationCard {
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
                            value: feedingTime.formatted(
                                .dateTime.hour(.defaultDigits(amPM: .abbreviated)).minute(.twoDigits)
                                    .locale(Locale(identifier: "ko_KR"))
                            ),
                            identifier: "notification.feedingTime",
                            isDisabled: permissionOff
                        ) {
                            openFeedingTimePicker()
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
                NotificationCard {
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
                NotificationCard {
                    Button {
                        activeTimeSheet = .quietHours
                    } label: {
                        row(title: "방해 금지 시간", subtitle: "이 시간에는 알림을 보내지 않아요") {
                            rowValue("\(quietTimeText(quietStart)) – \(quietTimeText(quietEnd))")
                        }
                    }
                    .buttonStyle(UndimmedButtonStyle())
                    .disabled(permissionOff)
                    .accessibilityLabel("방해 금지 시간, \(quietTimeText(quietStart))부터 \(quietTimeText(quietEnd))까지")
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

    private func returnToNormalSettings() {
        showsPermissionOffPreview = false
    }

    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("알림이 꺼져 있어요")
                .font(.custom("Jua", size: 14, relativeTo: .body))
                .foregroundStyle(NotificationPalette.toggleOn)
                .frame(minHeight: 20)
                .accessibilityIdentifier("notificationPermissionOff.banner.title")

            Text("기기 설정에서 알림을 켜야 급여일과 탈피 예정일을 알려드릴 수 있어요")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                // Figma 줄 높이 17pt.
                .lineSpacing(5)
                .padding(.vertical, 2.5)
                .frame(width: 300, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("notificationPermissionOff.banner.message")

            Button {
                showsPermissionOffPreview = false
            } label: {
                Text("기기 설정으로 가기")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(CreatureDetailStyle.amber)
                    .frame(minHeight: 17)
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
        .padding(19)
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
        let idPrefix = showsPermissionOffPreview ? "notificationPermissionOff" : "notification"

        return ZStack {
            Text("알림 설정")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .tracking(-0.2)
                .foregroundStyle(CreatureDetailStyle.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("\(idPrefix).title")

            HStack {
                FigmaBackButton(identifier: "\(idPrefix).back") {
                    if showsPermissionOffPreview { returnToNormalSettings() } else { dismiss() }
                }
                Spacer()
            }
        }
        .frame(maxWidth: 342, minHeight: 44)
        .padding(.horizontal, 24)
    }

    private func section<Content: View>(
        title: String,
        titleSize: CGFloat = 11,
        permissionOff: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.custom("Jua", size: titleSize, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.secondary)
                .frame(minHeight: titleSize == 12 ? 16 : 14)
            content()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(permissionOff ? "notificationPermissionOff.section.\(title)" : "notification.section.\(title)")
    }

    private func row<Trailing: View>(
        title: String, subtitle: String? = nil, @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(CreatureDetailStyle.ink)
                    .frame(minHeight: 19)
                if let subtitle {
                    Text(subtitle)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(CreatureDetailStyle.tertiary)
                        .frame(minHeight: 14)
                }
            }
            Spacer(minLength: 0)
            trailing()
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private func rowValue(_ value: String) -> some View {
        HStack(spacing: 10) {
            Text(value)
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(CreatureDetailStyle.secondary)
                .fixedSize()
            Image("my_profile_chevron")
                .frame(width: 14, height: 14)
                .accessibilityHidden(true)
        }
    }

    private func toggleRow(
        title: String,
        subtitle: String? = nil,
        isOn: Binding<Bool>,
        identifier: String,
        isDisabled: Bool = false
    ) -> some View {
        row(title: title, subtitle: subtitle) {
            FigmaSwitch(title: title, isOn: isOn, identifier: identifier, isDisabled: isDisabled)
        }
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
            row(title: title) { rowValue(value) }
                .accessibilityIdentifier(identifier)
        } else {
            Button(action: action) {
                row(title: title) { rowValue(value) }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(identifier)
        }
    }

    private func quietTimeText(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }

    private var divider: some View {
        Rectangle()
            .fill(CreatureDetailStyle.line)
            .frame(height: 1)
            .padding(.horizontal, 1)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var feedingTimeSheet: some View {
        FigmaSheetHeader(
            title: "알림 시간",
            subtitle: "급여 알림을 받을 시간",
            idPrefix: "notification.time.feeding",
            onClose: { isFeedingTimePickerPresented = false }
        )

        HStack(spacing: 6) {
            timeWheel("period", label: "오전 오후", selection: $draftFeedingPeriod, values: FeedingNotificationPeriod.allCases, title: \.title)
                .frame(width: 80)
            timeWheel("hour", label: "시", selection: $draftFeedingHour, values: Array(1...12)) { "\($0)" }
                .frame(width: 70)
            timeWheel(
                "minute", label: "분", selection: $draftFeedingMinute,
                values: stride(from: 0, through: 55, by: 5).map { String(format: "%02d", $0) }
            ) { $0 }
                .frame(width: 70)
        }

        FigmaPrimaryButton(
            title: "확인", identifier: "notification.time.feeding.confirm", action: confirmFeedingTimePicker
        )
        .accessibilityValue("\(draftFeedingPeriod.title), \(draftFeedingHour):\(draftFeedingMinute)")
    }

    private func timeWheel<Value: Hashable>(
        _ name: String, label: String, selection: Binding<Value>, values: [Value], title: @escaping (Value) -> String
    ) -> some View {
        FigmaWheel(
            identifier: "notification.time.feeding.\(name)",
            label: label,
            optionPrefix: "notification.time.feeding.\(name).value",
            selection: selection,
            values: values,
            rowHeight: 39,
            reach: 3,
            title: title
        )
    }

    private var quietHoursTimePickerSheet: some View {
        VStack(spacing: 12) {
            HStack {
                Text("방해 금지 시간")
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
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(NotificationPalette.background.ignoresSafeArea())
    }

    private func openFeedingTimePicker() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: feedingTime)
        let hour = components.hour ?? 20
        draftFeedingPeriod = hour >= 12 ? .pm : .am
        draftFeedingHour = hour % 12 == 0 ? 12 : hour % 12
        draftFeedingMinute = String(format: "%02d", ((components.minute ?? 0) / 5) * 5)
        isFeedingTimePickerPresented = true
    }

    private func confirmFeedingTimePicker() {
        let hour = draftFeedingHour % 12 + (draftFeedingPeriod == .pm ? 12 : 0)
        var components = Calendar.current.dateComponents([.era, .year, .month, .day], from: feedingTime)
        components.hour = hour
        components.minute = Int(draftFeedingMinute)
        components.second = 0
        if let updatedTime = Calendar.current.date(from: components) {
            feedingTime = updatedTime
        }
        isFeedingTimePickerPresented = false
    }
}

private struct NotificationCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0, content: content)
            .padding(.vertical, 1)
            .figmaGlass(in: RoundedRectangle(cornerRadius: 22), isElevated: true)
    }
}

/// Figma 09-1a에서는 꺼진 줄의 글자가 흐려지지 않는다.
private struct UndimmedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.75 : 1)
    }
}

private enum NotificationTimeSheet: String, Identifiable {
    case quietHours

    var id: String { rawValue }
}

private enum FeedingNotificationPeriod: String, CaseIterable, Identifiable {
    case am
    case pm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .am: "오전"
        case .pm: "오후"
        }
    }
}

private enum NotificationPalette {
    static let background = LinearGradient(
        colors: [Color(red: 0.99, green: 0.98, blue: 0.95), Color(red: 0.96, green: 0.97, blue: 0.91), Color(red: 0.99, green: 0.98, blue: 0.95)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let title = Color(red: 0.16, green: 0.16, blue: 0.14)
    static let toggleOn = Color(red: 47 / 255, green: 107 / 255, blue: 87 / 255)
}
