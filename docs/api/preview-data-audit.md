# Android Mock·Preview 데이터 조사

Dart 190개 파일 중 142개에서 Preview/Mock/예시 표식을 확인했다.
문자열 표식 기반 조사이므로 실제 API 호출 부재의 완전한 증명은 아니다. URLSession/Alamofire/Dio/http/HttpClient/API 경로 검색에서는 앱 통신 구현을 확인하지 못했다.
독립 Preview 진입점과 .preview 생성자에 있는 예시 데이터는 유지하고, 실서비스 Repository/DTO를 Preview에 직접 넣지 않는다. 기존 일반 로그인 흐름을 임의로 인증 성공 처리하지 않는다.

| 파일 | 표식 줄 번호 |
|---|---|
| `android-app/lib/account_management_preview.dart` | 19 |
| `android-app/lib/account_withdrawal_confirmation_preview.dart` | 20 |
| `android-app/lib/account_withdrawal_preview.dart` | 19 |
| `android-app/lib/batch_cleaning_preview.dart` | 19 |
| `android-app/lib/batch_feeding_confirmation_preview.dart` | 17 |
| `android-app/lib/batch_record_selection_preview.dart` | 19, 53, 55, 58 |
| `android-app/lib/care_calendar_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/care_dial_main_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/care_weekly_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/csv_export_preview.dart` | 41 |
| `android-app/lib/data_photo_settings_preview.dart` | 19 |
| `android-app/lib/feeding_cycle_settings_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/feeding_refusal_preview.dart` | 11, 45, 55 |
| `android-app/lib/habitat_decoration_preview.dart` | 19 |
| `android-app/lib/health_alerts_preview.dart` | 17 |
| `android-app/lib/health_environment_preview.dart` | 19 |
| `android-app/lib/health_photo_check_preview.dart` | 19 |
| `android-app/lib/health_photo_check_result_preview.dart` | 19 |
| `android-app/lib/health_vet_visits_preview.dart` | 19 |
| `android-app/lib/home_first_visit_preview.dart` | 19 |
| `android-app/lib/inquiry_preview.dart` | 19 |
| `android-app/lib/logout_confirmation_preview.dart` | 16, 27, 58, 68, 229, 285, 307 |
| `android-app/lib/main.dart` | 32, 42 |
| `android-app/lib/notices_preview.dart` | 19 |
| `android-app/lib/notice_detail_preview.dart` | 19 |
| `android-app/lib/notification_permission_off_preview.dart` | 19 |
| `android-app/lib/notification_settings_preview.dart` | 19 |
| `android-app/lib/notification_time_preview.dart` | 19 |
| `android-app/lib/pet_character_ai_result_preview.dart` | 21 |
| `android-app/lib/pet_character_detection_failure_preview.dart` | 21 |
| `android-app/lib/pet_character_generation_preview.dart` | 21 |
| `android-app/lib/pet_detail_feeding_expanded_preview.dart` | 39, 42, 51 |
| `android-app/lib/pet_detail_feeding_refusal_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/pet_detail_health_warning_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/pet_detail_main_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/pet_detail_record_delete_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/pet_hatching_date_preview.dart` | 19 |
| `android-app/lib/pet_info_edit_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/pet_list_empty_preview.dart` | 20 |
| `android-app/lib/pet_list_error_preview.dart` | 19 |
| `android-app/lib/pet_list_loading_preview.dart` | 20 |
| `android-app/lib/pet_list_overview_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/pet_list_wheel_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/pet_photo_add_preview.dart` | 19 |
| `android-app/lib/pet_registration_complete_preview.dart` | 21 |
| `android-app/lib/privacy_policy_preview.dart` | 19 |
| `android-app/lib/profile_edit_preview.dart` | 19 |
| `android-app/lib/profile_preview.dart` | 19 |
| `android-app/lib/records_list_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/record_edit_preview.dart` | 39, 42, 51, 58 |
| `android-app/lib/record_pet_picker_preview.dart` | 11, 22, 57, 67, 95, 97, 101, 102, 106 |
| `android-app/lib/record_saved_preview.dart` | 41, 51 |
| `android-app/lib/registration_validation_preview.dart` | 39, 42, 51 |
| `android-app/lib/terrarium_theme_preview.dart` | 19 |
| `android-app/lib/today_tasks_all_done_preview.dart` | 19 |
| `android-app/lib/today_tasks_preview.dart` | 19 |
| `android-app/lib/ui_preview.dart` | 87, 91 |
| `android-app/lib/vet_pdf_report_preview.dart` | 41 |
| `android-app/lib/vet_visit_record_preview.dart` | 19 |
| `android-app/lib/warning_units_preview.dart` | 19 |
| `android-app/lib/widgets_lockscreen_preview.dart` | 39, 42, 51, 59 |
| `android-app/lib/features/design_system_preview/design_system_preview_screen.dart` | 20 |
| `android-app/lib/features/ui_preview/ui_preview_catalog.dart` | 155, 169, 174, 179, 184, 206, 287, 292, 297, 302, 308, 317, 322, 327, 332, 338, 343, 349, 354, 359, 366, 375, 389, 399, 404, 409, 414, 425, 437, 442, 448, 481, 486, 491, 496, 501, 512, 517, 522, 528, 534, 539, 544, 550, 555, 560, 565, 570, 575, 580, 585, 590, 595, 600, 605, 610, 615, 620, 625, 630, 635, 640, 645, 652, 661 |
| `android-app/lib/features/widgets/presentation/widgets_lockscreen_screen.dart` | 22, 187 |
| `android-app/lib/features/records/presentation/care_calendar_screen.dart` | 19, 45, 322, 370 |
| `android-app/lib/features/records/presentation/care_dial_main_screen.dart` | 81, 86, 368 |
| `android-app/lib/features/records/presentation/care_fed_screen.dart` | 13, 24, 34, 41, 51, 78, 146, 340, 827, 856 |
| `android-app/lib/features/records/presentation/care_weekly_screen.dart` | 77, 82, 154 |
| `android-app/lib/features/records/presentation/feeding_dial_screen.dart` | 12, 23, 33, 40, 50, 285 |
| `android-app/lib/features/records/presentation/feeding_record_preview_screen.dart` | 45 |
| `android-app/lib/features/records/presentation/feeding_record_sheet.dart` | 50, 161, 241, 315, 361 |
| `android-app/lib/features/records/presentation/not_eaten_screen.dart` | 12, 23, 33, 40, 50, 294 |
| `android-app/lib/features/records/presentation/records_list_screen.dart` | 83, 266 |
| `android-app/lib/features/records/presentation/record_edit_screen.dart` | 40, 64, 368 |
| `android-app/lib/features/records/presentation/record_saved_preview_screen.dart` | 10, 30, 32, 74 |
| `android-app/lib/features/records/presentation/shedding_record_sheet.dart` | 83, 132, 240, 265 |
| `android-app/lib/features/records/presentation/weight_dial_screen.dart` | 13, 24, 34, 41, 51, 356 |
| `android-app/lib/features/records/presentation/weight_record_sheet.dart` | 103, 104, 129, 236 |
| `android-app/lib/features/profile/presentation/account_management_screen.dart` | 16, 23, 33, 40, 46, 94, 167 |
| `android-app/lib/features/profile/presentation/account_withdrawal_screen.dart` | 13, 28, 38, 47, 57 |
| `android-app/lib/features/profile/presentation/csv_export_sheet.dart` | 11, 24, 34, 283 |
| `android-app/lib/features/profile/presentation/data_photo_settings_screen.dart` | 15, 27, 37, 45, 55, 200, 440 |
| `android-app/lib/features/profile/presentation/inquiry_screen.dart` | 13, 20, 30, 37, 43, 348 |
| `android-app/lib/features/profile/presentation/notices_screen.dart` | 14, 57, 67, 74, 83 |
| `android-app/lib/features/profile/presentation/notice_detail_screen.dart` | 13, 25, 35, 42, 51, 96 |
| `android-app/lib/features/profile/presentation/notification_settings_screen.dart` | 14, 16, 31, 45, 55, 65, 387 |
| `android-app/lib/features/profile/presentation/notification_time_preview_screen.dart` | 13, 25, 35, 98, 238 |
| `android-app/lib/features/profile/presentation/privacy_policy_screen.dart` | 13, 26, 36, 43, 52 |
| `android-app/lib/features/profile/presentation/profile_edit_screen.dart` | 13, 25, 35, 42, 51, 90, 218 |
| `android-app/lib/features/profile/presentation/profile_screen.dart` | 24, 36, 46, 53, 62, 115, 127, 301 |
| `android-app/lib/features/profile/presentation/terrarium_theme_screen.dart` | 13, 25, 35, 42, 51, 251, 346 |
| `android-app/lib/features/profile/presentation/vet_pdf_report_screen.dart` | 13, 25, 35, 42, 51, 185, 192, 248, 334 |
| `android-app/lib/features/profile/presentation/warning_units_screen.dart` | 13, 25, 35, 42, 51 |
| `android-app/lib/features/planning/presentation/schedule_add_screen.dart` | 12, 23, 33, 40, 50, 87, 355, 407 |
| `android-app/lib/features/planning/presentation/schedule_inventory_screen.dart` | 12, 23, 33, 40, 50 |
| `android-app/lib/features/pets/presentation/cleaning_stool_screen.dart` | 11, 22, 32, 39, 49, 286 |
| `android-app/lib/features/pets/presentation/cooling_mode_screen.dart` | 11, 22, 32, 39, 49, 351, 480, 558 |
| `android-app/lib/features/pets/presentation/environment_record_screen.dart` | 11, 22, 32, 39, 49, 328, 539 |
| `android-app/lib/features/pets/presentation/feeding_cycle_settings_screen.dart` | 309, 339, 345 |
| `android-app/lib/features/pets/presentation/pet_character_ai_result_screen.dart` | 18, 22, 32, 143, 159, 195, 253 |
| `android-app/lib/features/pets/presentation/pet_character_detection_failure_screen.dart` | 21, 25, 26, 35, 39, 221, 282, 292, 317, 338 |
| `android-app/lib/features/pets/presentation/pet_character_generation_screen.dart` | 19, 21, 30, 147, 192, 281, 321 |
| `android-app/lib/features/pets/presentation/pet_delete_screen.dart` | 13, 24, 34, 41, 51, 136, 250, 530, 551, 702 |
| `android-app/lib/features/pets/presentation/pet_detail_empty_screen.dart` | 12, 23, 33, 40, 50, 103, 589, 626 |
| `android-app/lib/features/pets/presentation/pet_detail_feeding_refusal_screen.dart` | 18, 289, 426, 466 |
| `android-app/lib/features/pets/presentation/pet_detail_health_warning_screen.dart` | 26, 88, 104, 193, 210 |
| `android-app/lib/features/pets/presentation/pet_detail_main_screen.dart` | 28, 49, 359 |
| `android-app/lib/features/pets/presentation/pet_detail_record_delete_screen.dart` | 19, 37, 133 |
| `android-app/lib/features/pets/presentation/pet_info_edit_screen.dart` | 6 |
| `android-app/lib/features/pets/presentation/pet_list_empty_screen.dart` | 18, 21, 30 |
| `android-app/lib/features/pets/presentation/pet_list_error_screen.dart` | 14, 15, 29, 32, 41, 473 |
| `android-app/lib/features/pets/presentation/pet_list_loading_screen.dart` | 15, 22, 32, 74, 187 |
| `android-app/lib/features/pets/presentation/pet_list_overview_screen.dart` | 18, 89 |
| `android-app/lib/features/pets/presentation/pet_list_wheel_screen.dart` | 77, 103, 152, 296, 392 |
| `android-app/lib/features/pets/presentation/pet_photo_add_sheet.dart` | 17, 45, 73 |
| `android-app/lib/features/pets/presentation/pet_registration_complete_screen.dart` | 36, 39, 49, 114, 211, 235 |
| `android-app/lib/features/pets/presentation/pet_registration_screen.dart` | 211 |
| `android-app/lib/features/pets/presentation/pet_species_picker_sheet.dart` | 43 |
| `android-app/lib/features/pets/presentation/shedding_history_screen.dart` | 12, 23, 33, 40, 50, 87, 275 |
| `android-app/lib/features/pets/presentation/weight_trend_screen.dart` | 12, 23, 33, 40, 50, 84, 429 |
| `android-app/lib/features/notifications/presentation/notification_screen.dart` | 17 |
| `android-app/lib/features/home/presentation/batch_cleaning_screen.dart` | 13, 14, 26, 36, 43, 63 |
| `android-app/lib/features/home/presentation/batch_feeding_confirmation_screen.dart` | 11, 22, 32, 39, 56, 105 |
| `android-app/lib/features/home/presentation/batch_record_selection_screen.dart` | 14, 26, 36, 43, 134, 414 |
| `android-app/lib/features/home/presentation/home_screen.dart` | 22, 164 |
| `android-app/lib/features/home/presentation/today_tasks_all_done_screen.dart` | 14, 26, 36, 43, 62, 175, 302, 382, 385 |
| `android-app/lib/features/home/presentation/today_tasks_screen.dart` | 14, 26, 36, 43, 145, 154, 339, 410 |
| `android-app/lib/features/health/presentation/health_alerts_screen.dart` | 12, 28, 38, 45, 55, 381, 387 |
| `android-app/lib/features/health/presentation/health_environment_screen.dart` | 14, 27, 37, 44, 67, 369, 476, 504, 564 |
| `android-app/lib/features/health/presentation/health_photo_check_result_screen.dart` | 14, 28, 38, 45, 94, 328, 376 |
| `android-app/lib/features/health/presentation/health_photo_check_screen.dart` | 14, 15, 16, 29, 39, 46, 64, 470 |
| `android-app/lib/features/health/presentation/health_vet_visits_screen.dart` | 14, 16, 28, 38, 45, 63, 154, 399 |
| `android-app/lib/features/health/presentation/vet_visit_record_screen.dart` | 13, 14, 26, 36, 43, 63, 322, 323, 347 |
| `android-app/lib/features/habitat/presentation/cohabitation_screen.dart` | 11, 22, 32, 39, 49, 248 |
| `android-app/lib/features/habitat/presentation/habitat_decoration_screen.dart` | 14, 27, 37, 44, 64, 286, 411, 474, 527, 552 |
| `android-app/lib/features/habitat/presentation/item_purchase_screen.dart` | 12, 23, 33, 40, 50, 85, 194, 249 |
| `android-app/lib/features/habitat/presentation/pet_play_screen.dart` | 11, 22, 32, 39, 49, 76, 258 |
| `android-app/lib/features/habitat/presentation/photo_theme_screen.dart` | 11, 22, 32, 39, 49, 80, 312, 394 |
| `android-app/lib/features/guide/presentation/husbandry_guide_screen.dart` | 11, 22, 32, 39, 49 |
| `android-app/lib/features/growth/presentation/growth_album_screen.dart` | 11, 22, 32, 39, 49, 291 |
| `android-app/lib/features/breeding/presentation/breeding_record_screen.dart` | 12, 23, 33, 40, 50, 82 |
| `android-app/lib/features/auth/presentation/privacy_consent_sheet.dart` | 41, 122, 123, 137, 253 |
