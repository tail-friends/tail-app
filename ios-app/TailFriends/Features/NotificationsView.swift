import SwiftUI

struct NotificationsView: View {
    let onBack: () -> Void

    @State private var hasMarkedAllRead = false

    var body: some View {
        FigmaScreen(title: "알림", idPrefix: "notifications", onBack: onBack) {
            readAllButton
        } content: {
            sectionTitle("오늘", size: 12, lineHeight: 16, identifier: "notifications.section.today")
            notificationGroup(NotificationSample.today, identifier: "notifications.group.today")

            sectionTitle("이번 주", size: 11, lineHeight: 14, identifier: "notifications.section.week")
            notificationGroup(NotificationSample.thisWeek, identifier: "notifications.group.week")
        } bottom: {
            EmptyView()
        }
    }

    private var readAllButton: some View {
        Button {
            hasMarkedAllRead = true
        } label: {
            Text("모두 읽음")
                .font(.custom("Jua", size: 12, relativeTo: .caption))
                .foregroundStyle(CreatureDetailStyle.ink)
                .frame(minHeight: 16)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .figmaGlass(in: Capsule(), from: 0.94, to: 0.64)
                .contentShape(Rectangle().inset(by: -5))
        }
        .buttonStyle(.plain)
        .accessibilityValue(hasMarkedAllRead ? "모두 읽음" : "읽지 않은 알림 2개")
        .accessibilityIdentifier("notifications.readAll")
    }

    private func sectionTitle(_ title: String, size: CGFloat, lineHeight: CGFloat, identifier: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: size, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.secondary)
            .frame(minHeight: lineHeight)
            .accessibilityIdentifier(identifier)
    }

    private func notificationGroup(_ samples: [NotificationSample], identifier: String) -> some View {
        VStack(spacing: 0) {
            ForEach(samples) { sample in
                if sample.id != samples.first?.id {
                    CreatureDetailStyle.line.frame(height: 1).accessibilityHidden(true)
                }
                NotificationRowView(sample: sample, isRead: hasMarkedAllRead || !sample.isUnread)
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 5)
        .figmaGlass(in: CreatureDetailStyle.card, isElevated: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }
}
