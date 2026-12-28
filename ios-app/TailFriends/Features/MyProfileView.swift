import SwiftUI

struct MyProfileView: View {
    @State private var destination: MyProfileDestination?
    @State private var notice: MyProfileNotice?

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                MyProfilePalette.canvas
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        profileCard
                        stats
                        settingsSection
                        customerSupportSection
                        legalSection
                    }
                    .frame(width: min(342, geometry.size.width - 48))
                    .padding(.top, 0)
                    .padding(.bottom, 112)
                    .frame(maxWidth: .infinity)
                    .background(alignment: .top) {
                        Image("my_profile_background")
                            .resizable()
                            .frame(width: geometry.size.width, height: 1124)
                            .clipped()
                            .accessibilityHidden(true)
                    }
                }
                .scrollIndicators(.hidden)
                .accessibilityIdentifier("myProfile.scroll")
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .fullScreenCover(item: $destination) { route in
            destinationView(route)
                .preferredColorScheme(.light)
        }
        .alert(item: $notice) { notice in
            Alert(
                title: Text(notice.title),
                message: Text(notice.message),
                dismissButton: .default(Text("확인"))
            )
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack {
            Text("마이")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(MyProfilePalette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("myProfile.title")
            Spacer(minLength: 0)
        }
        .frame(height: 19)
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            Text("민")
                .font(.custom("Jua", size: 13, relativeTo: .body))
                .tracking(-0.1)
                .foregroundStyle(MyProfilePalette.ink)
                .frame(width: 52, height: 52)
                .background(MyProfilePalette.surface, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("민준")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(MyProfilePalette.ink)
                    .accessibilityIdentifier("myProfile.name")

                Text("카카오 계정으로 로그인 중")
                    .font(.custom("Jua", size: 11, relativeTo: .caption))
                    .foregroundStyle(MyProfilePalette.tertiary)
                    .accessibilityIdentifier("myProfile.loginLabel")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                destination = .profileEdit
            } label: {
                Text("프로필 편집")
                    .font(.custom("Jua", size: 12, relativeTo: .caption))
                    .foregroundStyle(MyProfilePalette.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().fill(MyProfilePalette.glassPill))
                    .overlay(Capsule().strokeBorder(.white, lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("myProfile.profileEdit")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MyProfileCardBackground(cornerRadius: 24))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("myProfile.profileCard")
    }

    private var stats: some View {
        HStack(spacing: 8) {
            stat(value: "7", label: "친구", id: "friends")
            stat(value: "128", label: "기록", id: "records")
            stat(value: "410", label: "함께한 날", id: "days")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("myProfile.stats")
    }

    private func stat(value: String, label: String, id: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.custom("Jua", size: 16, relativeTo: .headline))
                .tracking(-0.3)
                .foregroundStyle(MyProfilePalette.ink)
                .accessibilityIdentifier("myProfile.stats.\(id).value")
            Text(label)
                .font(.custom("Jua", size: 11, relativeTo: .caption))
                .foregroundStyle(MyProfilePalette.tertiary)
                .accessibilityIdentifier("myProfile.stats.\(id).label")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(MyProfileCardBackground(cornerRadius: 12))
    }

    private var settingsSection: some View {
        section(title: "설정", id: "settings", titleSize: 12) {
            VStack(spacing: 0) {
                notificationRow
                divider
                profileRow("사육장 테마", id: "theme", trailingText: "사막") {
                    destination = .habitatTheme
                }
                divider
                profileRow("경고 기준 · 온도 단위", id: "warning", badge: "준비 중") {
                    showUnavailable("경고 기준과 온도 단위 화면은 준비 중이에요.")
                }
                divider
                profileRow("데이터 · 사진 · 내보내기", id: "dataPhotos", badge: "준비 중") {
                    showUnavailable("데이터와 사진 설정 화면은 준비 중이에요.")
                }
                divider
                profileRow("일정 · 재고", id: "scheduleInventory", badge: "준비 중") {
                    showUnavailable("일정과 재고 화면은 준비 중이에요.")
                }
                divider
                profileRow("건강 관리", id: "health") {
                    destination = .healthManagement
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("myProfile.settings.group")
        }
    }

    private var notificationRow: some View {
        HStack(spacing: 10) {
            Button {
                destination = .notifications
            } label: {
                Image("my_profile_bell")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .frame(width: 24, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("알림")
            .accessibilityIdentifier("myProfile.notifications.bell")

            Button {
                destination = .notificationSettings
            } label: {
                Text("알림 설정")
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(MyProfilePalette.ink)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("myProfile.notifications.settings")

            chevron
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 47)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("myProfile.settings.notifications")
    }

    private var customerSupportSection: some View {
        section(title: "고객센터", id: "customerSupport", titleSize: 11) {
            VStack(spacing: 0) {
                profileRow("공지사항", id: "notices", icon: .notice) {
                    destination = .notices
                }
                divider
                profileRow("문의하기", id: "inquiry", icon: .person) {
                    destination = .inquiry
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("myProfile.customerSupport.group")
        }
    }

    private var legalSection: some View {
        section(title: "약관", id: "legal", titleSize: 11) {
            VStack(spacing: 0) {
                profileRow("서비스 이용약관", id: "terms") {
                    destination = .terms
                }
                divider
                profileRow("개인정보 처리방침", id: "privacy") {
                    destination = .privacy
                }
                divider
                profileRow("계정 관리", id: "account") {
                    destination = .accountManagement
                }
                divider
                HStack {
                    Text("앱 버전")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(MyProfilePalette.ink)
                        .accessibilityIdentifier("myProfile.version.label")
                    Spacer(minLength: 0)
                    Text("1.0.0")
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(MyProfilePalette.secondary)
                        .accessibilityIdentifier("myProfile.version.value")
                }
                .padding(.horizontal, 16)
                .frame(minHeight: 47)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("myProfile.version")
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("myProfile.legal.group")
        }
    }

    private func section<Content: View>(
        title: String,
        id: String,
        titleSize: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.custom("Jua", size: titleSize, relativeTo: .caption))
                .foregroundStyle(MyProfilePalette.secondary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("myProfile.\(id).title")

            content()
                .frame(maxWidth: .infinity)
                .background(MyProfileCardBackground(cornerRadius: 22))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("myProfile.\(id).card")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("myProfile.section.\(id)")
    }

    private func profileRow(
        _ title: String,
        id: String,
        icon: MyProfileRowIcon? = nil,
        trailingText: String? = nil,
        badge: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon.symbol)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(MyProfilePalette.ink)
                        .frame(width: 18, height: 18)
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(.custom("Jua", size: 13, relativeTo: .body))
                    .tracking(-0.1)
                    .foregroundStyle(MyProfilePalette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let badge {
                    Text(badge)
                        .font(.custom("Jua", size: 10, relativeTo: .caption))
                        .foregroundStyle(MyProfilePalette.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(MyProfilePalette.badge, in: Capsule())
                        .accessibilityIdentifier("myProfile.settings.\(id).badge")
                } else if let trailingText {
                    Text(trailingText)
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .tracking(-0.1)
                        .foregroundStyle(MyProfilePalette.secondary)
                        .accessibilityIdentifier("myProfile.settings.\(id).value")
                }

                chevron
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 47)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier("myProfile.settings.\(id)")
    }

    private var chevron: some View {
        Image("my_profile_chevron")
            .accessibilityHidden(true)
    }

    private var divider: some View {
        Rectangle()
            .fill(MyProfilePalette.divider)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private func destinationView(_ route: MyProfileDestination) -> some View {
        switch route {
        case .profileEdit:
            ProfileEditView(onBack: closeDestination)
        case .notifications:
            NotificationsView(onBack: closeDestination)
        case .notificationSettings:
            NotificationSettingsView()
        case .habitatTheme:
            HabitatThemeView(onBack: closeDestination)
        case .healthManagement:
            HealthManagementView(onBack: closeDestination)
        case .notices:
            NoticeListView(onBack: closeDestination)
        case .inquiry:
            ContactInquiryView(onBack: closeDestination)
        case .terms:
            TermsOfServiceView(onBack: closeDestination)
        case .privacy:
            PrivacyPolicyView(onBack: closeDestination)
        case .accountManagement:
            MyProfileAccountPreview(onAction: {
                destination = nil
                notice = MyProfileNotice(
                    title: "계정 관리 미리보기",
                    message: "미리보기에서는 로그아웃이나 회원 탈퇴를 진행하지 않아요."
                )
            })
        }
    }

    private func closeDestination() {
        destination = nil
    }

    private func showUnavailable(_ message: String) {
        notice = MyProfileNotice(title: "준비 중", message: message)
    }
}

private struct MyProfileAccountPreview: View {
    let onAction: () -> Void

    @State private var isNoticePresented = false

    var body: some View {
        AccountManagementView(
            onLogoutTap: { isNoticePresented = true },
            onWithdrawalTap: { isNoticePresented = true }
        )
        .alert("계정 관리 미리보기", isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { onAction() }
        } message: {
            Text("미리보기에서는 로그아웃이나 회원 탈퇴를 진행하지 않아요.")
        }
    }
}

private enum MyProfileDestination: String, Identifiable {
    case profileEdit
    case notifications
    case notificationSettings
    case habitatTheme
    case healthManagement
    case notices
    case inquiry
    case terms
    case privacy
    case accountManagement

    var id: String { rawValue }
}

private enum MyProfileRowIcon {
    case notice
    case person

    var symbol: String {
        switch self {
        case .notice: "doc.text"
        case .person: "person"
        }
    }
}

private struct MyProfileNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

private struct MyProfileCardBackground: View {
    let cornerRadius: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.78), .white.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .shadow(
                color: Color(red: 61.0 / 255, green: 51.0 / 255, blue: 41.0 / 255).opacity(0.08),
                radius: 32,
                x: 0,
                y: 12
            )
    }
}

private enum MyProfilePalette {
    static let canvas = Color(red: 250.0 / 255, green: 247.0 / 255, blue: 240.0 / 255)
    static let surface = Color(red: 1, green: 1, blue: 1)
    static let ink = Color(red: 43.0 / 255, green: 42.0 / 255, blue: 38.0 / 255)
    static let secondary = Color(red: 107.0 / 255, green: 103.0 / 255, blue: 94.0 / 255)
    static let tertiary = Color(red: 115.0 / 255, green: 110.0 / 255, blue: 101.0 / 255)
    static let divider = Color(red: 230.0 / 255, green: 225.0 / 255, blue: 214.0 / 255)
    static let badge = Color(red: 243.0 / 255, green: 239.0 / 255, blue: 230.0 / 255)
    static let glassPill = LinearGradient(
        colors: [.white.opacity(0.94), .white.opacity(0.64)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
