import SwiftUI

struct NotificationsPreviewHost: View {
    @State private var showsNotifications = true

    var body: some View {
        if showsNotifications {
            NotificationsView {
                showsNotifications = false
            }
        } else {
            HomeView()
        }
    }
}
