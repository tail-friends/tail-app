import SwiftUI

@main
struct TailFriendsApp: App {
    var body: some Scene {
        WindowGroup {
#if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--preview-character-result") {
                CharacterCreationResultPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-edit") {
                CreatureEditPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-health-care-temperature-humidity") {
                HealthCareTemperatureHumidityPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-error-access-denied") {
                AccessDeniedErrorPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-health-management") {
                HealthManagementPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-widget-lock-screen") {
                WidgetLockPreviewView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-error-not-found") {
                NotFoundErrorPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-care-guide") {
                CareGuidePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-breeding-record") {
                BreedingRecordPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-error-network") {
                NetworkErrorPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-growth-album") {
                GrowthAlbumPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-schedule-inventory") {
                ScheduleInventoryPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-error-session-expired") {
                SessionExpiredErrorPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-health-care-visit-list") {
                HealthCareVisitListPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-vet-visit-record") {
                VetVisitRecordPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-login-failure") {
                LoginView(showsLoginFailure: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-photo-health-check") {
                PhotoHealthCheckPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-batch-cleaning-confirmation") {
                BatchCleaningConfirmationPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-batch-feeding-confirmation") {
                BatchFeedingConfirmationPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-health-photo-check") {
                HealthPhotoCheckPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-batch-record-selection") {
                BatchRecordSelectionPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-profile-edit") {
                ProfileEditPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-my-profile") {
                MainTabHostView(initialTab: .profile, showsMyProfilePreview: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-vet-pdf-report") {
                VeterinarianPDFReportPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-today-tasks-all-done") {
                TodayTasksAllDonePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-today-tasks") {
                TodayTasksPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-csv-export") {
                CSVExportPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-data-photos") {
                DataPhotosSettingsView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-health-warning-settings") {
                HealthWarningSettingsView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-notification-permission-off") {
                NotificationSettingsView(
                    startsWithPermissionOffPreview: true,
                    permissionOffPreviewEnabled: true
                )
            } else if ProcessInfo.processInfo.arguments.contains("--preview-notification-permission-flow") {
                NotificationSettingsView(permissionOffPreviewEnabled: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-notification-settings") {
                NotificationSettingsView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-notifications") {
                NotificationsPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-notice-list") {
                NoticeListView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-terms-of-service") {
                TermsOfServicePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-privacy-policy") {
                PrivacyPolicyPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-contact-inquiry") {
                ContactInquiryPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-habitat-theme") {
                HabitatThemeView(
                    onBack: {},
                    toastDismissOverride: ProcessInfo.processInfo.arguments.contains("--ui-test-habitat-theme-toast-hold") ? 60 : nil
                )
            } else if ProcessInfo.processInfo.arguments.contains("--preview-photo-theme") {
                PhotoThemePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-pet-play") {
                PetPlayPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-cohabitation") {
                CohabitationPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-habitat-item-purchase") {
                HabitatItemPurchasePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-habitat-decorate") {
                HabitatDecoratePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-account-management") {
                AccountManagementPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-logout-confirmation") {
                LogoutConfirmationPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-account-withdrawal") {
                AccountWithdrawalPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-withdrawal-final-confirmation") {
                WithdrawalFinalConfirmationPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-care-weekly") {
                MainTabHostView(initialTab: .records, startsWithCareWeekly: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-care-calendar") {
                MainTabHostView(initialTab: .records, startsWithCareCalendar: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-saved") {
                FeedingSavedPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-record-edit") {
                FeedingRecordEditView(
                    initialData: FeedingRecordEditData(
                        date: Calendar.current.date(
                            from: DateComponents(year: 2026, month: 10, day: 16)
                        ) ?? .now,
                        food: "귀뚜라미",
                        quantity: 5,
                        didNotEat: false,
                        memo: "첫 마리부터 바로 사냥"
                    ),
                    onBack: {},
                    onSave: { _ in }
                )
            } else if ProcessInfo.processInfo.arguments.contains("--preview-record-list") {
                MainTabHostView(initialTab: .habitat, startsWithRecordList: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-care-dial-feeding-saved") {
                MainTabHostView(initialTab: .records, showsMyProfilePreview: true, initialDialRoute: .saved)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-care-dial") {
                MainTabHostView(initialTab: .records)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-dial") {
                MainTabHostView(initialTab: .records, showsMyProfilePreview: true, initialDialRoute: .feeding)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-dial-not-eaten") {
                MainTabHostView(initialTab: .records, showsMyProfilePreview: true, initialDialRoute: .feedingNotEaten)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-wheel") {
                MainTabHostView(initialTab: .pets, showsCreatureWheelPreview: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-list-empty") {
                MainTabHostView(initialTab: .pets)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-weight-dial") {
                MainTabHostView(initialTab: .records, showsMyProfilePreview: true, initialDialRoute: .weight)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-list-error") {
                MainTabHostView(initialTab: .pets, showsCreatureListErrorPreview: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-list-loaded") {
                MainTabHostView(initialTab: .pets, showsCreatureListLoadedPreview: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-list-loading") {
                MainTabHostView(
                    initialTab: .pets,
                    showsCreatureListLoadingPreview: true,
                    automaticallyAdvances: !ProcessInfo.processInfo.arguments
                        .contains("--preview-creature-list-loading-static")
                )
            } else if ProcessInfo.processInfo.arguments.contains("--preview-photo-permission-denied") {
                RegistrationView(showsPhotoPermissionDenied: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-registration-input-error") {
                RegistrationView(startsWithInputError: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-registration") {
                RegistrationView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-character-generation") {
                RegistrationView(characterGenerationInitiallyPresented: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-photo-add") {
                RegistrationView(photoSheetInitiallyPresented: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-character-not-found") {
                CharacterNotFoundPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-character-creation-failed") {
                CharacterNotFoundPreviewHost(reason: .creationFailed)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-sample") {
                CreatureDetailSamplePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-record-empty") {
                CreatureDetailRecordEmptyPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-feeding") {
                CreatureDetailFeedingPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-feeding-refusal") {
                CreatureDetailFeedingPreviewHost(startsWithRefusal: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-cooling-mode") {
                CoolingModePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-record-delete") {
                CreatureDetailRecordDeletePreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-creature-detail-health-warning") {
                CreatureDetailHealthWarningPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-cleaning-bowel-record") {
                CreatureDetailFeedingPreviewHost(startsWithCleaningRecord: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-environment-record") {
                CreatureDetailFeedingPreviewHost(startsWithEnvironmentRecord: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-weight-trend") {
                WeightTrendPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-shedding-history") {
                SheddingHistoryPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-cycle-settings") {
                FeedingCycleSettingsPreviewHost()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-save-failure") {
                FeedingRecordView(showsSaveFailure: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-weight-record") {
                FeedingRecordView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-feeding-record") {
                FeedingRecordView()
            } else if ProcessInfo.processInfo.arguments.contains("--preview-species-api-stub") {
                RegistrationView()
                    .environment(\.speciesRepository, FailingOnceSpeciesRepository())
            } else if ProcessInfo.processInfo.arguments.contains("--preview-species-api") {
                RegistrationView()
                    .environment(\.speciesRepository, APISpeciesRepository.live)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-home-first-visit") {
                MainTabHostView(initialTab: .habitat, showsFirstVisitHome: true)
            } else if ProcessInfo.processInfo.arguments.contains("--preview-home") {
                HomeView()
            } else {
                LoginView()
                    .environment(\.speciesRepository, APISpeciesRepository.live)
            }
#else
            LoginView()
                .environment(\.speciesRepository, APISpeciesRepository.live)
#endif
        }
    }
}

#if DEBUG
private struct FeedingSavedPreviewHost: View {
    @State private var route: Route = .saved

    var body: some View {
        Group {
            switch route {
            case .saved:
                HomeView(
                    showsMoltSavePreview: true,
                    onMoltSavePreviewUndo: { route = .home },
                    onMoltSavePreviewAllRecordsTap: { route = .records },
                    onMoltSavePreviewTabTap: { route = .tab($0) }
                )
            case .home:
                HomeView()
            case .records:
                RecordListView(onBack: { route = .saved })
            case .tab(let tab):
                switch tab {
                case .profile:
                    AccountManagementPreviewHost()
                case .habitat, .records, .pets:
                    MainTabHostView(initialTab: tab)
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private enum Route {
        case saved
        case home
        case records
        case tab(MainTab)
    }
}

private struct AccessDeniedErrorPreviewHost: View {
    @State private var isErrorPresented = true

    var body: some View {
        if isErrorPresented {
            AccessDeniedErrorView(onHome: { isErrorPresented = false })
        } else {
            MainTabHostView(initialTab: .habitat)
        }
    }
}

private struct HealthManagementPreviewHost: View {
    @State private var route: Route = .overview

    private enum Route { case overview, warningDetail }

    var body: some View {
        Group {
            switch route {
            case .overview:
                HealthManagementView(
                    onBack: {},
                    onOpenChitoWarning: { route = .warningDetail }
                )
            case .warningDetail:
                CreatureDetailRecordDeleteView(
                    onBack: { route = .overview },
                    showsHealthWarning: true
                )
            }
        }
        .preferredColorScheme(.light)
    }
}

private struct NotFoundErrorPreviewHost: View {
    @State private var isErrorPresented = true

    var body: some View {
        if isErrorPresented {
            NotFoundErrorView(onHome: { isErrorPresented = false })
        } else {
            MainTabHostView(initialTab: .habitat)
        }
    }
}

private struct TodayTasksPreviewHost: View {
    @State private var route: Route = .tasks
    @State private var noticeMessage: String?

    var body: some View {
        Group {
            switch route {
            case .tasks:
                TodayTasksView(
                    onMultiSelect: { route = .multiSelect },
                    onHealthWarning: {
                        noticeMessage = "건강 경고는 샘플 화면 안내예요. 이 미리보기에서는 경고 데이터를 확인하거나 건강 상태를 판정하지 않아요."
                    },
                    onCompleted: { route = .completed },
                    onTabSelected: { route = .tab($0) }
                )
            case .multiSelect:
                BatchRecordSelectionView(onCancel: { route = .tasks })
            case .completed:
                TodayTasksAllDoneView(onBack: { route = .tasks })
            case .tab(let tab):
                switch tab {
                case .habitat:
                    MainTabHostView(initialTab: .habitat)
                case .records:
                    MainTabHostView(initialTab: .records)
                case .pets:
                    MainTabHostView(initialTab: .pets)
                case .profile:
                    AccountManagementPreviewHost()
                }
            }
        }
        .animation(.easeInOut(duration: 0.18), value: route.id)
        .preferredColorScheme(.light)
        .alert("미리보기", isPresented: Binding(
            get: { noticeMessage != nil },
            set: { if !$0 { noticeMessage = nil } }
        )) {
            Button("확인", role: .cancel) { noticeMessage = nil }
        } message: {
            Text(noticeMessage ?? "")
        }
    }

    private enum Route {
        case tasks
        case multiSelect
        case completed
        case tab(MainTab)

        var id: String {
            switch self {
            case .tasks: "tasks"
            case .multiSelect: "multiSelect"
            case .completed: "completed"
            case .tab(let tab): "tab-\(tab.rawValue)"
            }
        }
    }
}

private struct NetworkErrorPreviewHost: View {
    @State private var isErrorPresented = true

    var body: some View {
        if isErrorPresented {
            NetworkErrorView(onRetry: { isErrorPresented = false })
        } else {
            // Figma의 "이전 화면으로" 연결. 미리보기에는 이전 화면이 없어 다시 여는 버튼만 둔다.
            Button("다시 열기") { isErrorPresented = true }
                .font(.custom("Jua", size: 16))
                .accessibilityIdentifier("serviceError.preview.reopen")
        }
    }
}

private struct TodayTasksAllDonePreviewHost: View {
    @State private var isShowingScreen = true
    @State private var showsDisclosure = true

    var body: some View {
        Group {
            if isShowingScreen {
                TodayTasksAllDoneView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("10-1 · 오늘 할 일 · 다 챙김")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text("날짜와 개체 이름, 완료 상태는 Figma 예시예요. 실제 개체 상태나 기록은 바뀌지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("todayTasks.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("todayTasks.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250.0 / 255.0, green: 247.0 / 255.0, blue: 240.0 / 255.0))
            }
        }
        .preferredColorScheme(.light)
        .alert("예시 미리보기", isPresented: $showsDisclosure) {
            Button("계속 보기", role: .cancel) { }
        } message: {
            Text("날짜와 개체 이름, 완료 상태는 Figma 예시예요. 실제 개체 상태나 기록은 바뀌지 않아요.")
        }
    }
}

private struct SessionExpiredErrorPreviewHost: View {
    @State private var isErrorPresented = true

    var body: some View {
        if isErrorPresented {
            SessionExpiredErrorView(onLogin: { isErrorPresented = false })
        } else {
            LoginView()
        }
    }
}

private struct BatchRecordSelectionPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                BatchRecordSelectionView(onCancel: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("10-2 · 일괄 기록 선택")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text("개체와 일정은 Figma 예시예요. 실제 기록은 바뀌지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("batchRecord.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("batchRecord.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250.0 / 255.0, green: 247.0 / 255.0, blue: 240.0 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}

private struct HealthPhotoCheckPreviewHost: View {
    private enum Route { case check, result, climate, overview }
    @State private var route: Route = .check

    var body: some View {
        switch route {
        case .check:
            HealthPhotoCheckView(
                onBack: { route = .overview },
                onClimateTap: { route = .climate },
                onPhotoTap: { route = .result }
            )
        case .result: PhotoHealthCheckView(onBack: { route = .check })
        case .climate: HealthCareTemperatureHumidityView(onBack: { route = .check })
        case .overview: HealthManagementPreviewHost()
        }
    }
}

private struct BatchCleaningConfirmationPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                BatchCleaningConfirmationView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("10-4 · 일괄 청소 기록")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text("개체와 상태는 Figma 예시예요. 실제 청소 기록과 저장, 되돌리기는 동작하지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("batchCleaning.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("batchCleaning.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}

private struct BatchFeedingConfirmationPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                BatchFeedingConfirmationView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("10-3 · 일괄 급여 확인")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text("개체와 급여 값, 토스트는 Figma 예시예요. 저장과 되돌리기는 동작하지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("batchFeeding.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("batchFeeding.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}

private struct VeterinarianPDFReportPreviewHost: View {
    @State private var isShowingReport = true

    var body: some View {
        Group {
            if isShowingReport {
                VeterinarianPDFReportView(onBack: { isShowingReport = false })
            } else {
                VStack(spacing: 16) {
                    Text("수의사용 PDF 리포트 미리보기")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Button("다시 열기") {
                        isShowingReport = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("vetPDF.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250.0 / 255.0, green: 247.0 / 255.0, blue: 240.0 / 255.0))
            }
        }
    }
}
#endif

enum MainTab: String {
    case habitat
    case records
    case pets
    case profile

    var title: String {
        switch self {
        case .habitat: "사육장"
        case .records: "기록"
        case .pets: "내 아이들"
        case .profile: "마이"
        }
    }

    var icon: String {
        switch self {
        case .habitat: "tab_home"
        case .records: "tab_record"
        case .pets: "tab_pets"
        case .profile: "tab_profile"
        }
    }
}

#if DEBUG
private enum CareDialRoute {
    case feeding
    case feedingNotEaten
    case saved
    case savedRecords
    case weight
}

private struct MainTabHostView: View {
    @State private var selectedTab: MainTab
    @State private var showsCreatureListErrorPreview: Bool
    @State private var isCareWeeklyVisible: Bool
    @State private var isCareCalendarVisible: Bool
    @State private var dialRoute: CareDialRoute?
    @State private var isRecordListVisible: Bool
    @State private var showsWheelListPreview = false
    @State private var isCreatureDetailPresented = false
    @State private var isRegistrationPresented = false
    @State private var careCalendarOrigin: CareCalendarOrigin
    @State private var isUnavailableNoticePresented = false
    @State private var unavailableNoticeMessage = ""
    private let showsCreatureListLoadingPreview: Bool
    private let showsCreatureListLoadedPreview: Bool
    private let showsMyProfilePreview: Bool
    private let showsCreatureWheelPreview: Bool
    private let automaticallyAdvances: Bool
    private let showsFirstVisitHome: Bool

    init(
        initialTab: MainTab,
        showsCreatureListErrorPreview: Bool = false,
        showsCreatureListLoadingPreview: Bool = false,
        showsCreatureListLoadedPreview: Bool = false,
        showsMyProfilePreview: Bool = false,
        showsCreatureWheelPreview: Bool = false,
        automaticallyAdvances: Bool = true,
        startsWithCareWeekly: Bool = false,
        startsWithCareCalendar: Bool = false,
        startsWithRecordList: Bool = false,
        showsFirstVisitHome: Bool = false,
        initialDialRoute: CareDialRoute? = nil
    ) {
        _selectedTab = State(initialValue: initialTab)
        _showsCreatureListErrorPreview = State(initialValue: showsCreatureListErrorPreview)
        _isCareWeeklyVisible = State(initialValue: startsWithCareWeekly)
        _isCareCalendarVisible = State(initialValue: startsWithCareCalendar)
        _dialRoute = State(initialValue: initialDialRoute)
        _isRecordListVisible = State(initialValue: startsWithRecordList)
        _careCalendarOrigin = State(initialValue: startsWithCareWeekly ? .weekly : .today)
        self.showsCreatureListLoadingPreview = showsCreatureListLoadingPreview
        self.showsCreatureListLoadedPreview = showsCreatureListLoadedPreview || showsMyProfilePreview
        self.showsMyProfilePreview = showsMyProfilePreview
        self.showsCreatureWheelPreview = showsCreatureWheelPreview
        self.automaticallyAdvances = automaticallyAdvances
        self.showsFirstVisitHome = showsFirstVisitHome
    }

    private var navigationAccessibilityPrefix: String {
        switch selectedTab {
        case .habitat: "home.bottomNavigation"
        case .records: "feeding.bottomNavigation"
        case .pets:
            if showsCreatureWheelPreview && !showsWheelListPreview {
                "creatureWheel.bottomNavigation"
            } else {
                "creatureList.bottomNavigation"
            }
        case .profile: showsMyProfilePreview ? "myProfile.bottomNavigation" : "main.bottomNavigation"
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Group {
                    if isRecordListVisible {
                        RecordListView(onBack: returnFromRecordList)
                    } else {
                        HomeView(
                            firstVisit: showsFirstVisitHome,
                            showsBottomNavigation: false,
                            onAllRecordsTap: showRecordList,
                            onRegisterTap: showsFirstVisitHome ? { isRegistrationPresented = true } : nil
                        )
                    }
                }
                    .opacity(selectedTab == .habitat ? 1 : 0)
                    .allowsHitTesting(selectedTab == .habitat)
                    .accessibilityHidden(selectedTab != .habitat)

                Group {
                    if isCareCalendarVisible {
                        CareCalendarView(onBack: returnFromCareCalendar)
                    } else if let dialRoute {
                        dialRouteView(dialRoute)
                    } else if isCareWeeklyVisible {
                        CareWeeklyView(
                            onTodayTap: {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    isCareWeeklyVisible = false
                                }
                            },
                            onCalendarTap: {
                                showCareCalendar(from: .weekly)
                            }
                        )
                    } else {
                        CareDialView(onDestinationTap: handleCareDialDestination)
                    }
                }
                    .opacity(selectedTab == .records ? 1 : 0)
                    .allowsHitTesting(selectedTab == .records)
                    .accessibilityHidden(selectedTab != .records)

                Group {
                    if showsCreatureListErrorPreview {
                        CreatureListErrorView()
                    } else if showsCreatureListLoadedPreview {
                        CreatureListLoadingView(automaticallyAdvances: false, startsLoaded: true)
                    } else if showsCreatureWheelPreview {
                        if showsWheelListPreview {
                            CreatureListLoadingView(
                                automaticallyAdvances: false,
                                startsLoaded: true,
                                onWheelTap: {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        showsWheelListPreview = false
                                    }
                                }
                            )
                        } else {
                            CreatureWheelView(
                                onShowList: {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        showsWheelListPreview = true
                                    }
                                },
                                onShowDetail: { isCreatureDetailPresented = true }
                            )
                        }
                    } else if showsCreatureListLoadingPreview {
                        CreatureListLoadingView(automaticallyAdvances: automaticallyAdvances)
                    } else {
                        CreatureListEmptyView(showsBottomNavigation: false)
                    }
                }
                    .opacity(selectedTab == .pets ? 1 : 0)
                    .allowsHitTesting(selectedTab == .pets)
                    .accessibilityHidden(selectedTab != .pets)

                if showsMyProfilePreview {
                    MyProfileView()
                        .opacity(selectedTab == .profile ? 1 : 0)
                        .allowsHitTesting(selectedTab == .profile)
                        .accessibilityHidden(selectedTab != .profile)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.18), value: selectedTab)
            .animation(.easeInOut(duration: 0.18), value: isRecordListVisible)
            .overlay(alignment: .bottom) {
                if !isCareCalendarVisible && !isRecordListVisible && (dialRoute == nil || dialRoute == .saved) {
                    MainTabBar(
                        selectedTab: $selectedTab,
                        accessibilityPrefix: navigationAccessibilityPrefix,
                        onUnavailableTabTap: { tab in
                            if showsMyProfilePreview && tab == .profile {
                                selectedTab = .profile
                            } else {
                                showUnavailableNotice(for: tab)
                            }
                        },
                        onSelectedRecordsTap: { showDialRoute(nil) },
                        onSelectedPetsTap: showsCreatureWheelPreview
                            ? {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    showsWheelListPreview = true
                                }
                            }
                            : nil
                    )
                    .padding(.horizontal, 24)
                    .offset(y: geometry.safeAreaInsets.bottom - 24)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .onChange(of: selectedTab) { _, tab in
            if tab != .records { dialRoute = nil }
        }
        .fullScreenCover(isPresented: $isRegistrationPresented) {
            RegistrationView()
        }
        .fullScreenCover(isPresented: $isCreatureDetailPresented) {
            CreatureDetailSamplePreviewHost(onClose: { isCreatureDetailPresented = false })
        }
        .alert("준비 중", isPresented: $isUnavailableNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(unavailableNoticeMessage)
        }
        .preferredColorScheme(.light)
    }

    private func showUnavailableNotice(for tab: MainTab) {
        switch tab {
        case .pets:
            unavailableNoticeMessage = "개체 목록 화면은 준비 중이에요."
        case .profile:
            unavailableNoticeMessage = "마이 화면은 준비 중이에요."
        case .habitat, .records:
            return
        }
        isUnavailableNoticePresented = true
    }

    private func showCareDialDestinationNotice(_ destination: CareDialDestination) {
        unavailableNoticeMessage = destination.noticeMessage
        isUnavailableNoticePresented = true
    }

    private func showRecordList() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isRecordListVisible = true
        }
    }

    private func returnFromRecordList() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isRecordListVisible = false
        }
    }

    private func showCareCalendar(from origin: CareCalendarOrigin) {
        careCalendarOrigin = origin
        withAnimation(.easeInOut(duration: 0.18)) {
            isCareCalendarVisible = true
        }
    }

    private func returnFromCareCalendar() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isCareCalendarVisible = false
            isCareWeeklyVisible = careCalendarOrigin == .weekly
        }
    }

    private func handleCareDialDestination(_ destination: CareDialDestination) {
        switch destination {
        case .week:
            withAnimation(.easeInOut(duration: 0.18)) {
                isCareWeeklyVisible = true
            }
        case .calendar:
            showCareCalendar(from: .today)
        case .feeding:
            showDialRoute(.feeding)
        }
    }

    @ViewBuilder
    private func dialRouteView(_ route: CareDialRoute) -> some View {
        switch route {
        case .feeding, .feedingNotEaten:
            FeedingDialView(
                startsNotEaten: route == .feedingNotEaten,
                onBack: { showDialRoute(nil) },
                onSave: { showDialRoute(.saved) }
            )
        case .saved:
            CareDialSavedView(
                onCalendarTap: { showCareCalendar(from: .today) },
                onRecordsTap: { showDialRoute(.savedRecords) }
            )
        case .savedRecords:
            RecordListView(onBack: { showDialRoute(.saved) })
        case .weight:
            WeightDialView(onBack: { showDialRoute(nil) }, onSave: { showDialRoute(.saved) })
        }
    }

    private func showDialRoute(_ route: CareDialRoute?) {
        withAnimation(.easeInOut(duration: 0.18)) {
            dialRoute = route
        }
    }

    private enum CareCalendarOrigin {
        case today
        case weekly
    }
}

private struct MainTabBar: View {
    private static let selectedLabel = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x26 / 255)
    private static let selectedIcon = Color(red: 0x6B / 255, green: 0x67 / 255, blue: 0x5E / 255)
    private static let unselectedIcon = Color(red: 0x73 / 255, green: 0x6E / 255, blue: 0x65 / 255)

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var selectedTab: MainTab
    let accessibilityPrefix: String
    let onUnavailableTabTap: (MainTab) -> Void
    let onSelectedRecordsTap: () -> Void
    let onSelectedPetsTap: (() -> Void)?

    private var minimumHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 82 : 54
    }

    var body: some View {
        HStack(spacing: 8) {
            tabButton(.habitat)
            tabButton(.records)
            tabButton(.pets)
            tabButton(.profile)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: 342, minHeight: minimumHeight)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.76), .white.opacity(0.38)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(.white.opacity(0.86), lineWidth: 1)
        }
        .shadow(color: Color(red: 0.24, green: 0.20, blue: 0.16).opacity(0.12), radius: 16, x: 0, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(accessibilityPrefix)
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            switch tab {
            case .habitat:
                selectedTab = tab
            case .records:
                if selectedTab == .records {
                    onSelectedRecordsTap()
                } else {
                    selectedTab = tab
                }
            case .pets:
                if selectedTab == .pets, let onSelectedPetsTap {
                    onSelectedPetsTap()
                } else {
                    selectedTab = .pets
                }
            case .profile:
                onUnavailableTabTap(tab)
            }
        } label: {
            VStack(spacing: 0) {
                Image(tab.icon)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(isSelected ? Self.selectedIcon : Self.unselectedIcon)
                    .accessibilityHidden(true)

                Text(tab.title)
                    .font(.custom("Jua", size: 10, relativeTo: .caption))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isSelected ? Self.selectedLabel : Self.selectedIcon)
            .frame(maxWidth: .infinity, minHeight: 38)
            .background {
                if isSelected {
                    Capsule()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.2), radius: 1.5, x: 1, y: 2)
                }
            }
            .frame(minHeight: 44)
            .contentShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityValue(isSelected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("\(accessibilityPrefix).\(tab.rawValue)")
    }
}

private struct CreatureDetailRecordEmptyPreviewHost: View {
    @State private var isDetailPresented = true

    var body: some View {
        Group {
            if isDetailPresented {
                CreatureDetailRecordEmptyView(onBack: { isDetailPresented = false })
            } else {
                HomeView()
            }
        }
    }
}

private struct CreatureDetailSamplePreviewHost: View {
    var onClose: (() -> Void)? = nil

    private enum Destination {
        case detail
        case edit
        case feeding
        case history
        case weight
        case recordList
        case recordDelete
        case home
    }

    @State private var destination: Destination = .detail
    @State private var isMoltRecordPresented = false
    @State private var isWeightRecordPresented = false
    @State private var isNoticePresented = false
    @State private var noticeTitle = ""
    @State private var noticeMessage = ""

    var body: some View {
        Group {
            switch destination {
            case .detail:
                CreatureDetailRecordEmptyView(
                    onBack: {
                        if let onClose {
                            onClose()
                        } else {
                            destination = .home
                        }
                    },
                    showsSampleContent: true,
                    onNavigate: navigate
                )
            case .edit:
                CreatureEditPreviewView(
                    onBack: { destination = .detail },
                    onCharacterEdit: { showNotice(title: "캐릭터 수정", message: "캐릭터 수정은 준비 중이에요.") },
                    onSave: { destination = .detail },
                    onDeleteConfirmed: { destination = .home }
                )
            case .feeding:
                CreatureDetailFeedingFormView(onBack: { destination = .detail })
            case .history:
                SheddingHistoryView(
                    onBack: { destination = .detail },
                    onRecordShedding: { isMoltRecordPresented = true }
                )
            case .weight:
                WeightTrendView(
                    onBack: { destination = .detail },
                    onRecordWeight: { isWeightRecordPresented = true }
                )
            case .recordList:
                RecordListView(onBack: { destination = .detail })
            case .recordDelete:
                CreatureDetailRecordDeleteView(onBack: { destination = .detail })
            case .home:
                HomeView()
            }
        }
        .fullScreenCover(isPresented: $isMoltRecordPresented) {
            FeedingRecordView(initialRecordIsMolting: true)
        }
        .fullScreenCover(isPresented: $isWeightRecordPresented) {
            FeedingRecordView(initialRecordIsWeight: true)
        }
        .alert(noticeTitle, isPresented: $isNoticePresented) {
            Button("확인", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
        .preferredColorScheme(.light)
    }

    private func navigate(_ route: CreatureDetailPreviewDestination) {
        switch route {
        case .edit:
            destination = .edit
        case .nextFeeding:
            showNotice(title: "급여 주기 설정", message: "급여 주기 화면은 별도 미리보기에서 확인할 수 있어요.")
        case .sheddingHistory:
            destination = .history
        case .weightTrend:
            destination = .weight
        case .feedingRecord:
            destination = .feeding
        case .moltingRecord:
            isMoltRecordPresented = true
        case .recordList:
            destination = .recordList
        case .recordDetail:
            showNotice(title: "기록 상세", message: "선택한 기록 상세 화면은 준비 중이에요.")
        case .deleteRecord:
            destination = .recordDelete
        case .unavailable(let title):
            showNotice(title: "준비 중", message: "\(title)은 준비 중이에요.")
        }
    }

    private func showNotice(title: String, message: String) {
        noticeTitle = title
        noticeMessage = message
        isNoticePresented = true
    }
}

private struct CreatureDetailFeedingPreviewHost: View {
    @State private var isDetailPresented = true
    var startsWithCleaningRecord = false
    var startsWithEnvironmentRecord = false
    var startsWithRefusal = false

    var body: some View {
        Group {
            if isDetailPresented {
                CreatureDetailFeedingFormView(
                    onBack: { isDetailPresented = false },
                    startsWithCleaningRecord: startsWithCleaningRecord,
                    startsWithEnvironmentRecord: startsWithEnvironmentRecord,
                    startsWithRefusal: startsWithRefusal
                )
            } else {
                HomeView()
            }
        }
    }
}

private struct CoolingModePreviewHost: View {
    @State private var isCoolingPreviewPresented = true

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                CreatureDetailFeedingFormView(startsWithRefusal: true)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                if isCoolingPreviewPresented {
                    Color(red: 47.0 / 255, green: 107.0 / 255, blue: 87.0 / 255)
                        .opacity(0.2)
                        .ignoresSafeArea()

                    Color.white
                        .frame(height: 34)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .allowsHitTesting(false)

                    CoolingModePreviewView {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            isCoolingPreviewPresented = false
                        }
                    }
                    .frame(width: geometry.size.width, height: 385, alignment: .top)
                    .transition(.move(edge: .bottom))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea(edges: .bottom)
        .animation(.easeInOut(duration: 0.18), value: isCoolingPreviewPresented)
        .preferredColorScheme(.light)
    }
}

private struct CreatureDetailRecordDeletePreviewHost: View {
    @State private var isDetailPresented = true

    var body: some View {
        Group {
            if isDetailPresented {
                CreatureDetailRecordDeleteView(onBack: { isDetailPresented = false })
            } else {
                HomeView()
            }
        }
    }
}

private struct CreatureDetailHealthWarningPreviewHost: View {
    @State private var isDetailPresented = true

    var body: some View {
        Group {
            if isDetailPresented {
                CreatureDetailRecordDeleteView(
                    onBack: { isDetailPresented = false },
                    showsHealthWarning: true
                )
            } else {
                HomeView()
            }
        }
    }
}

private struct PhotoHealthCheckPreviewHost: View {
    @State private var isShowingScreen = true

    var body: some View {
        Group {
            if isShowingScreen {
                PhotoHealthCheckView(onBack: { isShowingScreen = false })
            } else {
                VStack(spacing: 12) {
                    Text("11-1 · 사진 건강 체크")
                        .font(.custom("Jua", size: 18))
                        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.14))

                    Text("사진과 결과는 Figma 예시예요. 실제 사진 분석과 진료 기록 저장은 동작하지 않아요.")
                        .font(.custom("Jua", size: 12))
                        .foregroundStyle(Color(red: 0.45, green: 0.43, blue: 0.40))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .accessibilityIdentifier("photoHealth.preview.disclosure")

                    Button("다시 열기") {
                        isShowingScreen = true
                    }
                    .font(.custom("Jua", size: 16))
                    .accessibilityIdentifier("photoHealth.preview.reopen")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 250 / 255.0, green: 247 / 255.0, blue: 240 / 255.0))
            }
        }
        .preferredColorScheme(.light)
    }
}


private struct CharacterCreationResultPreviewHost: View {
    private enum Destination {
        case result
        case registration
        case photoAdd
        case creatureDetail
    }

    @State private var destination: Destination = .result

    var body: some View {
        Group {
            switch destination {
            case .result:
                CharacterCreationResultPreview(
                    onClose: { destination = .registration },
                    onSave: { destination = .creatureDetail },
                    onOtherPhoto: { destination = .photoAdd }
                )
            case .registration:
                RegistrationView()
            case .photoAdd:
                RegistrationView(photoSheetInitiallyPresented: true)
            case .creatureDetail:
                CreatureDetailRecordEmptyPreviewHost()
            }
        }
    }
}

private struct CreatureEditPreviewHost: View {
    private enum Destination {
        case edit
        case character
        case detail
        case creatureList
    }

    @State private var destination: Destination = .edit

    var body: some View {
        Group {
            switch destination {
            case .edit:
                CreatureEditPreviewView(
                    onBack: { destination = .creatureList },
                    onCharacterEdit: { destination = .character },
                    onSave: { destination = .detail },
                    onDeleteConfirmed: { destination = .creatureList }
                )
            case .character:
                CharacterCreationResultPreview(
                    onClose: { destination = .edit },
                    onSave: { destination = .detail },
                    onOtherPhoto: { destination = .character }
                )
            case .detail:
                CreatureDetailRecordEmptyView(onBack: { destination = .edit })
            case .creatureList:
                MainTabHostView(initialTab: .pets)
            }
        }
        .preferredColorScheme(.light)
    }
}

private struct WeightTrendPreviewHost: View {
    private enum Destination {
        case trend
        case detail
    }

    @State private var destination: Destination = .trend
    @State private var isWeightRecordPresented = false

    var body: some View {
        Group {
            switch destination {
            case .trend:
                WeightTrendView(
                    onBack: { destination = .detail },
                    onRecordWeight: { isWeightRecordPresented = true }
                )
            case .detail:
                CreatureDetailRecordEmptyView(onBack: { destination = .trend })
            }
        }
        .fullScreenCover(isPresented: $isWeightRecordPresented) {
            FeedingRecordView(initialRecordIsWeight: true)
        }
        .preferredColorScheme(.light)
    }
}

private struct SheddingHistoryPreviewHost: View {
    private enum Destination {
        case history
        case detail
    }

    @State private var destination: Destination = .history
    @State private var isMoltRecordPresented = false

    var body: some View {
        Group {
            switch destination {
            case .history:
                SheddingHistoryView(
                    onBack: { destination = .detail },
                    onRecordShedding: { isMoltRecordPresented = true }
                )
            case .detail:
                CreatureDetailRecordEmptyView(onBack: { destination = .history })
            }
        }
        .fullScreenCover(isPresented: $isMoltRecordPresented) {
            FeedingRecordView(initialRecordIsMolting: true)
        }
        .preferredColorScheme(.light)
    }
}


private struct FeedingCycleSettingsPreviewHost: View {
    @State private var isSettingsPresented = true
    @State private var showsTimePicker = false
    @State private var reminderTime = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2026, month: 10, day: 20, hour: 20)
    ) ?? .now

    var body: some View {
        ZStack {
            CreatureDetailRecordEmptyView(onBack: {})
            if isSettingsPresented {
                FeedingCycleSettingsView(
                    onClose: { isSettingsPresented = false },
                    onSave: { isSettingsPresented = false },
                    isTimePickerPresented: showsTimePicker,
                    onReminderTimeTap: { showsTimePicker = true },
                    reminderTime: $reminderTime
                )
            }
        }
        .sheet(isPresented: $showsTimePicker) {
            VStack(spacing: 8) {
                HStack {
                    Text("알림 시간").font(.custom("Jua", size: 14, relativeTo: .headline))
                    Spacer()
                    Button("완료") { showsTimePicker = false }
                        .font(.custom("Jua", size: 13, relativeTo: .body))
                        .accessibilityIdentifier("cycleSettings.timePicker.done")
                }
                DatePicker("알림 시간", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .accessibilityIdentifier("cycleSettings.timePicker")
            }
            .padding()
            .presentationDetents([.height(300)])
        }
        .preferredColorScheme(.light)
    }
}
#endif
