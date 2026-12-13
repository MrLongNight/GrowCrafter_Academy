// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get app_shell_title => 'GrowCrafter Academy';

  @override
  String get menu_subtitle => 'Dein Spiel. Dein Wissen. Dein Grow.';

  @override
  String get menu_continue => 'Spiel fortsetzen';

  @override
  String get menu_new_game => 'Neues Spiel';

  @override
  String get menu_grow_room => 'Grow-Raum betreten';

  @override
  String get menu_exit => 'Beenden';

  @override
  String get menu_waiting => 'Spielstand wird geladen …';

  @override
  String get menu_new_game_confirm_title => 'Neues Spiel starten?';

  @override
  String get menu_new_game_confirm_body => 'Der bisherige Spielstand wird überschrieben. Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get menu_cancel => 'Abbrechen';

  @override
  String get menu_confirm => 'Neues Spiel starten';

  @override
  @override
  String get academy_nav_home => 'Zuhause';

  @override
  String get academy_nav_learning => 'Lernen';

  @override
  String get academy_nav_shop => 'Shop';

  @override
  String get academy_nav_diary => 'Tagebuch';

  @override
  String get academy_nav_menu => 'Menü';

  @override
  String get academy_nav_unavailable => 'Dieser Bereich ist noch nicht verfügbar.';

  @override
  String academy_shell_coins(int count) => 'Coins: $count';

  @override
  String get intro_skip => 'Überspringen';

  @override
  String get home_screen_settings_action => 'Einstellungen';

  @override
  String home_screen_active_plants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Pflanzen',
      one: '$count aktive Pflanze',
      zero: 'Keine aktiven Pflanzen',
    );
    return '$_temp0';
  }

  @override
  String get home_screen_room_status => 'Status deines Grow-Raums';

  @override
  String get home_screen_tent_missing => 'Kein Zelt installiert';

  @override
  String get home_screen_tent_installed => 'Zelt installiert';

  @override
  String get home_screen_installed_equipment => 'Installierte Geräte';

  @override
  String get home_screen_temperature => 'Raumtemperatur';

  @override
  String get home_screen_humidity => 'Luftfeuchtigkeit';

  @override
  String get home_screen_simulation_time => 'Spielzeit';

  @override
  String get home_screen_speed_factor => 'Zeitfaktor';

  @override
  String get settings_screen_title => 'Einstellungen';

  @override
  String get settings_screen_language_label => 'Sprache';

  @override
  String get settings_screen_language_system => 'Systemsprache';

  @override
  String get settings_screen_language_german => 'Deutsch';

  @override
  String get settings_screen_language_english => 'Englisch';

  @override
  String game_event_plant_stage_changed(int fromStage, int toStage) {
    return 'Pflanzenphase geändert: $fromStage → $toStage';
  }

  @override
  String game_event_plant_died(String cause) {
    return 'Pflanze abgestorben: $cause';
  }

  @override
  String get game_event_death_cause_neglect => 'Vernachlässigung';

  @override
  String get game_event_death_cause_root_rot => 'Wurzelfäule';

  @override
  String get game_event_death_cause_nutrient_burn => 'Nährstoffbrand';

  @override
  String get game_event_death_cause_mold => 'Schimmel';

  @override
  String get game_event_death_cause_heat => 'Hitze';

  @override
  String get game_event_death_cause_other => 'Unbekannte Ursache';

  @override
  String game_event_harvest_ready(double dryWeightGrams, int qualityScore) {
    return 'Ernte bereit: $dryWeightGrams g, Qualität $qualityScore/100';
  }

  @override
  String get game_event_save_recovered =>
      'Beschädigter Spielstand wurde aus der Sicherung wiederhergestellt.';

  @override
  String game_event_offline_summary(
    int realMinutes,
    int simulatedMinutes,
    int coinsEarned,
    int phaseChanges,
    int warnings,
    int deaths,
  ) {
    return 'Während deiner Abwesenheit: $realMinutes min real, $simulatedMinutes min Simulation, $coinsEarned Coins verdient, $phaseChanges Phasenwechsel, $warnings Warnungen, $deaths Pflanzenverluste.';
  }

  @override
  String game_event_surplus_disposed(
    double disposedGrams,
    double remainingGrams,
  ) {
    return '$disposedGrams g Überschuss entsorgt, $remainingGrams g verbleiben.';
  }

  @override
  String get game_event_save_restore_warning_created_at_future =>
      'Der Erstellungszeitpunkt des Spielstands liegt in der Zukunft. Prüfe Datum und Uhrzeit deines Geräts.';

  @override
  String get game_event_save_restore_warning_last_seen_future =>
      'Der letzte Spielzeitpunkt liegt in der Zukunft. Prüfe Datum und Uhrzeit deines Geräts.';

  @override
  String get game_event_save_restore_warning_invalid_order =>
      'Die Zeitstempel des Spielstands sind widersprüchlich.';

  @override
  String get game_event_boost_expired =>
      'Dein Zeit-Boost ist abgelaufen. Die Simulation läuft mit deinem permanenten Faktor weiter.';

  @override
  String get game_event_clock_moved_backwards =>
      'Die Geräteuhr liegt vor dem letzten Spielzeitpunkt. Es wurde keine Offline-Zeit berechnet.';

  @override
  String get game_event_catch_up_capped =>
      'Die Offline-Simulation wurde auf maximal 60 Tage begrenzt.';
}
