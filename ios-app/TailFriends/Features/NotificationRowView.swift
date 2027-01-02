import SwiftUI

struct NotificationRowView: View {
    let sample: NotificationSample
    let isRead: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(sample.iconName)
                .frame(width: 34, height: 34)
                .figmaGlass(in: RoundedRectangle(cornerRadius: 12), from: 0.94, to: 0.64)

            VStack(alignment: .leading, spacing: 2) {
                if dynamicTypeSize.isAccessibilitySize {
                    title.fixedSize(horizontal: false, vertical: true)
                    timestamp
                } else {
                    HStack(alignment: .top, spacing: 8) {
                        title
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        timestamp.fixedSize()
                    }
                    caption(sample.subtitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !isRead {
                Image("notification_unread")
                    .resizable()
                    .frame(width: 6, height: 6)
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sample.accessibilityLabel(isRead: isRead))
        .accessibilityValue(isRead ? "읽음" : "읽지 않음")
        .accessibilityIdentifier("notifications.row.\(sample.id)")
    }

    private var title: some View {
        Text(sample.title)
            .font(.custom("Jua", size: 13, relativeTo: .body))
            .tracking(-0.1)
            .foregroundStyle(isRead ? CreatureDetailStyle.secondary : CreatureDetailStyle.ink)
            .frame(minHeight: 19)
    }

    private var timestamp: some View { caption(sample.timestamp) }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(.custom("Jua", size: 11, relativeTo: .caption))
            .foregroundStyle(CreatureDetailStyle.tertiary)
            .frame(minHeight: 14)
    }
}
