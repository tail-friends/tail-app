import SwiftUI

struct NotificationRowView: View {
    let sample: NotificationSample
    let isRead: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            iconBadge

            VStack(alignment: .leading, spacing: 2) {
                if dynamicTypeSize.isAccessibilitySize {
                    Text(sample.title)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .foregroundStyle(isRead ? NotificationsPalette.secondary : NotificationsPalette.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(sample.timestamp)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(NotificationsPalette.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(sample.title)
                            .font(.custom("Jua", size: 13, relativeTo: .body))
                            .foregroundStyle(isRead ? NotificationsPalette.secondary : NotificationsPalette.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)

                        Spacer(minLength: 4)

                        Text(sample.timestamp)
                            .font(.custom("Jua", size: 11, relativeTo: .caption))
                            .foregroundStyle(NotificationsPalette.tertiary)
                            .fixedSize()
                    }

                    Text(sample.subtitle)
                        .font(.custom("Jua", size: 11, relativeTo: .caption))
                        .foregroundStyle(NotificationsPalette.tertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !isRead {
                Image("notification_unread")
                    .resizable()
                    .frame(width: 6, height: 6)
                    .padding(.top, 5)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sample.accessibilityLabel(isRead: isRead))
        .accessibilityValue(isRead ? "읽음" : "읽지 않음")
        .accessibilityIdentifier("notifications.row.\(sample.id)")
    }

    private var iconBadge: some View {
        Image(sample.iconName)
            .resizable()
            .scaledToFit()
            .frame(width: 16, height: 16)
            .frame(width: 34, height: 34)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(NotificationsPalette.glassGradient)
                    }
            }
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white, lineWidth: 1))
            .accessibilityHidden(true)
    }
}
