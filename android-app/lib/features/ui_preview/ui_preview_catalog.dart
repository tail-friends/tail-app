import 'package:flutter/material.dart';
import 'ui_preview_overlay_host.dart';
import '../profile/presentation/account_management_screen.dart'
    as account_management_screen;
import '../profile/presentation/account_withdrawal_confirmation_dialog.dart'
    as account_withdrawal_confirmation_dialog;
import '../profile/presentation/account_withdrawal_screen.dart'
    as account_withdrawal_screen;
import '../home/presentation/batch_cleaning_screen.dart'
    as batch_cleaning_screen;
import '../home/presentation/batch_feeding_confirmation_screen.dart'
    as batch_feeding_confirmation_screen;
import '../home/presentation/batch_record_selection_screen.dart'
    as batch_record_selection_screen;
import '../breeding/presentation/breeding_record_screen.dart'
    as breeding_record_screen;
import '../records/presentation/care_calendar_screen.dart'
    as care_calendar_screen;
import '../records/presentation/care_dial_main_screen.dart'
    as care_dial_main_screen;
import '../records/presentation/care_fed_screen.dart' as care_fed_screen;
import '../records/presentation/care_weekly_screen.dart' as care_weekly_screen;
import '../pets/presentation/cleaning_stool_screen.dart'
    as cleaning_stool_screen;
import '../habitat/presentation/cohabitation_screen.dart'
    as cohabitation_screen;
import '../pets/presentation/cooling_mode_screen.dart' as cooling_mode_screen;
import '../profile/presentation/csv_export_sheet.dart' as csv_export_sheet;
import '../profile/presentation/data_photo_settings_screen.dart'
    as data_photo_settings_screen;
import '../pets/presentation/environment_record_screen.dart'
    as environment_record_screen;
import '../pets/presentation/feeding_cycle_settings_screen.dart'
    as feeding_cycle_settings_screen;
import '../records/presentation/feeding_dial_screen.dart'
    as feeding_dial_screen;
import '../records/presentation/feeding_record_preview_screen.dart'
    as feeding_record_preview_screen;
import '../growth/presentation/growth_album_screen.dart' as growth_album_screen;
import '../habitat/presentation/habitat_decoration_screen.dart'
    as habitat_decoration_screen;
import '../health/presentation/health_alerts_screen.dart'
    as health_alerts_screen;
import '../health/presentation/health_environment_screen.dart'
    as health_environment_screen;
import '../health/presentation/health_photo_check_result_screen.dart'
    as health_photo_check_result_screen;
import '../health/presentation/health_photo_check_screen.dart'
    as health_photo_check_screen;
import '../health/presentation/health_vet_visits_screen.dart'
    as health_vet_visits_screen;
import '../home/presentation/home_screen.dart' as home_screen;
import '../guide/presentation/husbandry_guide_screen.dart'
    as husbandry_guide_screen;
import '../profile/presentation/inquiry_screen.dart' as inquiry_screen;
import '../habitat/presentation/item_purchase_screen.dart'
    as item_purchase_screen;
import '../auth/presentation/login_screen.dart' as login_screen;
import '../profile/presentation/logout_confirmation_dialog.dart'
    as logout_confirmation_dialog;
import '../records/presentation/not_eaten_screen.dart' as not_eaten_screen;
import '../profile/presentation/notice_detail_screen.dart'
    as notice_detail_screen;
import '../profile/presentation/notices_screen.dart' as notices_screen;
import '../notifications/presentation/notification_screen.dart'
    as notification_screen;
import '../profile/presentation/notification_settings_screen.dart'
    as notification_settings_screen;
import '../profile/presentation/notification_time_preview_screen.dart'
    as notification_time_preview_screen;
import '../pets/presentation/pet_character_ai_result_screen.dart'
    as pet_character_ai_result_screen;
import '../pets/presentation/pet_character_detection_failure_screen.dart'
    as pet_character_detection_failure_screen;
import '../pets/presentation/pet_character_generation_screen.dart'
    as pet_character_generation_screen;
import '../pets/presentation/pet_delete_screen.dart' as pet_delete_screen;
import '../pets/presentation/pet_detail_empty_screen.dart'
    as pet_detail_empty_screen;
