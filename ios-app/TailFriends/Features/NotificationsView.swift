import SwiftUI

struct NotificationsView: View {
    let onBack: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var hasMarkedAllRead = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image("notification_background")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .accessibilityHidden(true)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        header

                        sectionTitle("오늘", identifier: "notifications.section.today")
                        notificationGroup(
                            NotificationSample.today,
                            identifier: "notifications.group.today"
                        )

                        sectionTitle("이번 주", identifier: "notifications.section.week")
                        notificationGroup(
                            NotificationSample.thisWeek,
                            identifier: "notifications.group.week"
                        )
                    }
                    .frame(maxWidth: 342)
                    .padding(.horizontal, 24)
                    .padding(.top, 58)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier("notifications.scroll")
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image("notification_chevron")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay(Circle().fill(NotificationsPalette.glassGradient))
                    }
                    .overlay(Circle().strokeBorder(.white, lineWidth: 1))
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("뒤로")
            .accessibilityIdentifier("notifications.back")

            Spacer(minLength: 0)

            Button {
                hasMarkedAllRead = true
            } label: {
                Text("모두 읽음")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(NotificationsPalette.primary)
                    .padding(.horizontal, 14)
                    .frame(height: 32)
                    .background {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(Capsule().fill(NotificationsPalette.glassGradient))
                    }
                    .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("모두 읽음")
            .accessibilityValue(hasMarkedAllRead ? "모두 읽음" : "읽지 않은 알림 2개")
            .accessibilityIdentifier("notifications.readAll")
        }
        .overlay {
            Text("알림")
                .font(.custom("Jua", size: 14, relativeTo: .headline))
                .foregroundStyle(NotificationsPalette.primary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("notifications.title")
                .allowsHitTesting(false)
        }
        .frame(height: 44)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("notifications.header")
    }

    private func sectionTitle(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.custom("Jua", size: 12, relativeTo: .caption))
            .foregroundStyle(NotificationsPalette.secondary)
            .accessibilityIdentifier(identifier)
    }

    private func notificationGroup(
        _ samples: [NotificationSample],
        identifier: String
    ) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(samples.enumerated()), id: \.element.id) { index, sample in
                NotificationRowView(
                    sample: sample,
                    isRead: hasMarkedAllRead || !sample.isUnread
                )

                if index < samples.count - 1 {
                    Rectangle()
                        .fill(NotificationsPalette.divider)
                        .frame(height: 1)
                        .padding(.leading, 46)
                        .accessibilityHidden(true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(NotificationsPalette.glassGradient)
                }
        }
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.white, lineWidth: 1))
        .shadow(
            color: NotificationsPalette.shadow.opacity(0.08),
            radius: 16,
            x: 0,
            y: 12
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }
}

enum NotificationsPalette {
    static let primary = Color(red: 43.0 / 255.0, green: 42.0 / 255.0, blue: 38.0 / 255.0)
    static let secondary = Color(red: 107.0 / 255.0, green: 103.0 / 255.0, blue: 94.0 / 255.0)
    static let tertiary = Color(red: 115.0 / 255.0, green: 110.0 / 255.0, blue: 101.0 / 255.0)
    static let divider = Color(red: 230.0 / 255.0, green: 225.0 / 255.0, blue: 214.0 / 255.0)
    static let shadow = Color(red: 61.0 / 255.0, green: 51.0 / 255.0, blue: 41.0 / 255.0)
    static let glassGradient = LinearGradient(
        colors: [.white.opacity(0.78), .white.opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
