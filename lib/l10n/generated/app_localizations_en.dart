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
  String get menu_new_game_confirm_body => 'Your existing save will be overwritten. This action cannot be undone.';

  @override
  String get menu_cancel => 'Cancel';

  @override
  String get menu_confirm => 'Start new game';

  @override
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
  String academy_shell_coins(int count) => 'Coins: $count';

  @override
  String get intro_skip => 'Skip';

  @override
  String get home_screen_settings_action => 'Settings';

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
  String get game_event_death_cause_other => 'Unknown cause';

  @override
  String game_event_harvest_ready(double dryWeightGrams, int qualityScore) {
    return 'Harvest ready: $dryWeightGrams g, quality $qualityScore/100';
  }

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
}