import '../pets/presentation/pet_detail_feeding_refusal_screen.dart'
    as pet_detail_feeding_refusal_screen;
import '../pets/presentation/pet_detail_health_warning_screen.dart'
    as pet_detail_health_warning_screen;
import '../pets/presentation/pet_detail_main_screen.dart'
    as pet_detail_main_screen;
import '../pets/presentation/pet_detail_record_delete_screen.dart'
    as pet_detail_record_delete_screen;
import '../pets/presentation/pet_hatching_date_sheet.dart'
    as pet_hatching_date_sheet;
import '../pets/presentation/pet_info_edit_screen.dart' as pet_info_edit_screen;
import '../pets/presentation/pet_list_empty_screen.dart'
    as pet_list_empty_screen;
import '../pets/presentation/pet_list_error_screen.dart'
    as pet_list_error_screen;
import '../pets/presentation/pet_list_loading_screen.dart'
    as pet_list_loading_screen;
import '../pets/presentation/pet_list_overview_screen.dart'
    as pet_list_overview_screen;
import '../pets/presentation/pet_list_wheel_screen.dart'
    as pet_list_wheel_screen;
import '../habitat/presentation/pet_play_screen.dart' as pet_play_screen;
import '../pets/presentation/pet_registration_complete_screen.dart'
    as pet_registration_complete_screen;
import '../pets/presentation/pet_registration_screen.dart'
    as pet_registration_screen;
import '../pets/presentation/pet_species_picker_sheet.dart'
    as pet_species_picker_sheet;
import '../habitat/presentation/photo_theme_screen.dart' as photo_theme_screen;
import '../auth/presentation/privacy_consent_sheet.dart'
    as privacy_consent_sheet;
import '../profile/presentation/privacy_policy_screen.dart'
    as privacy_policy_screen;
import '../profile/presentation/profile_edit_screen.dart'
    as profile_edit_screen;
import '../profile/presentation/profile_screen.dart' as profile_screen;
import '../records/presentation/record_edit_screen.dart' as record_edit_screen;
import '../records/presentation/record_pet_picker_sheet.dart'
    as record_pet_picker_sheet;
import '../records/presentation/record_saved_preview_screen.dart'
    as record_saved_preview_screen;
import '../records/presentation/records_list_screen.dart'
    as records_list_screen;
import '../planning/presentation/schedule_add_screen.dart'
    as schedule_add_screen;
import '../planning/presentation/schedule_inventory_screen.dart'
    as schedule_inventory_screen;
import '../pets/presentation/shedding_history_screen.dart'
    as shedding_history_screen;
import '../auth/presentation/terms_preview_screen.dart' as terms_preview_screen;
import '../profile/presentation/terrarium_theme_screen.dart'
    as terrarium_theme_screen;
import '../home/presentation/today_tasks_all_done_screen.dart'
    as today_tasks_all_done_screen;
import '../home/presentation/today_tasks_screen.dart' as today_tasks_screen;
import '../profile/presentation/vet_pdf_report_screen.dart'
    as vet_pdf_report_screen;
import '../health/presentation/vet_visit_record_screen.dart'
    as vet_visit_record_screen;
import '../profile/presentation/warning_units_screen.dart'
    as warning_units_screen;
import '../records/presentation/weight_dial_screen.dart' as weight_dial_screen;
import '../pets/presentation/weight_trend_screen.dart' as weight_trend_screen;
import '../widgets/presentation/widgets_lockscreen_screen.dart'
    as widgets_lockscreen_screen;

class UiPreviewEntry {
  const UiPreviewEntry(this.id, this.title, this.builder);
  final String id, title;
  final WidgetBuilder builder;
}

