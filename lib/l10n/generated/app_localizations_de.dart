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
  String get home_screen_settings_action => 'Einstellungen';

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
  String get menu_new_game_confirm_body =>
      'Der bisherige Spielstand wird überschrieben. Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get menu_cancel => 'Abbrechen';

  @override
  String get menu_confirm => 'Neues Spiel starten';

  @override
  String get intro_skip => 'Überspringen';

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
  String get academy_nav_unavailable =>
      'Dieser Bereich ist noch nicht verfügbar.';

  @override
  String academy_shell_coins(int count) {
    return 'Coins: $count';
  }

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
  String get game_event_death_cause_cold => 'Kälte';

  @override
  String get game_event_death_cause_other => 'Unbekannte Ursache';

  @override
  String game_event_harvest_ready(double dryWeightGrams, int qualityScore) {
    return 'Ernte bereit: $dryWeightGrams g, Qualität $qualityScore/100';
  }

  @override
  String get game_event_save_failed =>
      'Der Spielstand konnte nicht gespeichert werden. Prüfe den freien Speicherplatz. Der erneute Versuch erfolgt automatisch.';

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

  @override
  String get game_event_grow_mode_unlocked => 'Grow-Modus freigeschaltet.';

  @override
  String get game_event_course_completed => 'Kursteil abgeschlossen.';

  @override
  String get game_event_equipment_purchased => 'Ausrüstung oder Samen gekauft.';

  @override
  String get game_event_seed_planted => 'Samen eingepflanzt.';

  @override
  String get game_event_plant_care_performed => 'Pflegeaktion durchgeführt.';

  @override
  String get settings_screen_exams_enabled => 'Teilprüfungen aktivieren';

  @override
  String get settings_screen_exams_disabled_hint =>
      'Wenn deaktiviert, wird ein Kursteil erst abgeschlossen, wenn alle Basisabschnitte geöffnet und als verstanden markiert sind. Bereits freigeschaltete Kategorien bleiben erhalten.';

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
  String get home_screen_eyebrow => 'DEIN VIRTUELLER GARTEN';

  @override
  String get home_screen_title => 'Dein Grow-Raum';

  @override
  String get home_screen_description =>
      'Behalte Pflanzen, Ressourcen und deinen Fortschritt im Blick.';

  @override
  String get home_screen_plants_heading => 'Deine Pflanzen';

  @override
  String get home_screen_empty_slot_message =>
      'Hier erscheint deine nächste Pflanze.';

  @override
  String get grow_room_screen_title => 'DEIN GROW-RAUM';

  @override
  String grow_room_screen_plant_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pflanzen',
      one: '$count Pflanze',
    );
    return '$_temp0';
  }

  @override
  String get grow_room_screen_live_simulation => 'Grow-Raum · Live-Simulation';

  @override
  String get settings_screen_time_factor_label => 'Simulationsgeschwindigkeit';

  @override
  String get settings_screen_time_factor_x1 => '1×';

  @override
  String get settings_screen_time_factor_x2 => '2×';

  @override
  String get settings_screen_delete_save => 'Spielstand löschen';

  @override
  String get settings_screen_delete_save_hint =>
      'Entfernt den Spielstand und seine Sicherung dauerhaft.';

  @override
  String get settings_screen_delete_save_first =>
      'Möchtest du deinen Spielstand wirklich löschen? Dieser Schritt kann nicht rückgängig gemacht werden.';

  @override
  String get settings_screen_delete_save_final_title =>
      'Löschen endgültig bestätigen';

  @override
  String get settings_screen_delete_save_final_body =>
      'Auch die Sicherung wird gelöscht. Es gibt keine Wiederherstellungsmöglichkeit.';

  @override
  String get settings_screen_delete_save_final_action =>
      'Spielstand endgültig löschen';

  @override
  String get settings_screen_legal_status => 'Rechtsstand';

  @override
  String settings_screen_legal_status_reviewed_on(String date) {
    return 'Zuletzt geprüft am $date';
  }

  @override
  String get settings_screen_legal_status_disclaimer =>
      'Die Angaben beschreiben den dokumentierten Rechtsstand für die spielinterne Darstellung und ersetzen keine Rechtsberatung. Vor einer Veröffentlichung muss der aktuelle Gesetzestext erneut geprüft werden.';

  @override
  String get harvest_screen_title => 'Ernte & Trocknung';

  @override
  String get harvest_screen_refresh => 'Mit Simulationszeit abgleichen';

  @override
  String get harvest_screen_sync_failed =>
      'Ernte-Daten konnten nicht aktualisiert werden.';

  @override
  String get harvest_screen_empty =>
      'Noch keine Ernten vorhanden. Reife Pflanzen können im Grow-Raum geerntet werden.';

  @override
  String get harvest_screen_pending => 'Ernte wartet auf Berechnung';

  @override
  String get harvest_screen_pending_details =>
      'Dieser ältere Ernte-Eintrag enthält nicht mehr alle Berechnungsdaten.';

  @override
  String get harvest_screen_stage_drying => 'Trocknung';

  @override
  String get harvest_screen_stage_ready_for_curing => 'Trocknung abgeschlossen';

  @override
  String get harvest_screen_stage_curing => 'Curing';

  @override
  String get harvest_screen_stage_stored => 'Eingelagert';

  @override
  String get harvest_screen_stage_spoiled => 'Nicht weiterverarbeitbar';

  @override
  String harvest_screen_wet_weight(String grams) {
    return 'Frischgewicht: $grams g';
  }

  @override
  String harvest_screen_dry_weight(String grams) {
    return 'Aktuelles Trockengewicht: $grams g';
  }

  @override
  String harvest_screen_drying_progress(int percent) {
    return 'Trocknungsfortschritt: $percent %';
  }

  @override
  String get harvest_screen_mold_risk =>
      'Zu hohe Feuchtigkeit hat ein Schimmelrisiko ausgelöst. Dieser Batch kann nicht ins Curing wechseln.';

  @override
  String get harvest_screen_start_curing => 'Ins Curing-Glas geben';

  @override
  String harvest_screen_curing_days(String days) {
    return 'Curing-Zeit: $days Tage';
  }

  @override
  String get harvest_screen_burp => 'Glas lüften';

  @override
  String get harvest_screen_finish_curing => 'Curing abschließen';

  @override
  String get harvest_screen_stored_notice =>
      'Die Ernte ist im Lager verfügbar.';

  @override
  String get harvest_screen_spoiled_notice =>
      'Die Trocknung wurde wegen anhaltend hoher Feuchtigkeit als fehlgeschlagen markiert.';

  @override
  String get harvest_screen_harvest_action => 'Ernten';

  @override
  String get harvest_screen_report_title => 'Erntebericht';

  @override
  String harvest_screen_report_score(int score, int stars) {
    return 'Qualität: $score/100 · $stars Sterne';
  }

  @override
  String get harvest_screen_recommendations => 'Lernempfehlungen';

  @override
  String get harvest_screen_component_genetics => 'Genetik';

  @override
  String get harvest_screen_component_care => 'Pflege';

  @override
  String get harvest_screen_component_timing => 'Erntezeitpunkt';

  @override
  String get harvest_screen_component_dry_cure => 'Trocknung & Curing';

  @override
  String get harvest_screen_component_cleanliness => 'Sauberkeit';

  @override
  String get harvest_screen_component_equipment => 'Ausstattung';

  @override
  String get harvest_screen_learn_genetics => 'Genetik-Grundlagen';

  @override
  String get harvest_screen_learn_care => 'Pflanzenpflege';

  @override
  String get harvest_screen_learn_timing => 'Erntereife erkennen';

  @override
  String get harvest_screen_learn_dry_cure => 'Trocknung und Curing';

  @override
  String get harvest_screen_learn_cleanliness => 'Hygiene und Sauberkeit';

  @override
  String get harvest_screen_learn_equipment => 'Klima-Ausstattung';

  @override
  String get harvest_screen_storage_title => 'Lagerbestand';

  @override
  String harvest_screen_storage_total(String grams) {
    return 'Gesamtbestand: $grams g';
  }

  @override
  String get harvest_screen_storage_legal => 'Innerhalb der 50-g-Grenze';

  @override
  String get harvest_screen_storage_admin =>
      'Über der 50-g-Grenze: Überschuss muss entsorgt werden';

  @override
  String get harvest_screen_storage_criminal =>
      'Über der 60-g-Schwelle: Bestand sofort reduzieren';

  @override
  String get harvest_screen_dispose_surplus => 'Überschuss entsorgen';

  @override
  String get harvest_screen_disposal_title => 'Überschussentsorgung';

  @override
  String harvest_screen_disposal_body(String grams) {
    return 'Lege für jede Ernte fest, wie viel im Lager verbleibt. Die Summe darf höchstens $grams g betragen.';
  }

  @override
  String get harvest_screen_disposal_confirm => 'Auswahl bestätigen';

  @override
  String harvest_screen_disposal_result(String disposed, String remaining) {
    return '$disposed g entsorgt · $remaining g verbleiben';
  }

  @override
  String get harvest_screen_disposal_invalid =>
      'Die Auswahl ist ungültig oder liegt weiterhin über der zulässigen Grenze.';

  @override
  String get harvest_screen_stage_completed => 'Abgeschlossen';

  @override
  String get harvest_screen_complete_action => 'Ernte abschließen';

  @override
  String get harvest_screen_complete_notice =>
      'Der Grow wurde abgeschlossen. Der Bestand bleibt im Lager dokumentiert.';

  @override
  String get harvest_screen_stage_disposed => 'Entsorgt';

  @override
  String get harvest_screen_dispose_waste => 'Abfall entsorgen';

  @override
  String get harvest_screen_waste_disposed_notice =>
      'Der verdorbene Batch wurde als Abfall zur Entsorgung markiert.';

  @override
  String get harvest_screen_legal_info_title =>
      'Rechtliche Hinweise zur Besitzgrenze';

  @override
  String harvest_screen_legal_public_limit(String grams) {
    return 'Unterwegs gilt eine Grenze von $grams g getrocknetem Pflanzenmaterial.';
  }

  @override
  String harvest_screen_legal_residence_limit(String grams) {
    return 'Am Wohnsitz gilt eine Grenze von $grams g getrocknetem Pflanzenmaterial insgesamt. Blüten und anderes getrocknetes Pflanzenmaterial wie Zuckerblätter zählen mit.';
  }

  @override
  String harvest_screen_legal_criminal_threshold(String grams) {
    return 'Mehr als $grams g am Wohnsitz überschreiten die strafrechtliche Schwelle. Die spielinterne Anzeige ersetzt keine individuelle Rechtsprüfung.';
  }

  @override
  String get harvest_screen_legal_disposal =>
      'Überschuss darf nicht weitergegeben werden, sondern muss vernichtet werden. Konkrete Entsorgungswege können lokal unterschiedlich sein; beachte die örtlichen Vorgaben.';

  @override
  String harvest_screen_legal_disclaimer(String date) {
    return 'Rechtsstand: $date. Diese Angaben dienen nur der spielinternen Darstellung und sind keine Rechtsberatung.';
  }

  @override
  String harvest_screen_disposal_harvest_amount(String number, String grams) {
    return 'Ernte $number · $grams g';
  }

  @override
  String harvest_screen_component_score(String score) {
    return '$score %';
  }

  @override
  String harvest_screen_recommendation_item(String recommendation) {
    return '• $recommendation';
  }

  @override
  String get journal_grow_journal => 'Grow-Tagebuch';

  @override
  String get journal_no_journal_entries_yet_start =>
      'Noch keine Tagebucheinträge vorhanden. Starte deinen ersten Grow im Grow-Raum.';

  @override
  String journal_climate_plant_timeline(Object p0) {
    return 'Klima- & Pflanzenverlauf ($p0)';
  }

  @override
  String journal_moisture_stress(Object p0, Object p1) {
    return 'Wasser: $p0 % · Stress: $p1 %';
  }

  @override
  String journal_recent_actions(Object p0) {
    return 'Letzte Aktionen ($p0)';
  }

  @override
  String get age_gate_growcrafter_academy_is_available_to =>
      'GrowCrafter Academy ist erst ab 18 Jahren verfügbar.';

  @override
  String get age_gate_no_age_information_has_been =>
      'Es wurden keine Altersdaten gespeichert.';

  @override
  String get age_gate_back => 'Zurück';

  @override
  String get age_gate_age_confirmation => 'Altersbestätigung';

  @override
  String get age_gate_this_learning_game_is_intended =>
      'Dieses Lernspiel richtet sich ausschließlich an Erwachsene. Bitte bestätige, dass du mindestens 18 Jahre alt bist.';

  @override
  String get age_gate_i_am_at_least_18 => 'Ich bin mindestens 18 Jahre alt';

  @override
  String get age_gate_no_i_am_under_18 => 'Nein, ich bin unter 18';

  @override
  String get age_gate_no_date_of_birth_is =>
      'Es wird kein Geburtsdatum abgefragt. Gespeichert wird ausschließlich die Bestätigung mit Zeitstempel.';

  @override
  String get legal_notice_legal_notice => 'Rechtlicher Hinweis';

  @override
  String get legal_notice_growcrafter_academy_depicts_a_virtual =>
      'GrowCrafter Academy bildet ein virtuelles Szenario in Deutschland ab. Die dargestellten Regeln orientieren sich am Konsumcannabisgesetz (KCanG).';

  @override
  String legal_notice_legal_reference_date_for_this(Object p0) {
    return 'Rechtsstand dieser Lernspiel-Version: $p0. Gesetze können sich ändern. Maßgeblich sind ausschließlich die jeweils geltenden amtlichen Regelungen.';
  }

  @override
  String get legal_notice_this_app_is_an_educational =>
      'Die App ist ein Lernspiel und keine Rechts- oder Gesundheitsberatung. Sie fordert nicht zu rechtswidrigen Handlungen auf und ersetzt keine Prüfung der geltenden Vorschriften.';

  @override
  String get legal_notice_i_have_read_and_understood =>
      'Ich habe den Hinweis gelesen und verstanden.';

  @override
  String get legal_notice_continue => 'Weiter';

  @override
  String get settings_extra_log_export_saved => 'Log-Export erstellt';

  @override
  String get settings_extra_log_export_failed => 'Log-Export fehlgeschlagen';

  @override
  String get settings_extra_backup_import => 'Sicherung & Import';

  @override
  String get settings_extra_supports_android_auto_backup_manually =>
      'Android Auto Backup aktivierbar · Spielstand manuell exportieren oder importieren';

  @override
  String get settings_extra_export_logs => 'Logs exportieren';

  @override
  String get settings_extra_export_local_diagnostic_logs_no =>
      'Diagnose-Logs lokal exportieren. Es werden keine personenbezogenen Daten erhoben.';

  @override
  String get settings_extra_app_version => 'App-Version';

  @override
  String get settings_extra_debug_menu => 'Debug-Menü';

  @override
  String get settings_extra_available_in_debug_builds_only =>
      'Nur im Debug-Build verfügbar';

  @override
  String get backup_dialog_please_paste_a_savegame_json =>
      'Bitte füge zuerst einen Spielstand-JSON-Text ein.';

  @override
  String get backup_dialog_savegame_imported_successfully =>
      'Spielstand erfolgreich importiert.';

  @override
  String get backup_dialog_android_auto_backup_automatically_backs =>
      'Android Auto Backup sichert den lokalen Spielstand automatisch (bis 25 MB), sofern auf dem Gerät aktiviert.';

  @override
  String get backup_dialog_notice_all_coins_are_stored =>
      'Hinweis: Alle Coins sind ausschließlich im lokalen Spielstand gespeichert. Ein Import überschreibt deinen aktuellen Spielstand inklusive Coins.';

  @override
  String get backup_dialog_export => 'Export';

  @override
  String get backup_dialog_import => 'Import';

  @override
  String get backup_dialog_exported_json => 'Exportierte JSON-Daten:';

  @override
  String get backup_dialog_shareable_file_path => 'Freigebbarer Dateipfad:';

  @override
  String get backup_dialog_copied => 'In Zwischenablage kopiert';

  @override
  String get backup_dialog_copy => 'In Zwischenablage kopieren';

  @override
  String get backup_dialog_export_savegame => 'Spielstand exportieren';

  @override
  String get backup_dialog_pick_json_file => 'JSON-Datei wählen';

  @override
  String get backup_dialog_savegame_json => 'Spielstand-JSON';

  @override
  String get backup_dialog_paste_json_here => 'JSON hier einfügen …';

  @override
  String get backup_dialog_import_savegame => 'Spielstand importieren';

  @override
  String get backup_dialog_overwrite_your_current_savegame_this =>
      'Aktuellen Spielstand wirklich überschreiben? Dieser Schritt ersetzt auch deinen gespeicherten Coin-Stand.';

  @override
  String get backup_dialog_confirm_overwrite => 'Überschreiben bestätigen';

  @override
  String get debug_menu_no_savegame_loaded => 'Kein Spielstand geladen.';

  @override
  String get debug_menu_save_json_snapshot => 'Save-JSON-Snapshot';

  @override
  String get debug_menu_game_state => 'Spielzustand';

  @override
  String get debug_menu_rng_seed => 'RNG-Seed';

  @override
  String get debug_menu_sim_clock => 'Sim-Uhr';

  @override
  String get debug_menu_coins => 'Coins';

  @override
  String get debug_menu_plants => 'Pflanzen';

  @override
  String get debug_menu_time_actions => 'Zeit & Aktionen';

  @override
  String get debug_menu_k_500_coins => '+500 Coins';

  @override
  String get debug_menu_unlock_mvp_core => 'MVP-Kern freischalten';

  @override
  String get debug_menu_advance_plant_stage => 'Pflanzenphase +1';

  @override
  String get debug_menu_recent_logs => 'Letzte Log-Zeilen';

  @override
  String get debug_menu_refresh_logs => 'Logs aktualisieren';

  @override
  String get debug_menu_no_log_entries_available =>
      'Keine Log-Einträge vorhanden.';

  @override
  String get offline_summary_while_you_were_away => 'Während du weg warst';

  @override
  String get offline_summary_real_time_elapsed => 'Echtzeit vergangen';

  @override
  String get offline_summary_simulation_time => 'Simulationszeit';

  @override
  String get offline_summary_stage_changes => 'Phasenwechsel';

  @override
  String get offline_summary_coins_earned => 'Verdienst';

  @override
  String get offline_summary_plant_losses => 'Pflanzenverluste';

  @override
  String get offline_summary_warnings => 'Hinweise';

  @override
  String get offline_summary_the_device_clock_was_earlier =>
      'Die Geräteuhr lag vor dem letzten Spielstand. Die Zeit wurde nicht zurückgerechnet.';

  @override
  String get offline_summary_offline_simulation_was_limited_to =>
      'Die Offline-Simulation wurde auf die zulässige Höchstdauer begrenzt.';

  @override
  String get death_report_plant_lost => 'Pflanze verloren';

  @override
  String get death_report_cause => 'Ursache: ';

  @override
  String get death_report_recent_timeline => 'Verlauf der letzten Tage';

  @override
  String get death_report_there_are_not_enough_saved =>
      'Für diesen Zeitraum liegen nicht genügend Messwerte vor.';

  @override
  String get death_report_contributing_factors => 'Begünstigende Faktoren';

  @override
  String get death_report_related_learning_content => 'Passende Lerninhalte';

  @override
  String get death_report_close => 'Schließen';

  @override
  String get death_report_start_a_new_grow => 'Neuen Grow starten';

  @override
  String get death_report_heat_damage => 'Hitzeschaden';

  @override
  String get death_report_cold_damage => 'Kälteschaden';

  @override
  String get death_report_underwatering => 'Zu wenig Wasser';

  @override
  String get death_report_overwatering => 'Zu viel Wasser';

  @override
  String get death_report_nutrient_deficiency => 'Nährstoffmangel';

  @override
  String get death_report_heat_stress => 'Hitzestress';

  @override
  String get death_report_cold_stress => 'Kältestress';

  @override
  String get death_report_elevated_humidity => 'Erhöhte Luftfeuchtigkeit';

  @override
  String get death_report_low_humidity => 'Niedrige Luftfeuchtigkeit';

  @override
  String get death_report_mold_pressure => 'Schimmeldruck';

  @override
  String get death_report_insufficient_light => 'Zu wenig Licht';

  @override
  String get death_report_lamp_too_close => 'Lampe zu nah';

  @override
  String get death_report_substrate_ph_outside_range =>
      'Substrat-pH außerhalb des Bereichs';

  @override
  String get death_report_germination_failed => 'Keimung fehlgeschlagen';

  @override
  String get death_report_watering => 'Wasser & Gießen';

  @override
  String get death_report_nutrients => 'Nährstoffe';

  @override
  String get death_report_climate_humidity => 'Klima & Luftfeuchtigkeit';

  @override
  String get death_report_lighting => 'Licht & Beleuchtung';

  @override
  String get death_report_substrate_pots => 'Substrat & Töpfe';

  @override
  String get death_report_seeds_genetics => 'Samen & Genetik';

  @override
  String dmi_growshop_purchased(Object p0) {
    return 'Gekauft: $p0';
  }

  @override
  String get dmi_growshop_equipment_installed => 'Ausrüstung platziert.';

  @override
  String get dmi_growshop_grow_shop_s01 => 'Growshop (S01)';

  @override
  String get dmi_growshop_seed_shop => 'Seedshop';

  @override
  String get dmi_growshop_catalogue => 'Sortiment';

  @override
  String get dmi_growshop_inventory => 'Inventar';

  @override
  String get dmi_growshop_loading_savegame => 'Spielstand wird geladen.';

  @override
  String get dmi_growshop_counter_show_all_mvp_items =>
      'Theke · Alle MVP-Artikel anzeigen';

  @override
  String get dmi_growshop_demo_tent_filter_tents_structures =>
      'Demo-Zelt · Zelte & Strukturen filtern';

  @override
  String get dmi_growshop_door_go_to_seed_shop =>
      'Tür · Zum Seedshop (S02) wechseln';

  @override
  String dmi_growshop_all_mvp(Object p0) {
    return 'Alle MVP ($p0)';
  }

  @override
  String get dmi_growshop_inventory_is_empty =>
      'Noch keine Artikel im Inventar.';

  @override
  String dmi_growshop_qty_remaining(Object p0, Object p1) {
    return 'Menge: $p0 · Rest: $p1';
  }

  @override
  String dmi_growshop_qty(Object p0) {
    return 'Menge: $p0';
  }

  @override
  String dmi_growshop_pots_installed_3(Object p0) {
    return 'Töpfe platziert: $p0/3';
  }

  @override
  String get dmi_growshop_install => 'Platzieren';

  @override
  String get dmi_growshop_complete_the_required_academy_unit =>
      'Zuerst die zugehörige Kurs-Einheit abschließen.';

  @override
  String get dmi_growshop_insufficient_coins =>
      'Nicht genügend Coins vorhanden.';

  @override
  String get dmi_growshop_maximum_installation_limit_3_pots =>
      'Maximale Platzierungsanzahl (3 Töpfe) erreicht.';

  @override
  String get dmi_growshop_action_unavailable => 'Aktion nicht verfügbar.';

  @override
  String seedshop_purchased_seed_pack(Object p0) {
    return 'Saatgut-Pack gekauft: $p0';
  }

  @override
  String get seedshop_seed_shop_s02 => 'Seedshop (S02)';

  @override
  String get seedshop_viewing_window_switch_to_counter =>
      'Sichtfenster · Zur Tresen-Nahansicht wechseln';

  @override
  String get seedshop_back_to_cleanroom_view => 'Zurück zur Reinraum-Ansicht';

  @override
  String seedshop_seeds_offers(Object p0) {
    return 'Saatgut ($p0 Angebote)';
  }

  @override
  String seedshop_clones_available_from_phase_f1(Object p0) {
    return 'Stecklinge ($p0 · erst ab Phase F1)';
  }

  @override
  String get seedshop_disabled_in_mvp_phase_f1 =>
      'In MVP deaktiviert (Phase F1 & Legal Review ausstehend)';

  @override
  String get seedshop_regular_seeds_available_in_a =>
      'Reguläre Samen erst in späterer Phase spielbar';

  @override
  String seedshop_in_inventory_seeds(Object p0) {
    return 'Im Inventar: $p0 Samen';
  }

  @override
  String seedshop_seeds_per_pack(Object p0) {
    return '$p0 Samen pro Pack';
  }

  @override
  String get seedshop_clones_are_disabled_in_the =>
      'Stecklinge sind im MVP gesperrt.';

  @override
  String get seedshop_this_seed_type_is_not =>
      'Diese Saatgut-Art ist erst nach dem MVP spielbar.';

  @override
  String get seedshop_complete_the_required_academy_unit =>
      'Bitte schließe zuerst die zugehörige Kurs-Einheit ab.';

  @override
  String get seedshop_purchase_unavailable => 'Kauf nicht möglich.';

  @override
  String get academy_ui_academy_mvp_core => 'Akademie · MVP-Kerntracks';

  @override
  String get academy_ui_font_size => 'Schriftgröße';

  @override
  String get academy_ui_light_dark_reader => 'Lesemodus hell/dunkel';

  @override
  String get academy_ui_grow_mode_unlocked => 'Grow-Modus freigeschaltet';

  @override
  String get academy_ui_complete_tier_1_in_t1 =>
      'Schließe Tier 1 in T1, T8 und T9 ab';

  @override
  String academy_ui_completed_units(Object p0) {
    return 'Abgeschlossene Einheiten: $p0';
  }

  @override
  String academy_ui_stages(Object p0, Object p1) {
    return '$p0 Stufen · $p1';
  }

  @override
  String academy_ui_content_for_is_pending_verified(Object p0, Object p1) {
    return 'Inhalt für $p0 ($p1) ist in Vorbereitung (Gemini-Import & Freigabe ausstehend).';
  }

  @override
  String get academy_ui_essentials => 'Basiswissen';

  @override
  String get academy_ui_deep_dive => 'Vertiefung';

  @override
  String get academy_ui_understood => 'Verstanden';

  @override
  String get academy_ui_start_exam => 'Prüfung starten';

  @override
  String get academy_ui_exam_passed => 'Prüfung bestanden!';

  @override
  String get academy_ui_not_passed_yet => 'Noch nicht bestanden';

  @override
  String academy_ui_correct(Object p0, Object p1, Object p2) {
    return '$p0/$p1 richtig ($p2 %).';
  }

  @override
  String get academy_ui_next_question => 'Nächste Frage';

  @override
  String get academy_ui_submit => 'Abgeben';

  @override
  String get legacy_shop_grow_shop => 'Growshop';

  @override
  String get legacy_shop_catalogue => 'Katalog';

  @override
  String get legacy_shop_loading_game_state => 'Spielstand wird geladen.';

  @override
  String get legacy_shop_the_shop_catalogue_could_not =>
      'Der Shop-Katalog konnte nicht geladen werden.';

  @override
  String get legacy_shop_equipment_and_supplies_for_your =>
      'Ausrüstung und Verbrauchsmaterial für deinen Grow.';

  @override
  String get legacy_shop_category_locked => 'Kategorie gesperrt';

  @override
  String legacy_shop_complete_course_part(Object p0) {
    return 'Kursteil $p0 abschließen';
  }

  @override
  String get legacy_shop_complete_the_matching_indoor_basics =>
      'Schließe den zugehörigen Teil von Indoor Basics ab, um diese Artikel freizuschalten.';

  @override
  String get legacy_shop_your_inventory_is_empty_purchase =>
      'Dein Inventar ist noch leer. Kaufe Artikel im Katalog.';

  @override
  String get legacy_shop_installed_equipment => 'Platziert';

  @override
  String get legacy_shop_placed_in_the_grow_room => 'Im Grow-Raum platziert';

  @override
  String get legacy_shop_no_additional_items_in_inventory =>
      'Keine weiteren Artikel im Inventar.';

  @override
  String get legacy_shop_items_in_inventory => 'Nicht platzierte Artikel';

  @override
  String get legacy_shop_unknown_catalogue_item => 'Unbekannter Katalogeintrag';

  @override
  String legacy_shop_quantity(Object p0) {
    return 'Menge: $p0';
  }

  @override
  String legacy_shop_remaining(Object p0) {
    return 'Restmenge: $p0';
  }

  @override
  String get legacy_shop_installed => 'Installiert';

  @override
  String get legacy_shop_place => 'Platzieren';

  @override
  String get legacy_shop_confirm_purchase => 'Kauf bestätigen';

  @override
  String legacy_shop_buy_for_coins(Object p0, Object p1) {
    return '$p0 für $p1 Coins kaufen?';
  }

  @override
  String get legacy_shop_purchase => 'Kaufen';

  @override
  String legacy_shop_was_added_to_your_inventory(Object p0) {
    return '$p0 wurde ins Inventar gelegt.';
  }

  @override
  String legacy_shop_was_placed(Object p0) {
    return '$p0 wurde platziert.';
  }

  @override
  String get legacy_shop_item_not_found => 'Artikel nicht gefunden.';

  @override
  String get legacy_shop_complete_the_course_part_first =>
      'Schließe zuerst den Kursteil ab.';

  @override
  String get legacy_shop_you_do_not_have_enough =>
      'Du hast nicht genügend Coins.';

  @override
  String get legacy_shop_this_item_is_not_in =>
      'Der Artikel ist nicht im Inventar.';

  @override
  String get legacy_shop_this_item_is_already_placed =>
      'Der Artikel ist bereits platziert.';

  @override
  String get legacy_shop_this_item_cannot_be_placed =>
      'Dieser Artikel kann nicht platziert werden.';

  @override
  String get legacy_shop_the_matching_slot_is_already =>
      'Der passende Platz ist bereits belegt.';

  @override
  String legacy_shop_owned(Object p0) {
    return 'Im Inventar: $p0';
  }

  @override
  String get legacy_shop_no_further_details => 'Keine weiteren Angaben';

  @override
  String get legacy_shop_too_expensive => 'Zu teuer';

  @override
  String get legacy_shop_buy => 'Kaufen';

  @override
  String get legacy_shop_lighting => 'Beleuchtung';

  @override
  String get legacy_shop_tent_climate => 'Zelt & Klima';

  @override
  String get legacy_shop_watering => 'Bewässerung';

  @override
  String get legacy_shop_harvest_post_harvest => 'Ernte & Nachernte';

  @override
  String get legacy_shop_plant_slots => 'Pflanzplätze';

  @override
  String get legacy_shop_size => 'Größe';

  @override
  String get legacy_shop_tier => 'Stufe';

  @override
  String get legacy_shop_dimmable => 'Dimmbar';

  @override
  String get legacy_shop_controller_ready => 'Controller-kompatibel';

  @override
  String get legacy_shop_compatible_fan_tier => 'Passende Lüfterstufe';

  @override
  String get legacy_shop_speed_steps => 'Stufen';

  @override
  String get legacy_shop_temperature_sensing => 'Temperaturmessung';

  @override
  String get legacy_shop_humidity_sensing => 'Feuchtemessung';

  @override
  String get legacy_shop_schedule_slots => 'Zeitpläne';

  @override
  String get legacy_shop_lock_type => 'Schlossart';

  @override
  String get legacy_shop_capacity_l => 'Fassungsvermögen (l)';

  @override
  String get legacy_shop_volume_l => 'Volumen (l)';

  @override
  String get legacy_shop_substrate_type => 'Substrattyp';

  @override
  String get legacy_shop_growth_blend => 'Wachstumsdünger';

  @override
  String get legacy_shop_bloom_blend => 'Blütedünger';

  @override
  String get legacy_shop_layers => 'Ebenen';

  @override
  String get legacy_shop_capacity => 'Kapazität';

  @override
  String get legacy_shop_precision_g => 'Genauigkeit (g)';

  @override
  String get legacy_shop_lockable => 'Abschließbar';

  @override
  String get legacy_shop_seeds_per_pack => 'Samen pro Packung';

  @override
  String get legacy_shop_price_tier => 'Preisklasse';

  @override
  String get grow_room_locked_during_your_work_shift =>
      'Während deiner Arbeitsschicht gesperrt';

  @override
  String get grow_room_work_schedule_is_currently_unavailable =>
      'Arbeitszeit-Prüfung derzeit nicht verfügbar';

  @override
  String get grow_room_care_actions_become_available_again =>
      'Pflegeaktionen sind nach Ende der Schicht wieder verfügbar.';

  @override
  String get grow_room_your_selected_job_has_no =>
      'Für deinen ausgewählten Job fehlt noch ein hinterlegter Schichtplan. Aktionen bleiben vorsichtshalber gesperrt.';

  @override
  String get grow_room_tent_climate => 'Klima im Zelt';

  @override
  String get grow_room_temperature => 'Temperatur';

  @override
  String get grow_room_humidity => 'Luftfeuchtigkeit';

  @override
  String get grow_room_air_exchange => 'Luftaustausch';

  @override
  String get grow_room_plants_grow_slots => 'Pflanzen & Pflanzplätze';

  @override
  String get grow_room_up_to_three_slots_in => 'Bis zu drei Plätze im Zelt';

  @override
  String get grow_room_water_amount => 'Gießmenge';

  @override
  String get grow_room_install_a_grow_tent_from =>
      'Installiere zuerst ein Grow-Zelt im Shop.';

  @override
  String grow_room_grow_slot_empty(Object p0) {
    return 'Pflanzplatz $p0 · Frei';
  }

  @override
  String get grow_room_plant => 'Pflanzen';

  @override
  String grow_room_plant_seed_in_slot(Object p0) {
    return 'Samen in Platz $p0 pflanzen';
  }

  @override
  String get grow_room_no_playable_seeds_in_inventory =>
      'Keine spielbaren Samen im Inventar. Kaufe zuerst Saatgut im Seedshop (S02).';

  @override
  String get grow_room_light => 'Leicht';

  @override
  String get grow_room_pre_fed => 'Vorgedüngt';

  @override
  String grow_room_seeds_available(Object p0) {
    return '$p0 Samen verfügbar';
  }

  @override
  String get grow_room_plant_2 => 'Einpflanzen';

  @override
  String grow_room_plant_3(Object p0) {
    return 'Pflanze $p0';
  }

  @override
  String get grow_room_health => 'Gesundheit';

  @override
  String get grow_room_moisture => 'Feuchtigkeit';

  @override
  String get grow_room_stress => 'Stress';

  @override
  String get grow_room_root_health => 'Wurzelgesundheit';

  @override
  String get grow_room_diagnosis => 'Diagnose';

  @override
  String get grow_room_no_notable_symptoms_detected =>
      'Keine auffälligen Symptome erkannt.';

  @override
  String grow_room_water_ml(Object p0) {
    return '$p0 ml gießen';
  }

  @override
  String get grow_room_feed_10 => 'Düngen (+10)';

  @override
  String get grow_room_remove_dead_plant => 'Tote Pflanze entfernen';

  @override
  String get grow_room_equipment_controls => 'Geräte & Steuerung';

  @override
  String get grow_room_light_schedule => 'Licht-Zeitplan';

  @override
  String get grow_room_on => 'Ein';

  @override
  String get grow_room_off => 'Aus';

  @override
  String get grow_room_save_schedule => 'Zeitplan speichern';

  @override
  String get grow_room_lamp_distance => 'Lampenabstand';

  @override
  String get grow_room_apply_distance => 'Abstand übernehmen';

  @override
  String get grow_room_exhaust_fan => 'Abluft';

  @override
  String get grow_room_circulation_fan => 'Umluft';

  @override
  String get grow_room_apply_speed => 'Drehzahl übernehmen';

  @override
  String get grow_room_no_controllable_equipment_installed_plac =>
      'Noch keine steuerbaren Geräte platziert. Installiere Timer, LED-Lampe und Lüfter im Inventar.';

  @override
  String get grow_room_history_appears_as_the_simulation =>
      'Verlaufsdaten erscheinen mit dem Simulationsfortschritt.';

  @override
  String get grow_room_moisture_2 => 'Feuchte';

  @override
  String get grow_room_humidity_2 => 'Luftfeuchte';

  @override
  String get grow_room_recent_actions => 'Letzte Aktionen';

  @override
  String get grow_room_this_action_was_already_applied =>
      'Diese Aktion wurde bereits ausgeführt.';

  @override
  String get grow_room_action_saved => 'Aktion gespeichert.';

  @override
  String get grow_room_unavailable_during_your_work_shift =>
      'Während der Arbeitsschicht nicht möglich.';

  @override
  String get grow_room_the_shift_schedule_is_unavailable =>
      'Der Schichtplan ist nicht verfügbar; die Aktion wurde gesperrt.';

  @override
  String get grow_room_complete_the_related_course_part =>
      'Schließe zuerst den zugehörigen Kursteil ab.';

  @override
  String get grow_room_the_required_equipment_is_not =>
      'Das benötigte Gerät ist nicht installiert.';

  @override
  String get grow_room_the_supplied_value_is_invalid =>
      'Der eingegebene Wert ist ungültig.';

  @override
  String get grow_room_plant_not_found => 'Pflanze nicht gefunden.';

  @override
  String get grow_room_the_plant_is_not_ready =>
      'Die Pflanze ist noch nicht erntereif.';

  @override
  String get grow_room_the_plant_is_not_dead =>
      'Die Pflanze ist nicht abgestorben.';

  @override
  String get grow_room_three_living_plants_already_exist =>
      'Es sind bereits drei lebende Pflanzen vorhanden.';

  @override
  String get grow_room_this_grow_slot_is_unavailable =>
      'Dieser Pflanzplatz ist nicht verfügbar.';

  @override
  String get grow_room_this_strain_is_not_approved =>
      'Diese Sorte ist nicht freigegeben.';

  @override
  String get grow_room_the_required_item_is_not =>
      'Der benötigte Artikel ist nicht im Inventar.';

  @override
  String get grow_room_the_action_could_not_be =>
      'Die Aktion konnte nicht zugeordnet werden.';

  @override
  String get grow_room_seed => 'Samen';

  @override
  String get grow_room_germination => 'Keimung';

  @override
  String get grow_room_seedling => 'Sämling';

  @override
  String get grow_room_vegetative => 'Wachstum';

  @override
  String get grow_room_pre_flowering => 'Vorblüte';

  @override
  String get grow_room_flowering => 'Blüte';

  @override
  String get grow_room_ripe => 'Reif';

  @override
  String grow_room_day(Object p0) {
    return 'Tag $p0';
  }

  @override
  String grow_room_hr(Object p0) {
    return '$p0 Std.';
  }

  @override
  String get grow_room_drooping_leaves => 'Hängende Blätter';

  @override
  String get grow_room_crispy_leaf_tips => 'Trockene Blattspitzen';

  @override
  String get grow_room_yellow_lower_leaves => 'Gelbe untere Blätter';

  @override
  String get grow_room_upward_leaf_curl => 'Nach oben eingerollte Blätter';

  @override
  String get grow_room_white_fuzzy_growth => 'Weißer Flaum';

  @override
  String get grow_room_watering => 'Gießen';

  @override
  String get grow_room_feeding => 'Düngen';

  @override
  String get grow_room_light_schedule_changed => 'Licht-Zeitplan geändert';

  @override
  String get grow_room_lamp_distance_changed => 'Lampenabstand geändert';

  @override
  String get grow_room_fan_adjusted => 'Lüfter eingestellt';

  @override
  String seedshop_unlock_via(Object p0) {
    return 'Freischaltung über: $p0';
  }

  @override
  String dmi_growshop_locked_unlock(Object p0) {
    return 'Gesperrt · Freischaltung: $p0';
  }

  @override
  String get settings_audio_music => 'Musik-Lautstärke';

  @override
  String get settings_audio_sfx => 'Effekt-Lautstärke';

  @override
  String get settings_reminders_title => 'Erinnerungen';

  @override
  String get settings_reminders_hint =>
      'Optionale, neutrale Hinweise, wenn dein Zelt Aufmerksamkeit braucht. Standardmäßig aus.';

  @override
  String get reminder_notification_title => 'GrowCrafter Academy';

  @override
  String get reminder_notification_body =>
      'Dein Zelt wartet auf einen kurzen Check.';

  @override
  String get settings_reminders_interval_label => 'Erinnerungsintervall';

  @override
  String settings_reminders_interval_hours(int hours) {
    return '$hours Std.';
  }

  @override
  String get character_selection_title => 'Dein Charakter';

  @override
  String get character_selection_description =>
      'Wähle deinen Spielercharakter für den Start. Im MVP steht eine Figur zur Verfügung.';

  @override
  String get character_selection_name => 'MVP-Charakter';

  @override
  String get character_selection_character_description =>
      'Dein Charakter begleitet dich durch dein Zuhause und deine Academy.';

  @override
  String get character_selection_future_label =>
      'Weitere Charaktere folgen in einem späteren Update.';

  @override
  String get character_selection_continue => 'Weiter';

  @override
  String get world_scene_growshop => 'Growshop';

  @override
  String get world_scene_seedshop => 'Seedshop';

  @override
  String get world_scene_living_room => 'Wohnzimmer';

  @override
  String get world_scene_bedroom => 'Schlafzimmer & Growzelt';

  @override
  String get world_scene_job_warehouse => 'Warenlager';

  @override
  String get world_scene_disposal_station => 'Entsorgungsstation';

  @override
  String get world_scene_residential_street => 'Wohnstraße';

  @override
  String get world_scene_shopping_street => 'Einkaufsstraße';

  @override
  String get world_scene_balcony => 'Balkon';

  @override
  String get world_scene_city_park => 'Stadtpark';

  @override
  String get city_map_scene_assets_pending =>
      'Szenenassets sind noch nicht freigegeben.';

  @override
  String get world_hud_map => 'Karte';

  @override
  String get world_hud_weather => 'Wetter';

  @override
  String get world_hud_backpack => 'Rucksack';

  @override
  String get world_hud_phone => 'GrowLink';

  @override
  String get world_hud_settings => 'Einstellungen';

  @override
  String get world_hud_tablet => 'Academy-Tablet';

  @override
  String get world_hud_notebook => 'Tagebuch';

  @override
  String get world_hud_bedroom_door => 'Zum Schlafzimmer';

  @override
  String get world_hud_apartment_door => 'Wohnung verlassen';

  @override
  String get world_hud_start_shift => 'Schicht starten';

  @override
  String get world_hud_dispose_surplus => 'Überschuss entsorgen';

  @override
  String get city_map_disposal_locked_reason =>
      'Erst verfügbar, wenn mehr als 50 g trockene Ernte gelagert sind.';

  @override
  String get world_hud_navigation_title => 'Wohin möchtest du gehen?';

  @override
  String get world_hud_back => 'Zurück';

  @override
  String get world_hud_character => 'Spielercharakter';

  @override
  String get world_hud_asset_fallback =>
      'Szenenillustration wird als Ersatzdarstellung angezeigt.';

  @override
  String world_hud_coins(int count) {
    return 'Coins: $count';
  }

  @override
  String world_hud_time(String time) {
    return 'Spielzeit: $time';
  }

  @override
  String get tent_open_action => 'Zum Growzelt gehen';

  @override
  String get tent_opening_action => 'Du gehst zum Growzelt …';

  @override
  String get tent_close_action => 'Zelt schließen';

  @override
  String get tent_zone_ceiling => 'Abluft & Aktivkohlefilter';

  @override
  String get tent_zone_lamp => 'Lampe';

  @override
  String get tent_zone_pole_wall => 'Sensoren, Controller & Lüfter';

  @override
  String tent_zone_plants(int count) {
    return 'Pflanzen ($count/3)';
  }

  @override
  String get tent_zone_utility => 'Werkzeuge & Zubehör';

  @override
  String get tent_finger_check =>
      'Die Fingerprobe hilft dir, die Feuchtigkeit des Substrats einzuschätzen.';

  @override
  String get tent_zip_opening => 'Der Reißverschluss des Zelts wird geöffnet.';

  @override
  String get growlink_no_sensor_title =>
      'Kein Funksensor oder Smart-Controller gekoppelt';

  @override
  String get growlink_no_sensor_body =>
      'Prüfe das Zelt direkt vor Ort. Ohne passende Hardware sind keine Messwerte aus der Ferne verfügbar.';

  @override
  String get growlink_readings_title => 'Verbundene Messwerte';

  @override
  String get growlink_no_readings => 'Noch keine Messwerte empfangen.';

  @override
  String get growlink_alarm_channels => 'Alarmkanäle';

  @override
  String get growlink_quiet_hours => 'Ruhezeit (UTC)';

  @override
  String get growlink_manual_reminder => 'Manuelle Erinnerung';

  @override
  String get growlink_reminder_off => 'Aus';

  @override
  String get growlink_reminder_every_six_hours => 'Alle 6 Stunden';

  @override
  String get growlink_reminder_every_twelve_hours => 'Alle 12 Stunden';

  @override
  String get growlink_reminder_daily => 'Täglich';

  @override
  String get growlink_from => 'Von';

  @override
  String get growlink_until => 'Bis';

  @override
  String get growlink_minimum => 'Minimum';

  @override
  String get growlink_maximum => 'Maximum';

  @override
  String get growlink_cooldown => 'Wartezeit';

  @override
  String growlink_minutes(int count) {
    return '$count Minuten';
  }

  @override
  String get growlink_channel_temp_high => 'Temperatur zu hoch';

  @override
  String get growlink_channel_temp_low => 'Temperatur zu niedrig';

  @override
  String get growlink_channel_humidity_high => 'Luftfeuchte zu hoch';

  @override
  String get growlink_channel_humidity_low => 'Luftfeuchte zu niedrig';

  @override
  String get growlink_channel_vpd => 'VPD außerhalb des Bereichs';

  @override
  String get growlink_channel_light_cycle => 'Lichtzyklus';

  @override
  String get growlink_channel_fan => 'Lüfterstatus';

  @override
  String get growlink_channel_substrate_moisture => 'Substratfeuchte';

  @override
  String get growlink_channel_ph => 'pH-Wert';

  @override
  String get growlink_channel_ec => 'EC-Wert';

  @override
  String get growlink_channel_leaf_temp => 'Blatttemperatur';

  @override
  String get growlink_channel_co2 => 'CO₂-Wert';

  @override
  String get growlink_channel_power => 'Stromversorgung';

  @override
  String get ebook_portrait_hint =>
      'Für die schriftliche Leseansicht wird das Gerät ins Hochformat gedreht. Beim Verlassen kehrt das Spiel ins Querformat zurück.';

  @override
  String get dmi_growshop_remove_equipment => 'Entfernen';

  @override
  String get dmi_growshop_equipment_removed =>
      'Ausrüstung wurde aus dem Growzelt entfernt.';

  @override
  String get grow_inspector_open => '3D-Pflanze untersuchen';
}
