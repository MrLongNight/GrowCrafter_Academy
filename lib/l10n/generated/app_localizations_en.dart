// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_shell_title => 'GrowCrafter Academy';

  @override
  String get home_screen_settings_action => 'Settings';

  @override
  String get menu_subtitle => 'Your game. Your knowledge. Your grow.';

  @override
  String get menu_continue => 'Continue game';

  @override
  String get menu_new_game => 'New game';

  @override
  String get menu_grow_room => 'Enter grow room';

  @override
  String get menu_exit => 'Exit';

  @override
  String get menu_waiting => 'Loading saved game …';

  @override
  String get menu_new_game_confirm_title => 'Start a new game?';

  @override
  String get menu_new_game_confirm_body =>
      'Your existing save will be overwritten. This action cannot be undone.';

  @override
  String get menu_cancel => 'Cancel';

  @override
  String get menu_confirm => 'Start new game';

  @override
  String get intro_skip => 'Skip';

  @override
  String get academy_nav_home => 'Home';

  @override
  String get academy_nav_learning => 'Learning';

  @override
  String get academy_nav_shop => 'Shop';

  @override
  String get academy_nav_diary => 'Diary';

  @override
  String get academy_nav_menu => 'Menu';

  @override
  String get academy_nav_unavailable => 'This section is not available yet.';

  @override
  String academy_shell_coins(int count) {
    return 'Coins: $count';
  }

  @override
  String home_screen_active_plants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active plants',
      one: '$count active plant',
      zero: 'No active plants',
    );
    return '$_temp0';
  }

  @override
  String get settings_screen_title => 'Settings';

  @override
  String get settings_screen_language_label => 'Language';

  @override
  String get settings_screen_language_system => 'System default';

  @override
  String get settings_screen_language_german => 'German';

  @override
  String get settings_screen_language_english => 'English';

  @override
  String game_event_plant_stage_changed(int fromStage, int toStage) {
    return 'Plant stage changed: $fromStage → $toStage';
  }

  @override
  String game_event_plant_died(String cause) {
    return 'Plant died: $cause';
  }

  @override
  String get game_event_death_cause_neglect => 'Neglect';

  @override
  String get game_event_death_cause_root_rot => 'Root rot';

  @override
  String get game_event_death_cause_nutrient_burn => 'Nutrient burn';

  @override
  String get game_event_death_cause_mold => 'Mold';

  @override
  String get game_event_death_cause_heat => 'Heat';

  @override
  String get game_event_death_cause_cold => 'Cold';

  @override
  String get game_event_death_cause_other => 'Unknown cause';

  @override
  String game_event_harvest_ready(double dryWeightGrams, int qualityScore) {
    return 'Harvest ready: $dryWeightGrams g, quality $qualityScore/100';
  }

  @override
  String get game_event_save_failed =>
      'The game could not be saved. Check available storage. Saving will be retried automatically.';

  @override
  String get game_event_save_recovered =>
      'A damaged save was recovered from its backup.';

  @override
  String game_event_offline_summary(
    int realMinutes,
    int simulatedMinutes,
    int coinsEarned,
    int phaseChanges,
    int warnings,
    int deaths,
  ) {
    return 'While you were away: $realMinutes min real time, $simulatedMinutes min simulated, $coinsEarned coins earned, $phaseChanges stage changes, $warnings warnings, $deaths plant losses.';
  }

  @override
  String game_event_surplus_disposed(
    double disposedGrams,
    double remainingGrams,
  ) {
    return '$disposedGrams g of surplus disposed; $remainingGrams g remain.';
  }

  @override
  String get game_event_save_restore_warning_created_at_future =>
      'The save creation time is in the future. Check your device date and time.';

  @override
  String get game_event_save_restore_warning_last_seen_future =>
      'The last play time is in the future. Check your device date and time.';

  @override
  String get game_event_save_restore_warning_invalid_order =>
      'The save timestamps are inconsistent.';

  @override
  String get game_event_boost_expired =>
      'Your time boost expired. The simulation continues at your permanent factor.';

  @override
  String get game_event_clock_moved_backwards =>
      'Your device clock is earlier than the last saved play time. No offline time was applied.';

  @override
  String get game_event_catch_up_capped =>
      'Offline simulation was capped at 60 days.';

  @override
  String get game_event_grow_mode_unlocked => 'Grow mode unlocked.';

  @override
  String get game_event_course_completed => 'Course part completed.';

  @override
  String get game_event_equipment_purchased => 'Equipment or seeds purchased.';

  @override
  String get game_event_seed_planted => 'Seed planted.';

  @override
  String get game_event_plant_care_performed => 'Care action performed.';

  @override
  String get settings_screen_exams_enabled => 'Enable course exams';

  @override
  String get settings_screen_exams_disabled_hint =>
      'When disabled, a course part is completed only after every base section has been opened and marked as understood. Categories already unlocked remain available.';

  @override
  String get home_screen_room_status => 'Grow room status';

  @override
  String get home_screen_tent_missing => 'No tent installed';

  @override
  String get home_screen_tent_installed => 'Tent installed';

  @override
  String get home_screen_installed_equipment => 'Installed equipment';

  @override
  String get home_screen_temperature => 'Room temperature';

  @override
  String get home_screen_humidity => 'Relative humidity';

  @override
  String get home_screen_simulation_time => 'Game time';

  @override
  String get home_screen_speed_factor => 'Time factor';

  @override
  String get home_screen_eyebrow => 'YOUR VIRTUAL GARDEN';

  @override
  String get home_screen_title => 'Your grow room';

  @override
  String get home_screen_description =>
      'Keep an eye on your plants, resources, and progress.';

  @override
  String get home_screen_plants_heading => 'Your plants';

  @override
  String get home_screen_empty_slot_message =>
      'Your next plant will appear here.';

  @override
  String get grow_room_screen_title => 'YOUR GROW ROOM';

  @override
  String grow_room_screen_plant_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants',
      one: '$count plant',
    );
    return '$_temp0';
  }

  @override
  String get grow_room_screen_live_simulation => 'Grow room · Live simulation';

  @override
  String get settings_screen_time_factor_label => 'Simulation speed';

  @override
  String get settings_screen_time_factor_x1 => '1×';

  @override
  String get settings_screen_time_factor_x2 => '2×';

  @override
  String get settings_screen_delete_save => 'Delete saved game';

  @override
  String get settings_screen_delete_save_hint =>
      'Permanently removes the saved game and its backup.';

  @override
  String get settings_screen_delete_save_first =>
      'Are you sure you want to delete your saved game? This cannot be undone.';

  @override
  String get settings_screen_delete_save_final_title =>
      'Confirm permanent deletion';

  @override
  String get settings_screen_delete_save_final_body =>
      'The backup will also be deleted. Recovery will not be possible.';

  @override
  String get settings_screen_delete_save_final_action =>
      'Permanently delete save';

  @override
  String get settings_screen_legal_status => 'Legal status';

  @override
  String settings_screen_legal_status_reviewed_on(String date) {
    return 'Last reviewed on $date';
  }

  @override
  String get settings_screen_legal_status_disclaimer =>
      'This information describes the documented legal status used in the game and is not legal advice. The current statutory text must be checked again before release.';

  @override
  String get harvest_screen_title => 'Harvest & Drying';

  @override
  String get harvest_screen_refresh => 'Sync with simulation time';

  @override
  String get harvest_screen_sync_failed => 'Harvest data could not be updated.';

  @override
  String get harvest_screen_empty =>
      'No harvests yet. Ripe plants can be harvested in the grow room.';

  @override
  String get harvest_screen_pending => 'Harvest waiting for calculation';

  @override
  String get harvest_screen_pending_details =>
      'This older harvest entry no longer contains all calculation inputs.';

  @override
  String get harvest_screen_stage_drying => 'Drying';

  @override
  String get harvest_screen_stage_ready_for_curing => 'Drying complete';

  @override
  String get harvest_screen_stage_curing => 'Curing';

  @override
  String get harvest_screen_stage_stored => 'Stored';

  @override
  String get harvest_screen_stage_spoiled => 'Cannot be processed';

  @override
  String harvest_screen_wet_weight(String grams) {
    return 'Wet weight: $grams g';
  }

  @override
  String harvest_screen_dry_weight(String grams) {
    return 'Current dry weight: $grams g';
  }

  @override
  String harvest_screen_drying_progress(int percent) {
    return 'Drying progress: $percent%';
  }

  @override
  String get harvest_screen_mold_risk =>
      'Excess humidity triggered mold risk. This batch cannot enter curing.';

  @override
  String get harvest_screen_start_curing => 'Move into curing jar';

  @override
  String harvest_screen_curing_days(String days) {
    return 'Curing time: $days days';
  }

  @override
  String get harvest_screen_burp => 'Ventilate jar';

  @override
  String get harvest_screen_finish_curing => 'Finish curing';

  @override
  String get harvest_screen_stored_notice =>
      'The harvest is available in storage.';

  @override
  String get harvest_screen_spoiled_notice =>
      'Drying was marked as failed due to sustained elevated humidity.';

  @override
  String get harvest_screen_harvest_action => 'Harvest';

  @override
  String get harvest_screen_report_title => 'Harvest report';

  @override
  String harvest_screen_report_score(int score, int stars) {
    return 'Quality: $score/100 · $stars stars';
  }

  @override
  String get harvest_screen_recommendations => 'Learning recommendations';

  @override
  String get harvest_screen_component_genetics => 'Genetics';

  @override
  String get harvest_screen_component_care => 'Care';

  @override
  String get harvest_screen_component_timing => 'Harvest timing';

  @override
  String get harvest_screen_component_dry_cure => 'Drying & curing';

  @override
  String get harvest_screen_component_cleanliness => 'Cleanliness';

  @override
  String get harvest_screen_component_equipment => 'Equipment';

  @override
  String get harvest_screen_learn_genetics => 'Genetics basics';

  @override
  String get harvest_screen_learn_care => 'Plant care';

  @override
  String get harvest_screen_learn_timing => 'Recognizing maturity';

  @override
  String get harvest_screen_learn_dry_cure => 'Drying and curing';

  @override
  String get harvest_screen_learn_cleanliness => 'Hygiene and cleanliness';

  @override
  String get harvest_screen_learn_equipment => 'Climate equipment';

  @override
  String get harvest_screen_storage_title => 'Stored amount';

  @override
  String harvest_screen_storage_total(String grams) {
    return 'Total stored: $grams g';
  }

  @override
  String get harvest_screen_storage_legal => 'Within the 50 g limit';

  @override
  String get harvest_screen_storage_admin =>
      'Above the 50 g limit: surplus must be disposed of';

  @override
  String get harvest_screen_storage_criminal =>
      'Above the 60 g threshold: reduce the stored amount immediately';

  @override
  String get harvest_screen_dispose_surplus => 'Dispose of surplus';

  @override
  String get harvest_screen_disposal_title => 'Surplus disposal';

  @override
  String harvest_screen_disposal_body(String grams) {
    return 'Choose how much of each harvest remains in storage. The total must not exceed $grams g.';
  }

  @override
  String get harvest_screen_disposal_confirm => 'Confirm selection';

  @override
  String harvest_screen_disposal_result(String disposed, String remaining) {
    return '$disposed g disposed · $remaining g remain';
  }

  @override
  String get harvest_screen_disposal_invalid =>
      'The selection is invalid or still exceeds the permitted limit.';

  @override
  String get harvest_screen_stage_completed => 'Completed';

  @override
  String get harvest_screen_complete_action => 'Complete harvest';

  @override
  String get harvest_screen_complete_notice =>
      'The grow is complete. The stored amount remains recorded.';

  @override
  String get harvest_screen_stage_disposed => 'Disposed';

  @override
  String get harvest_screen_dispose_waste => 'Dispose of waste';

  @override
  String get harvest_screen_waste_disposed_notice =>
      'The spoiled batch has been marked as waste for disposal.';

  @override
  String get harvest_screen_legal_info_title =>
      'Legal information about possession limits';

  @override
  String harvest_screen_legal_public_limit(String grams) {
    return 'The public possession limit is $grams g of dried plant material.';
  }

  @override
  String harvest_screen_legal_residence_limit(String grams) {
    return 'The residence limit is $grams g of dried plant material in total. Flowers and other dried plant material such as sugar leaves count.';
  }

  @override
  String harvest_screen_legal_criminal_threshold(String grams) {
    return 'More than $grams g at the residence exceeds the criminal threshold. The in-game display is not an individual legal assessment.';
  }

  @override
  String get harvest_screen_legal_disposal =>
      'Surplus must not be passed on and must be destroyed. Specific disposal routes can vary locally; follow local requirements.';

  @override
  String harvest_screen_legal_disclaimer(String date) {
    return 'Legal status date: $date. This information is for the in-game representation only and is not legal advice.';
  }

  @override
  String harvest_screen_disposal_harvest_amount(String number, String grams) {
    return 'Harvest $number · $grams g';
  }

  @override
  String harvest_screen_component_score(String score) {
    return '$score%';
  }

  @override
  String harvest_screen_recommendation_item(String recommendation) {
    return '• $recommendation';
  }

  @override
  String get journal_grow_journal => 'Grow journal';

  @override
  String get journal_no_journal_entries_yet_start =>
      'No journal entries yet. Start your first grow in the grow room.';

  @override
  String journal_climate_plant_timeline(Object p0) {
    return 'Climate & plant timeline ($p0)';
  }

  @override
  String journal_moisture_stress(Object p0, Object p1) {
    return 'Moisture: $p0 % · Stress: $p1 %';
  }

  @override
  String journal_recent_actions(Object p0) {
    return 'Recent actions ($p0)';
  }

  @override
  String get age_gate_growcrafter_academy_is_available_to =>
      'GrowCrafter Academy is available to adults aged 18 or over.';

  @override
  String get age_gate_no_age_information_has_been =>
      'No age information has been saved.';

  @override
  String get age_gate_back => 'Back';

  @override
  String get age_gate_age_confirmation => 'Age confirmation';

  @override
  String get age_gate_this_learning_game_is_intended =>
      'This learning game is intended for adults only. Please confirm that you are at least 18 years old.';

  @override
  String get age_gate_i_am_at_least_18 => 'I am at least 18 years old';

  @override
  String get age_gate_no_i_am_under_18 => 'No, I am under 18';

  @override
  String get age_gate_no_date_of_birth_is =>
      'No date of birth is requested. Only the confirmation and its timestamp are stored.';

  @override
  String get legal_notice_legal_notice => 'Legal notice';

  @override
  String get legal_notice_growcrafter_academy_depicts_a_virtual =>
      'GrowCrafter Academy depicts a virtual scenario in Germany. The rules shown are based on the German Consumer Cannabis Act (KCanG).';

  @override
  String legal_notice_legal_reference_date_for_this(Object p0) {
    return 'Legal reference date for this learning-game version: $p0. Laws can change. Only the currently applicable official rules are authoritative.';
  }

  @override
  String get legal_notice_this_app_is_an_educational =>
      'This app is an educational game, not legal or health advice. It does not encourage unlawful activity and does not replace checking the applicable rules.';

  @override
  String get legal_notice_i_have_read_and_understood =>
      'I have read and understood this notice.';

  @override
  String get legal_notice_continue => 'Continue';

  @override
  String get settings_extra_log_export_saved => 'Log export saved';

  @override
  String get settings_extra_log_export_failed => 'Log export failed';

  @override
  String get settings_extra_backup_import => 'Backup & Import';

  @override
  String get settings_extra_supports_android_auto_backup_manually =>
      'Supports Android Auto Backup · Manually export or import your savegame';

  @override
  String get settings_extra_export_logs => 'Export logs';

  @override
  String get settings_extra_export_local_diagnostic_logs_no =>
      'Export local diagnostic logs. No personal data is collected.';

  @override
  String get settings_extra_app_version => 'App version';

  @override
  String get settings_extra_debug_menu => 'Debug menu';

  @override
  String get settings_extra_available_in_debug_builds_only =>
      'Available in debug builds only';

  @override
  String get backup_dialog_please_paste_a_savegame_json =>
      'Please paste a savegame JSON string first.';

  @override
  String get backup_dialog_savegame_imported_successfully =>
      'Savegame imported successfully.';

  @override
  String get backup_dialog_android_auto_backup_automatically_backs =>
      'Android Auto Backup automatically backs up your local savegame (up to 25 MB) when enabled on your device.';

  @override
  String get backup_dialog_notice_all_coins_are_stored =>
      'Notice: All coins are stored only inside the local savegame. Importing overwrites your current savegame including coins.';

  @override
  String get backup_dialog_export => 'Export';

  @override
  String get backup_dialog_import => 'Import';

  @override
  String get backup_dialog_exported_json => 'Exported JSON:';

  @override
  String get backup_dialog_shareable_file_path => 'Shareable file path:';

  @override
  String get backup_dialog_copied => 'Copied';

  @override
  String get backup_dialog_copy => 'Copy';

  @override
  String get backup_dialog_export_savegame => 'Export savegame';

  @override
  String get backup_dialog_pick_json_file => 'Pick JSON file';

  @override
  String get backup_dialog_savegame_json => 'Savegame JSON';

  @override
  String get backup_dialog_paste_json_here => 'Paste JSON here …';

  @override
  String get backup_dialog_import_savegame => 'Import savegame';

  @override
  String get backup_dialog_overwrite_your_current_savegame_this =>
      'Overwrite your current savegame? This also replaces your saved coin balance.';

  @override
  String get backup_dialog_confirm_overwrite => 'Confirm overwrite';

  @override
  String get debug_menu_no_savegame_loaded => 'No savegame loaded.';

  @override
  String get debug_menu_save_json_snapshot => 'Save JSON snapshot';

  @override
  String get debug_menu_game_state => 'Game state';

  @override
  String get debug_menu_rng_seed => 'RNG seed';

  @override
  String get debug_menu_sim_clock => 'Sim clock';

  @override
  String get debug_menu_coins => 'Coins';

  @override
  String get debug_menu_plants => 'Plants';

  @override
  String get debug_menu_time_actions => 'Time & actions';

  @override
  String get debug_menu_k_500_coins => '+500 Coins';

  @override
  String get debug_menu_unlock_mvp_core => 'Unlock MVP core';

  @override
  String get debug_menu_advance_plant_stage => 'Advance plant stage';

  @override
  String get debug_menu_recent_logs => 'Recent logs';

  @override
  String get debug_menu_refresh_logs => 'Refresh logs';

  @override
  String get debug_menu_no_log_entries_available => 'No log entries available.';

  @override
  String get offline_summary_while_you_were_away => 'While you were away';

  @override
  String get offline_summary_real_time_elapsed => 'Real time elapsed';

  @override
  String get offline_summary_simulation_time => 'Simulation time';

  @override
  String get offline_summary_stage_changes => 'Stage changes';

  @override
  String get offline_summary_coins_earned => 'Coins earned';

  @override
  String get offline_summary_plant_losses => 'Plant losses';

  @override
  String get offline_summary_warnings => 'Warnings';

  @override
  String get offline_summary_the_device_clock_was_earlier =>
      'The device clock was earlier than the last save. Time was not reversed.';

  @override
  String get offline_summary_offline_simulation_was_limited_to =>
      'Offline simulation was limited to the maximum allowed duration.';

  @override
  String get death_report_plant_lost => 'Plant lost';

  @override
  String get death_report_cause => 'Cause: ';

  @override
  String get death_report_recent_timeline => 'Recent timeline';

  @override
  String get death_report_there_are_not_enough_saved =>
      'There are not enough saved measurements for this period.';

  @override
  String get death_report_contributing_factors => 'Contributing factors';

  @override
  String get death_report_related_learning_content =>
      'Related learning content';

  @override
  String get death_report_close => 'Close';

  @override
  String get death_report_start_a_new_grow => 'Start a new grow';

  @override
  String get death_report_heat_damage => 'Heat damage';

  @override
  String get death_report_cold_damage => 'Cold damage';

  @override
  String get death_report_underwatering => 'Underwatering';

  @override
  String get death_report_overwatering => 'Overwatering';

  @override
  String get death_report_nutrient_deficiency => 'Nutrient deficiency';

  @override
  String get death_report_heat_stress => 'Heat stress';

  @override
  String get death_report_cold_stress => 'Cold stress';

  @override
  String get death_report_elevated_humidity => 'Elevated humidity';

  @override
  String get death_report_low_humidity => 'Low humidity';

  @override
  String get death_report_mold_pressure => 'Mold pressure';

  @override
  String get death_report_insufficient_light => 'Insufficient light';

  @override
  String get death_report_lamp_too_close => 'Lamp too close';

  @override
  String get death_report_substrate_ph_outside_range =>
      'Substrate pH outside range';

  @override
  String get death_report_germination_failed => 'Germination failed';

  @override
  String get death_report_watering => 'Watering';

  @override
  String get death_report_nutrients => 'Nutrients';

  @override
  String get death_report_climate_humidity => 'Climate & humidity';

  @override
  String get death_report_lighting => 'Lighting';

  @override
  String get death_report_substrate_pots => 'Substrate & pots';

  @override
  String get death_report_seeds_genetics => 'Seeds & genetics';

  @override
  String dmi_growshop_purchased(Object p0) {
    return 'Purchased: $p0';
  }

  @override
  String get dmi_growshop_equipment_installed => 'Equipment installed.';

  @override
  String get dmi_growshop_grow_shop_s01 => 'Grow shop (S01)';

  @override
  String get dmi_growshop_seed_shop => 'Seed shop';

  @override
  String get dmi_growshop_catalogue => 'Catalogue';

  @override
  String get dmi_growshop_inventory => 'Inventory';

  @override
  String get dmi_growshop_loading_savegame => 'Loading savegame.';

  @override
  String get dmi_growshop_counter_show_all_mvp_items =>
      'Counter · Show all MVP items';

  @override
  String get dmi_growshop_demo_tent_filter_tents_structures =>
      'Demo tent · Filter tents & structures';

  @override
  String get dmi_growshop_door_go_to_seed_shop =>
      'Door · Go to Seed shop (S02)';

  @override
  String dmi_growshop_all_mvp(Object p0) {
    return 'All MVP ($p0)';
  }

  @override
  String get dmi_growshop_inventory_is_empty => 'Inventory is empty.';

  @override
  String dmi_growshop_qty_remaining(Object p0, Object p1) {
    return 'Qty: $p0 · Remaining: $p1';
  }

  @override
  String dmi_growshop_qty(Object p0) {
    return 'Qty: $p0';
  }

  @override
  String dmi_growshop_pots_installed_3(Object p0) {
    return 'Pots installed: $p0/3';
  }

  @override
  String get dmi_growshop_install => 'Install';

  @override
  String get dmi_growshop_complete_the_required_academy_unit =>
      'Complete the required academy unit first.';

  @override
  String get dmi_growshop_insufficient_coins => 'Insufficient coins.';

  @override
  String get dmi_growshop_maximum_installation_limit_3_pots =>
      'Maximum installation limit (3 pots) reached.';

  @override
  String get dmi_growshop_action_unavailable => 'Action unavailable.';

  @override
  String seedshop_purchased_seed_pack(Object p0) {
    return 'Purchased seed pack: $p0';
  }

  @override
  String get seedshop_seed_shop_s02 => 'Seed shop (S02)';

  @override
  String get seedshop_viewing_window_switch_to_counter =>
      'Viewing window · Switch to counter close-up';

  @override
  String get seedshop_back_to_cleanroom_view => 'Back to cleanroom view';

  @override
  String seedshop_seeds_offers(Object p0) {
    return 'Seeds ($p0 offers)';
  }

  @override
  String seedshop_clones_available_from_phase_f1(Object p0) {
    return 'Clones ($p0 · available from Phase F1)';
  }

  @override
  String get seedshop_disabled_in_mvp_phase_f1 =>
      'Disabled in MVP (Phase F1 & legal review pending)';

  @override
  String get seedshop_regular_seeds_available_in_a =>
      'Regular seeds available in a later phase';

  @override
  String seedshop_in_inventory_seeds(Object p0) {
    return 'In inventory: $p0 seeds';
  }

  @override
  String seedshop_seeds_per_pack(Object p0) {
    return '$p0 seeds per pack';
  }

  @override
  String get seedshop_clones_are_disabled_in_the =>
      'Clones are disabled in the MVP.';

  @override
  String get seedshop_this_seed_type_is_not =>
      'This seed type is not playable in the MVP yet.';

  @override
  String get seedshop_complete_the_required_academy_unit =>
      'Complete the required academy unit first.';

  @override
  String get seedshop_purchase_unavailable => 'Purchase unavailable.';

  @override
  String get academy_ui_academy_mvp_core => 'Academy · MVP core';

  @override
  String get academy_ui_font_size => 'Font size';

  @override
  String get academy_ui_light_dark_reader => 'Light/dark reader';

  @override
  String get academy_ui_grow_mode_unlocked => 'Grow mode unlocked';

  @override
  String get academy_ui_complete_tier_1_in_t1 =>
      'Complete Tier 1 in T1, T8, and T9';

  @override
  String academy_ui_completed_units(Object p0) {
    return 'Completed units: $p0';
  }

  @override
  String academy_ui_stages(Object p0, Object p1) {
    return '$p0 stages · $p1';
  }

  @override
  String academy_ui_content_for_is_pending_verified(Object p0, Object p1) {
    return 'Content for $p0 ($p1) is pending verified import and approval.';
  }

  @override
  String get academy_ui_essentials => 'Essentials';

  @override
  String get academy_ui_deep_dive => 'Deep dive';

  @override
  String get academy_ui_understood => 'Understood';

  @override
  String get academy_ui_start_exam => 'Start exam';

  @override
  String get academy_ui_exam_passed => 'Exam passed!';

  @override
  String get academy_ui_not_passed_yet => 'Not passed yet';

  @override
  String academy_ui_correct(Object p0, Object p1, Object p2) {
    return '$p0/$p1 correct ($p2%).';
  }

  @override
  String get academy_ui_next_question => 'Next question';

  @override
  String get academy_ui_submit => 'Submit';

  @override
  String get legacy_shop_grow_shop => 'Grow shop';

  @override
  String get legacy_shop_catalogue => 'Catalogue';

  @override
  String get legacy_shop_loading_game_state => 'Loading game state.';

  @override
  String get legacy_shop_the_shop_catalogue_could_not =>
      'The shop catalogue could not be loaded.';

  @override
  String get legacy_shop_equipment_and_supplies_for_your =>
      'Equipment and supplies for your grow.';

  @override
  String get legacy_shop_category_locked => 'Category locked';

  @override
  String legacy_shop_complete_course_part(Object p0) {
    return 'Complete course part $p0';
  }

  @override
  String get legacy_shop_complete_the_matching_indoor_basics =>
      'Complete the matching Indoor Basics course part to unlock these items.';

  @override
  String get legacy_shop_your_inventory_is_empty_purchase =>
      'Your inventory is empty. Purchase items from the catalogue.';

  @override
  String get legacy_shop_installed_equipment => 'Installed equipment';

  @override
  String get legacy_shop_placed_in_the_grow_room => 'Placed in the grow room';

  @override
  String get legacy_shop_no_additional_items_in_inventory =>
      'No additional items in inventory.';

  @override
  String get legacy_shop_items_in_inventory => 'Items in inventory';

  @override
  String get legacy_shop_unknown_catalogue_item => 'Unknown catalogue item';

  @override
  String legacy_shop_quantity(Object p0) {
    return 'Quantity: $p0';
  }

  @override
  String legacy_shop_remaining(Object p0) {
    return 'Remaining: $p0';
  }

  @override
  String get legacy_shop_installed => 'Installed';

  @override
  String get legacy_shop_place => 'Place';

  @override
  String get legacy_shop_confirm_purchase => 'Confirm purchase';

  @override
  String legacy_shop_buy_for_coins(Object p0, Object p1) {
    return 'Buy $p0 for $p1 coins?';
  }

  @override
  String get legacy_shop_purchase => 'Purchase';

  @override
  String legacy_shop_was_added_to_your_inventory(Object p0) {
    return '$p0 was added to your inventory.';
  }

  @override
  String legacy_shop_was_placed(Object p0) {
    return '$p0 was placed.';
  }

  @override
  String get legacy_shop_item_not_found => 'Item not found.';

  @override
  String get legacy_shop_complete_the_course_part_first =>
      'Complete the course part first.';

  @override
  String get legacy_shop_you_do_not_have_enough =>
      'You do not have enough coins.';

  @override
  String get legacy_shop_this_item_is_not_in =>
      'This item is not in your inventory.';

  @override
  String get legacy_shop_this_item_is_already_placed =>
      'This item is already placed.';

  @override
  String get legacy_shop_this_item_cannot_be_placed =>
      'This item cannot be placed.';

  @override
  String get legacy_shop_the_matching_slot_is_already =>
      'The matching slot is already occupied.';

  @override
  String legacy_shop_owned(Object p0) {
    return 'Owned: $p0';
  }

  @override
  String get legacy_shop_no_further_details => 'No further details';

  @override
  String get legacy_shop_too_expensive => 'Too expensive';

  @override
  String get legacy_shop_buy => 'Buy';

  @override
  String get legacy_shop_lighting => 'Lighting';

  @override
  String get legacy_shop_tent_climate => 'Tent & climate';

  @override
  String get legacy_shop_watering => 'Watering';

  @override
  String get legacy_shop_harvest_post_harvest => 'Harvest & post-harvest';

  @override
  String get legacy_shop_plant_slots => 'Plant slots';

  @override
  String get legacy_shop_size => 'Size';

  @override
  String get legacy_shop_tier => 'Tier';

  @override
  String get legacy_shop_dimmable => 'Dimmable';

  @override
  String get legacy_shop_controller_ready => 'Controller-ready';

  @override
  String get legacy_shop_compatible_fan_tier => 'Compatible fan tier';

  @override
  String get legacy_shop_speed_steps => 'Speed steps';

  @override
  String get legacy_shop_temperature_sensing => 'Temperature sensing';

  @override
  String get legacy_shop_humidity_sensing => 'Humidity sensing';

  @override
  String get legacy_shop_schedule_slots => 'Schedule slots';

  @override
  String get legacy_shop_lock_type => 'Lock type';

  @override
  String get legacy_shop_capacity_l => 'Capacity (l)';

  @override
  String get legacy_shop_volume_l => 'Volume (l)';

  @override
  String get legacy_shop_substrate_type => 'Substrate type';

  @override
  String get legacy_shop_growth_blend => 'Growth blend';

  @override
  String get legacy_shop_bloom_blend => 'Bloom blend';

  @override
  String get legacy_shop_layers => 'Layers';

  @override
  String get legacy_shop_capacity => 'Capacity';

  @override
  String get legacy_shop_precision_g => 'Precision (g)';

  @override
  String get legacy_shop_lockable => 'Lockable';

  @override
  String get legacy_shop_seeds_per_pack => 'Seeds per pack';

  @override
  String get legacy_shop_price_tier => 'Price tier';

  @override
  String get grow_room_locked_during_your_work_shift =>
      'Locked during your work shift';

  @override
  String get grow_room_work_schedule_is_currently_unavailable =>
      'Work schedule is currently unavailable';

  @override
  String get grow_room_care_actions_become_available_again =>
      'Care actions become available again when your shift ends.';

  @override
  String get grow_room_your_selected_job_has_no =>
      'Your selected job has no configured shift schedule yet. Actions remain locked for safety.';

  @override
  String get grow_room_tent_climate => 'Tent climate';

  @override
  String get grow_room_temperature => 'Temperature';

  @override
  String get grow_room_humidity => 'Humidity';

  @override
  String get grow_room_air_exchange => 'Air exchange';

  @override
  String get grow_room_plants_grow_slots => 'Plants & grow slots';

  @override
  String get grow_room_up_to_three_slots_in => 'Up to three slots in the tent';

  @override
  String get grow_room_water_amount => 'Water amount';

  @override
  String get grow_room_install_a_grow_tent_from =>
      'Install a grow tent from the shop first.';

  @override
  String grow_room_grow_slot_empty(Object p0) {
    return 'Grow slot $p0 · Empty';
  }

  @override
  String get grow_room_plant => 'Plant';

  @override
  String grow_room_plant_seed_in_slot(Object p0) {
    return 'Plant seed in slot $p0';
  }

  @override
  String get grow_room_no_playable_seeds_in_inventory =>
      'No playable seeds in inventory. Buy seeds in the Seed shop (S02) first.';

  @override
  String get grow_room_light => 'Light';

  @override
  String get grow_room_pre_fed => 'Pre-fed';

  @override
  String grow_room_seeds_available(Object p0) {
    return '$p0 seeds available';
  }

  @override
  String get grow_room_plant_2 => 'Plant';

  @override
  String grow_room_plant_3(Object p0) {
    return 'Plant $p0';
  }

  @override
  String get grow_room_health => 'Health';

  @override
  String get grow_room_moisture => 'Moisture';

  @override
  String get grow_room_stress => 'Stress';

  @override
  String get grow_room_root_health => 'Root health';

  @override
  String get grow_room_diagnosis => 'Diagnosis';

  @override
  String get grow_room_no_notable_symptoms_detected =>
      'No notable symptoms detected.';

  @override
  String grow_room_water_ml(Object p0) {
    return 'Water $p0 ml';
  }

  @override
  String get grow_room_feed_10 => 'Feed (+10)';

  @override
  String get grow_room_remove_dead_plant => 'Remove dead plant';

  @override
  String get grow_room_equipment_controls => 'Equipment & controls';

  @override
  String get grow_room_light_schedule => 'Light schedule';

  @override
  String get grow_room_on => 'On';

  @override
  String get grow_room_off => 'Off';

  @override
  String get grow_room_save_schedule => 'Save schedule';

  @override
  String get grow_room_lamp_distance => 'Lamp distance';

  @override
  String get grow_room_apply_distance => 'Apply distance';

  @override
  String get grow_room_exhaust_fan => 'Exhaust fan';

  @override
  String get grow_room_circulation_fan => 'Circulation fan';

  @override
  String get grow_room_apply_speed => 'Apply speed';

  @override
  String get grow_room_no_controllable_equipment_installed_plac =>
      'No controllable equipment installed. Place a timer, LED lamp and fans from inventory.';

  @override
  String get grow_room_history_appears_as_the_simulation =>
      'History appears as the simulation advances.';

  @override
  String get grow_room_moisture_2 => 'Moisture';

  @override
  String get grow_room_humidity_2 => 'Humidity';

  @override
  String get grow_room_recent_actions => 'Recent actions';

  @override
  String get grow_room_this_action_was_already_applied =>
      'This action was already applied.';

  @override
  String get grow_room_action_saved => 'Action saved.';

  @override
  String get grow_room_unavailable_during_your_work_shift =>
      'Unavailable during your work shift.';

  @override
  String get grow_room_the_shift_schedule_is_unavailable =>
      'The shift schedule is unavailable; the action was blocked.';

  @override
  String get grow_room_complete_the_related_course_part =>
      'Complete the related course part first.';

  @override
  String get grow_room_the_required_equipment_is_not =>
      'The required equipment is not installed.';

  @override
  String get grow_room_the_supplied_value_is_invalid =>
      'The supplied value is invalid.';

  @override
  String get grow_room_plant_not_found => 'Plant not found.';

  @override
  String get grow_room_the_plant_is_not_ready =>
      'The plant is not ready to harvest.';

  @override
  String get grow_room_the_plant_is_not_dead => 'The plant is not dead.';

  @override
  String get grow_room_three_living_plants_already_exist =>
      'Three living plants already exist.';

  @override
  String get grow_room_this_grow_slot_is_unavailable =>
      'This grow slot is unavailable.';

  @override
  String get grow_room_this_strain_is_not_approved =>
      'This strain is not approved.';

  @override
  String get grow_room_the_required_item_is_not =>
      'The required item is not in inventory.';

  @override
  String get grow_room_the_action_could_not_be =>
      'The action could not be identified.';

  @override
  String get grow_room_seed => 'Seed';

  @override
  String get grow_room_germination => 'Germination';

  @override
  String get grow_room_seedling => 'Seedling';

  @override
  String get grow_room_vegetative => 'Vegetative';

  @override
  String get grow_room_pre_flowering => 'Pre-flowering';

  @override
  String get grow_room_flowering => 'Flowering';

  @override
  String get grow_room_ripe => 'Ripe';

  @override
  String grow_room_day(Object p0) {
    return 'Day $p0';
  }

  @override
  String grow_room_hr(Object p0) {
    return '$p0 hr';
  }

  @override
  String get grow_room_drooping_leaves => 'Drooping leaves';

  @override
  String get grow_room_crispy_leaf_tips => 'Crispy leaf tips';

  @override
  String get grow_room_yellow_lower_leaves => 'Yellow lower leaves';

  @override
  String get grow_room_upward_leaf_curl => 'Upward leaf curl';

  @override
  String get grow_room_white_fuzzy_growth => 'White fuzzy growth';

  @override
  String get grow_room_watering => 'Watering';

  @override
  String get grow_room_feeding => 'Feeding';

  @override
  String get grow_room_light_schedule_changed => 'Light schedule changed';

  @override
  String get grow_room_lamp_distance_changed => 'Lamp distance changed';

  @override
  String get grow_room_fan_adjusted => 'Fan adjusted';

  @override
  String seedshop_unlock_via(Object p0) {
    return 'Unlock via: $p0';
  }

  @override
  String dmi_growshop_locked_unlock(Object p0) {
    return 'Locked · Unlock: $p0';
  }

  @override
  String get settings_audio_music => 'Music volume';

  @override
  String get settings_audio_sfx => 'Effects volume';

  @override
  String get settings_reminders_title => 'Reminders';

  @override
  String get settings_reminders_hint =>
      'Optional, neutral nudges when your tent needs attention. Off by default.';

  @override
  String get reminder_notification_title => 'GrowCrafter Academy';

  @override
  String get reminder_notification_body =>
      'Your tent is ready for a quick check.';

  @override
  String get settings_reminders_interval_label => 'Reminder interval';

  @override
  String settings_reminders_interval_hours(int hours) {
    return '$hours h';
  }

  @override
  String get character_selection_title => 'Your character';

  @override
  String get character_selection_description =>
      'Choose your player character to begin. One character is available in the MVP.';

  @override
  String get character_selection_name => 'MVP character';

  @override
  String get character_selection_character_description =>
      'Your character accompanies you through your home and the Academy.';

  @override
  String get character_selection_future_label =>
      'Additional characters may arrive in a future update.';

  @override
  String get character_selection_continue => 'Continue';

  @override
  String get world_scene_growshop => 'Grow shop';

  @override
  String get world_scene_seedshop => 'Seed shop';

  @override
  String get world_scene_living_room => 'Living room';

  @override
  String get world_scene_bedroom => 'Bedroom & grow tent';

  @override
  String get world_scene_job_warehouse => 'Warehouse';

  @override
  String get world_scene_disposal_station => 'Disposal station';

  @override
  String get world_scene_residential_street => 'Residential street';

  @override
  String get world_scene_shopping_street => 'Shopping street';

  @override
  String get world_scene_balcony => 'Balcony';

  @override
  String get world_scene_city_park => 'City park';

  @override
  String get city_map_scene_assets_pending =>
      'Scene artwork is not approved yet.';

  @override
  String get world_hud_map => 'Map';

  @override
  String get world_hud_weather => 'Weather';

  @override
  String get world_hud_backpack => 'Backpack';

  @override
  String get world_hud_phone => 'GrowLink';

  @override
  String get world_hud_settings => 'Settings';

  @override
  String get world_hud_tablet => 'Academy tablet';

  @override
  String get world_hud_notebook => 'Journal';

  @override
  String get world_hud_bedroom_door => 'To the bedroom';

  @override
  String get world_hud_apartment_door => 'Leave apartment';

  @override
  String get world_hud_start_shift => 'Start shift';

  @override
  String get world_hud_dispose_surplus => 'Dispose of surplus';

  @override
  String get city_map_disposal_locked_reason =>
      'Available only when more than 50 g of dry harvest is stored.';

  @override
  String get world_hud_navigation_title => 'Where would you like to go?';

  @override
  String get world_hud_back => 'Back';

  @override
  String get world_hud_character => 'Player character';

  @override
  String get world_hud_asset_fallback =>
      'A fallback scene illustration is being displayed.';

  @override
  String world_hud_coins(int count) {
    return 'Coins: $count';
  }

  @override
  String world_hud_time(String time) {
    return 'Game time: $time';
  }

  @override
  String get tent_open_action => 'Walk to the grow tent';

  @override
  String get tent_opening_action => 'Walking to the grow tent …';

  @override
  String get tent_close_action => 'Close tent';

  @override
  String get tent_zone_ceiling => 'Exhaust & carbon filter';

  @override
  String get tent_zone_lamp => 'Lamp';

  @override
  String get tent_zone_pole_wall => 'Sensors, controller & fan';

  @override
  String tent_zone_plants(int count) {
    return 'Plants ($count/3)';
  }

  @override
  String get tent_zone_utility => 'Tools & supplies';

  @override
  String get tent_finger_check =>
      'A finger check helps you estimate the substrate moisture.';

  @override
  String get tent_zip_opening => 'The tent zipper is opening.';

  @override
  String get growlink_no_sensor_title =>
      'No wireless sensor or smart controller connected';

  @override
  String get growlink_no_sensor_body =>
      'Check the tent in person. Remote readings are unavailable without compatible hardware.';

  @override
  String get growlink_readings_title => 'Connected readings';

  @override
  String get growlink_no_readings => 'No readings have been received yet.';

  @override
  String get growlink_alarm_channels => 'Alert channels';

  @override
  String get growlink_quiet_hours => 'Quiet hours (UTC)';

  @override
  String get growlink_manual_reminder => 'Manual reminder';

  @override
  String get growlink_reminder_off => 'Off';

  @override
  String get growlink_reminder_every_six_hours => 'Every 6 hours';

  @override
  String get growlink_reminder_every_twelve_hours => 'Every 12 hours';

  @override
  String get growlink_reminder_daily => 'Daily';

  @override
  String get growlink_from => 'From';

  @override
  String get growlink_until => 'Until';

  @override
  String get growlink_minimum => 'Minimum';

  @override
  String get growlink_maximum => 'Maximum';

  @override
  String get growlink_cooldown => 'Cooldown';

  @override
  String growlink_minutes(int count) {
    return '$count minutes';
  }

  @override
  String get growlink_channel_temp_high => 'Temperature above limit';

  @override
  String get growlink_channel_temp_low => 'Temperature below limit';

  @override
  String get growlink_channel_humidity_high => 'Humidity above limit';

  @override
  String get growlink_channel_humidity_low => 'Humidity below limit';

  @override
  String get growlink_channel_vpd => 'VPD outside configured range';

  @override
  String get growlink_channel_light_cycle => 'Light cycle';

  @override
  String get growlink_channel_fan => 'Fan status';

  @override
  String get growlink_channel_substrate_moisture => 'Substrate moisture';

  @override
  String get growlink_channel_ph => 'pH value';

  @override
  String get growlink_channel_ec => 'EC value';

  @override
  String get growlink_channel_leaf_temp => 'Leaf temperature';

  @override
  String get growlink_channel_co2 => 'CO₂ level';

  @override
  String get growlink_channel_power => 'Power supply';

  @override
  String get ebook_portrait_hint =>
      'The reading view switches the device to portrait. Leaving the reader returns the game to landscape.';

  @override
  String get dmi_growshop_remove_equipment => 'Remove';

  @override
  String get dmi_growshop_equipment_removed =>
      'Equipment removed from the grow tent.';

  @override
  String get grow_inspector_open => 'Inspect 3D plant';
}