// Explicit presentation catalog, never a server model or app authentication route.
final List<UiPreviewEntry> uiPreviewCatalog = List.unmodifiable([
  UiPreviewEntry('01', '로그인', (_) => const login_screen.LoginScreen()),
  UiPreviewEntry('02', '홈', (_) => const home_screen.HomeScreen.preview()),
  UiPreviewEntry(
    '03',
    '개체 등록',
    (_) => const pet_registration_screen.PetRegistrationScreen(),
  ),
  UiPreviewEntry(
    '04',
    '기록 추가',
    (_) => const feeding_record_preview_screen.FeedingRecordPreviewScreen(),
  ),
  UiPreviewEntry(
    '05',
    '개체 상세',
    (_) => const pet_detail_main_screen.PetDetailMainScreen.preview(),
  ),
  UiPreviewEntry(
    '06',
    '개체 목록 · 휠 보기',
    (_) => const pet_list_wheel_screen.PetListWheelScreen.preview(),
  ),
  UiPreviewEntry(
    '07',
    '케어 다이얼',
    (_) => const care_dial_main_screen.CareDialMainScreen.preview(),
  ),
  UiPreviewEntry(
    '06-0',
    '개체 목록',
    (_) => const pet_list_overview_screen.PetListOverviewScreen.preview(),
  ),
  UiPreviewEntry(
    '04-4',
    '기록 추가 · 안 먹음',
    (_) => const feeding_record_preview_screen.FeedingRecordPreviewScreen(
      initiallyRefused: true,
    ),
  ),
  UiPreviewEntry(
    '01-1',
    '개인정보 동의',
    (_) => const privacy_consent_sheet.PrivacyConsentPreviewScreen(),
  ),
  UiPreviewEntry(
    '02-0',
    '홈 · 첫 방문',
    (_) => const home_screen.HomeScreen.firstVisitPreview(),
  ),
  UiPreviewEntry(
    '02-1',
    '알림',
    (_) => const notification_screen.NotificationScreen.preview(),
  ),
  UiPreviewEntry(
    '01-2',
    '이용약관',
    (_) => const terms_preview_screen.TermsPreviewScreen(),
  ),
  UiPreviewEntry(
    '03-1',
    '사진 추가',
    (_) =>
        const pet_registration_screen.PetRegistrationScreen.photoAddPreview(),
  ),
  UiPreviewEntry(
    '03-2',
    '캐릭터 생성 중',
    (_) => const pet_character_generation_screen.PetCharacterGenerationScreen(),
  ),
  UiPreviewEntry(
    '03-3',
    '캐릭터 만들기 · AI 결과',
    (_) => const pet_character_ai_result_screen.PetCharacterAiResultScreen(),
  ),
  UiPreviewEntry(
    '03-4',
    '종 선택',
    (_) => UiPreviewOverlayHost(
      background: const pet_registration_screen.PetRegistrationScreen(),
      show: (c) async {
        await pet_species_picker_sheet.showPetSpeciesPicker(
          context: c,
          initialValue: '레오파드 게코',
        );
      },
    ),
  ),
  UiPreviewEntry(
    '03-5',
    '날짜 선택',
    (_) =>
        const pet_registration_screen.PetRegistrationScreen.hatchingDatePreview(),
  ),
  UiPreviewEntry(
    '03-6',
    '등록 완료',
    (_) => const pet_registration_complete_screen.PetRegistrationCompleteScreen(
      data: pet_registration_complete_screen.PetRegistrationCompleteData(
        name: '욱이',
        speciesLabel: '레오파드 게코',
        genderLabel: '수컷',
        hatchingDate: pet_hatching_date_sheet.HatchingDateSelection(
          year: 2024,
          month: 7,
          day: 12,
        ),
        feedingCycleDays: 4,
      ),
    ),
  ),
  UiPreviewEntry(
    '04-1',
    '기록 추가 · 탈피',
    (_) => const feeding_record_preview_screen.FeedingRecordPreviewScreen(
      initialRecordType: 1,
    ),
  ),
  UiPreviewEntry(
    '04-2',
    '기록 추가 · 체중',
    (_) => const feeding_record_preview_screen.FeedingRecordPreviewScreen(
      initialRecordType: 2,
    ),
  ),
  UiPreviewEntry(
    '04-3',
    '저장 완료',
    (_) => const record_saved_preview_screen.RecordSavedPreviewScreen(),
  ),
  UiPreviewEntry(
    '08',
    '기록 전체',
    (_) => const records_list_screen.RecordsListScreen.preview(),
  ),
  UiPreviewEntry(
    '08-1',
    '기록 수정',
    (_) => const record_edit_screen.RecordEditScreen.preview(),
  ),
  UiPreviewEntry(
    '07-1',
    '케어 · 주간',
    (_) => const care_weekly_screen.CareWeeklyScreen.preview(),
  ),
  UiPreviewEntry(
    '07-2',
    '캘린더',
    (_) => const care_calendar_screen.CareCalendarScreen.preview(),
  ),
  UiPreviewEntry(
    '08-3',
    '친구 선택',
    (_) => UiPreviewOverlayHost(
      background: const records_list_screen.RecordsListScreen.preview(),
      show: (c) async {
        await record_pet_picker_sheet.showRecordPetPickerPreviewSheet(c);
      },
    ),
  ),
  UiPreviewEntry(
    '05-1',
    '개체 수정',
    (_) => const pet_info_edit_screen.PetInfoEditScreen.preview(),
  ),
  UiPreviewEntry(
    '05-2',
    '개체 삭제 확인',
    (_) => const pet_delete_screen.PetDeleteScreen.preview(),
  ),
  UiPreviewEntry(
    '05-3',
    '체중 추이',
    (_) => const weight_trend_screen.WeightTrendScreen.preview(),
  ),
  UiPreviewEntry(
    '05-4',
    '탈피 기록',
    (_) => const shedding_history_screen.SheddingHistoryScreen.preview(),
  ),
  UiPreviewEntry(
    '05-5',
    '급여 주기 설정',
    (_) =>
        const feeding_cycle_settings_screen.FeedingCycleSettingsScreen.preview(),
  ),
  UiPreviewEntry(
    '09',
    '마이',
    (_) => const profile_screen.ProfileScreen.preview(),
  ),
  UiPreviewEntry(
    '09-1',
    '알림 설정',
    (_) =>
        const notification_settings_screen.NotificationSettingsScreen.preview(),
  ),
  UiPreviewEntry(
    '09-2',
    '사육장 테마',
    (_) => const terrarium_theme_screen.TerrariumThemeScreen.preview(),
  ),
  UiPreviewEntry(
    '09-3',
    '계정 관리',
    (_) => const account_management_screen.AccountManagementScreen.preview(),
  ),
  UiPreviewEntry(
    '09-4',
    '로그아웃 확인',
    (_) => UiPreviewOverlayHost(
      background:
          const account_management_screen.AccountManagementScreen.preview(),
      show: (c) async {
        await logout_confirmation_dialog.showLogoutConfirmationDialog(c);
      },
    ),
  ),
  UiPreviewEntry(
    '09-5',
    '회원 탈퇴',
    (_) => account_withdrawal_screen.AccountWithdrawalScreen.preview(
      confirmPreview: (c) async =>
          await account_withdrawal_confirmation_dialog
              .showAccountWithdrawalConfirmationDialog(c) ==
          account_withdrawal_confirmation_dialog
              .AccountWithdrawalConfirmationResult
              .confirm,
    ),
  ),
  UiPreviewEntry(
    '09-6',
    '탈퇴 최종 확인',
    (_) => UiPreviewOverlayHost(
      background:
          const account_withdrawal_screen.AccountWithdrawalScreen.preview(),
      show: (c) async {
        await account_withdrawal_confirmation_dialog
            .showAccountWithdrawalConfirmationDialog(c);
      },
    ),
  ),
  UiPreviewEntry(
    '09-7',
    '공지사항',
    (_) => const notices_screen.NoticesScreen.preview(),
  ),
  UiPreviewEntry(
    '09-8',
    '문의하기',
    (_) => const inquiry_screen.InquiryScreen.preview(),
  ),
  UiPreviewEntry(
    '09-9',
    '개인정보 처리방침',
    (_) => const privacy_policy_screen.PrivacyPolicyScreen.preview(),
  ),
  UiPreviewEntry(
    '09-10',
    '프로필 편집',
    (_) => const profile_edit_screen.ProfileEditScreen.preview(),
  ),
  UiPreviewEntry(
    '09-12',
    '알림 시간',
    (_) =>
        const notification_time_preview_screen.NotificationTimePreviewScreen(),
  ),
  UiPreviewEntry(
    '09-13',
    '공지 상세',
    (_) => const notice_detail_screen.NoticeDetailScreen.preview(),
  ),
  UiPreviewEntry(
    '05-a',
    '상세 · 급여 폼 펼침',
    (_) =>
        const pet_detail_feeding_refusal_screen.PetDetailFeedingRefusalScreen.feedingExpandedPreview(),
  ),
  UiPreviewEntry(
    '05-b',
    '상세 · 기록 삭제',
    (_) =>
        const pet_detail_record_delete_screen.PetDetailRecordDeleteScreen.preview(),
  ),
  UiPreviewEntry(
    '05-c',
    '상세 · 기록 없음',
    (_) => const pet_detail_empty_screen.PetDetailEmptyScreen.preview(),
  ),
  UiPreviewEntry(
    '05-d',
    '상세 · 건강 경고',
    (_) =>
        const pet_detail_health_warning_screen.PetDetailHealthWarningScreen.preview(),
  ),
  UiPreviewEntry(
    '06-0a',
    '개체 목록 · 빈 상태',
    (_) => const pet_list_empty_screen.PetListEmptyScreen(),
  ),
  UiPreviewEntry(
    '06-0b',
    '개체 목록 · 로딩',
    (_) => const pet_list_loading_screen.PetListLoadingScreen(),
  ),
  UiPreviewEntry(
    '06-0c',
    '개체 목록 · 오류',
    (_) => const pet_list_error_screen.PetListErrorScreen(),
  ),
  UiPreviewEntry(
    '03-0',
    '등록 · 입력 오류',
    (_) =>
        const pet_registration_screen.PetRegistrationScreen.validationPreview(),
  ),
  UiPreviewEntry(
    '03-7',
    '캐릭터 · 파충류 못 찾음',
    (_) =>
        const pet_character_detection_failure_screen.PetCharacterDetectionFailureScreen(),
  ),
  UiPreviewEntry(
    '05-a2',
    '상세 · 급여 폼 · 안 먹음',
    (_) =>
        const pet_detail_feeding_refusal_screen.PetDetailFeedingRefusalScreen.preview(),
  ),
  UiPreviewEntry(
    '11',
    '건강 관리',
    (_) => const health_alerts_screen.HealthAlertsScreen.preview(),
  ),
  UiPreviewEntry(
    '07-3',
    '급여 기록 · 다이얼',
    (_) => const feeding_dial_screen.FeedingDialScreen.preview(),
  ),
  UiPreviewEntry(
    '07-4',
    '체중 기록 · 다이얼',
    (_) => const weight_dial_screen.WeightDialScreen.preview(),
  ),
  UiPreviewEntry(
    '07-5',
    '케어 다이얼 · 급여 완료',
    (_) => const care_fed_screen.CareFedScreen.preview(),
  ),
  UiPreviewEntry(
    '09-1a',
    '알림 설정 · 권한 꺼짐',
    (_) =>
        const notification_settings_screen.NotificationSettingsScreen.permissionOffPreview(),
  ),
  UiPreviewEntry(
    '07-3a',
    '급여 기록 · 안 먹음',
    (_) => const not_eaten_screen.NotEatenScreen.preview(),
  ),
  UiPreviewEntry(
    '10',
    '오늘 할 일',
    (_) => const today_tasks_screen.TodayTasksScreen.preview(),
  ),
  UiPreviewEntry(
    '10-1',
    '오늘 할 일 · 다 챙김',
    (_) => const today_tasks_all_done_screen.TodayTasksAllDoneScreen.preview(),
  ),
  UiPreviewEntry(
    '10-2',
    '일괄 기록 · 선택',
    (_) =>
        const batch_record_selection_screen.BatchRecordSelectionScreen.preview(),
  ),
  UiPreviewEntry(
    '10-3',
    '일괄 기록 · 확인',
    (_) =>
        const batch_feeding_confirmation_screen.BatchFeedingConfirmationScreen.preview(),
  ),
  UiPreviewEntry(
    '05-e',
    '기록 · 청소·배변',
    (_) => const cleaning_stool_screen.CleaningStoolScreen.preview(),
  ),
  UiPreviewEntry(
    '05-f',
    '기록 · 온습도',
    (_) => const environment_record_screen.EnvironmentRecordScreen.preview(),
  ),
  UiPreviewEntry(
    '11-1',
    '사진 건강 체크',
    (_) =>
        const health_photo_check_result_screen.HealthPhotoCheckResultScreen.preview(),
  ),
  UiPreviewEntry(
    '12',
    '사육장 꾸미기',
    (_) => const habitat_decoration_screen.HabitatDecorationScreen.preview(),
  ),
  UiPreviewEntry(
    '12-1',
    '사진으로 테마 만들기',
    (_) => const photo_theme_screen.PhotoThemeScreen.preview(),
  ),
  UiPreviewEntry(
    '12-2',
    '펫과 놀기',
    (_) => const pet_play_screen.PetPlayScreen.preview(),
  ),
  UiPreviewEntry(
    '14',
    '일정 · 재고',
    (_) => const schedule_inventory_screen.ScheduleInventoryScreen.preview(),
  ),
  UiPreviewEntry(
    '09-14',
    '경고 기준 · 단위',
    (_) => const warning_units_screen.WarningUnitsScreen.preview(),
  ),
  UiPreviewEntry(
    '09-15',
    '데이터 · 사진',
    (_) => const data_photo_settings_screen.DataPhotoSettingsScreen.preview(),
  ),
  UiPreviewEntry(
    '10-4',
    '일괄 기록 · 청소',
    (_) => const batch_cleaning_screen.BatchCleaningScreen.preview(),
  ),
  UiPreviewEntry(
    '11-0',
    '건강 관리 · 사진 체크',
    (_) => const health_photo_check_screen.HealthPhotoCheckScreen.preview(),
  ),
  UiPreviewEntry(
    '11-4',
    '건강 관리 · 온습도',
    (_) => const health_environment_screen.HealthEnvironmentScreen.preview(),
  ),
  UiPreviewEntry(
    '12-4',
    '아이템 구매',
    (_) => const item_purchase_screen.ItemPurchaseScreen.preview(),
  ),
  UiPreviewEntry(
    '14-1',
    '일정 추가',
    (_) => const schedule_add_screen.ScheduleAddScreen.preview(),
  ),
  UiPreviewEntry(
    '05-g',
    '쿨링(휴면) 모드',
    (_) => const cooling_mode_screen.CoolingModeScreen.preview(),
  ),
  UiPreviewEntry(
    '11-2',
    '진료 기록',
    (_) => const vet_visit_record_screen.VetVisitRecordScreen.preview(),
  ),
  UiPreviewEntry(
    '13',
    '성장 앨범',
    (_) => const growth_album_screen.GrowthAlbumScreen.preview(),
  ),
  UiPreviewEntry(
    '15',
    '사육 가이드 · 레오파드 게코',
    (_) => const husbandry_guide_screen.HusbandryGuideScreen.preview(),
  ),
  UiPreviewEntry(
    '16',
    '번식 기록',
    (_) => const breeding_record_screen.BreedingRecordScreen.preview(),
  ),
  UiPreviewEntry(
    '12-3',
    '합사 보기',
    (_) => const cohabitation_screen.CohabitationScreen.preview(),
  ),
  UiPreviewEntry(
    '17',
    '위젯 · 잠금 화면',
    (_) => const widgets_lockscreen_screen.WidgetsLockscreenScreen.preview(),
  ),
  UiPreviewEntry(
    '11-3',
    '건강 관리 · 진료',
    (_) => const health_vet_visits_screen.HealthVetVisitsScreen.preview(),
  ),
  UiPreviewEntry(
    '09-16',
    'CSV 내보내기',
    (_) => UiPreviewOverlayHost(
      background:
          const data_photo_settings_screen.DataPhotoSettingsScreen.preview(),
      show: (c) async {
        await csv_export_sheet.showCsvExportPreviewSheet(c);
      },
    ),
  ),
  UiPreviewEntry(
    '09-17',
    '수의사용 PDF 리포트',
    (_) => const vet_pdf_report_screen.VetPdfReportScreen.preview(),
  ),
]);
