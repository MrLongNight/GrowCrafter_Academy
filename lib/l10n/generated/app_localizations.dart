// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// App name shown in the main app bar.
  ///
  /// In de, this message translates to:
  /// **'GrowCrafter Academy'**
  String get app_shell_title;

  /// No description provided for @home_screen_settings_action.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get home_screen_settings_action;

  /// Main menu tagline.
  ///
  /// In de, this message translates to:
  /// **'Dein Spiel. Dein Wissen. Dein Grow.'**
  String get menu_subtitle;

  /// Open the existing game dashboard.
  ///
  /// In de, this message translates to:
  /// **'Spiel fortsetzen'**
  String get menu_continue;

  /// Start a new game.
  ///
  /// In de, this message translates to:
  /// **'Neues Spiel'**
  String get menu_new_game;

  /// Open the grow room scene.
  ///
  /// In de, this message translates to:
  /// **'Grow-Raum betreten'**
  String get menu_grow_room;

  /// Exit the mobile application.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get menu_exit;

  /// Status shown while the saved game is loading.
  ///
  /// In de, this message translates to:
  /// **'Spielstand wird geladen …'**
  String get menu_waiting;

  /// Title of the new-game overwrite confirmation.
  ///
  /// In de, this message translates to:
  /// **'Neues Spiel starten?'**
  String get menu_new_game_confirm_title;

  /// Warning that starting a new game overwrites the existing save.
  ///
  /// In de, this message translates to:
  /// **'Der bisherige Spielstand wird überschrieben. Dieser Vorgang kann nicht rückgängig gemacht werden.'**
  String get menu_new_game_confirm_body;

  /// Cancel the new-game overwrite confirmation.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get menu_cancel;

  /// Confirm starting a new game.
  ///
  /// In de, this message translates to:
  /// **'Neues Spiel starten'**
  String get menu_confirm;

  /// Skip the startup animation.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get intro_skip;

  /// Academy navigation label or availability hint for home.
  ///
  /// In de, this message translates to:
  /// **'Zuhause'**
  String get academy_nav_home;

  /// Academy navigation label or availability hint for learning.
  ///
  /// In de, this message translates to:
  /// **'Lernen'**
  String get academy_nav_learning;

  /// Academy navigation label or availability hint for shop.
  ///
  /// In de, this message translates to:
  /// **'Shop'**
  String get academy_nav_shop;

  /// Academy navigation label or availability hint for diary.
  ///
  /// In de, this message translates to:
  /// **'Tagebuch'**
  String get academy_nav_diary;

  /// Academy navigation label or availability hint for menu.
  ///
  /// In de, this message translates to:
  /// **'Menü'**
  String get academy_nav_menu;

  /// Academy navigation label or availability hint for unavailable.
  ///
  /// In de, this message translates to:
  /// **'Dieser Bereich ist noch nicht verfügbar.'**
  String get academy_nav_unavailable;

  /// Current in-game coin balance displayed in the Academy shell.
  ///
  /// In de, this message translates to:
  /// **'Coins: {count}'**
  String academy_shell_coins(int count);

  /// Count of active plant slots shown on the home screen.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine aktiven Pflanzen} one{{count} aktive Pflanze} other{{count} aktive Pflanzen}}'**
  String home_screen_active_plants(int count);

  /// No description provided for @settings_screen_title.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings_screen_title;

  /// No description provided for @settings_screen_language_label.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get settings_screen_language_label;

  /// No description provided for @settings_screen_language_system.
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get settings_screen_language_system;

  /// No description provided for @settings_screen_language_german.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get settings_screen_language_german;

  /// No description provided for @settings_screen_language_english.
  ///
  /// In de, this message translates to:
  /// **'Englisch'**
  String get settings_screen_language_english;

  /// Plant stage transition.
  ///
  /// In de, this message translates to:
  /// **'Pflanzenphase geändert: {fromStage} → {toStage}'**
  String game_event_plant_stage_changed(int fromStage, int toStage);

  /// Plant death with localized cause.
  ///
  /// In de, this message translates to:
  /// **'Pflanze abgestorben: {cause}'**
  String game_event_plant_died(String cause);

  /// Plant death cause: neglect.
  ///
  /// In de, this message translates to:
  /// **'Vernachlässigung'**
  String get game_event_death_cause_neglect;

  /// Plant death cause: root rot.
  ///
  /// In de, this message translates to:
  /// **'Wurzelfäule'**
  String get game_event_death_cause_root_rot;

  /// Plant death cause: nutrient burn.
  ///
  /// In de, this message translates to:
  /// **'Nährstoffbrand'**
  String get game_event_death_cause_nutrient_burn;

  /// Plant death cause: mold.
  ///
  /// In de, this message translates to:
  /// **'Schimmel'**
  String get game_event_death_cause_mold;

  /// Plant death cause: heat.
  ///
  /// In de, this message translates to:
  /// **'Hitze'**
  String get game_event_death_cause_heat;

  /// Cause of plant death due to low temperature.
  ///
  /// In de, this message translates to:
  /// **'Kälte'**
  String get game_event_death_cause_cold;

  /// Plant death cause: other.
  ///
  /// In de, this message translates to:
  /// **'Unbekannte Ursache'**
  String get game_event_death_cause_other;

  /// Harvest-ready summary.
  ///
  /// In de, this message translates to:
  /// **'Ernte bereit: {dryWeightGrams} g, Qualität {qualityScore}/100'**
  String game_event_harvest_ready(double dryWeightGrams, int qualityScore);

  /// Scheduled save failure with automatic retry notice.
  ///
  /// In de, this message translates to:
  /// **'Der Spielstand konnte nicht gespeichert werden. Prüfe den freien Speicherplatz. Der erneute Versuch erfolgt automatisch.'**
  String get game_event_save_failed;

  /// Save recovery notice.
  ///
  /// In de, this message translates to:
  /// **'Beschädigter Spielstand wurde aus der Sicherung wiederhergestellt.'**
  String get game_event_save_recovered;

  /// Offline simulation summary.
  ///
  /// In de, this message translates to:
  /// **'Während deiner Abwesenheit: {realMinutes} min real, {simulatedMinutes} min Simulation, {coinsEarned} Coins verdient, {phaseChanges} Phasenwechsel, {warnings} Warnungen, {deaths} Pflanzenverluste.'**
  String game_event_offline_summary(
    int realMinutes,
    int simulatedMinutes,
    int coinsEarned,
    int phaseChanges,
    int warnings,
    int deaths,
  );

  /// Surplus disposal summary.
  ///
  /// In de, this message translates to:
  /// **'{disposedGrams} g Überschuss entsorgt, {remainingGrams} g verbleiben.'**
  String game_event_surplus_disposed(
    double disposedGrams,
    double remainingGrams,
  );

  /// Restore warning: creation timestamp is in the future.
  ///
  /// In de, this message translates to:
  /// **'Der Erstellungszeitpunkt des Spielstands liegt in der Zukunft. Prüfe Datum und Uhrzeit deines Geräts.'**
  String get game_event_save_restore_warning_created_at_future;

  /// Restore warning: last-seen timestamp is in the future.
  ///
  /// In de, this message translates to:
  /// **'Der letzte Spielzeitpunkt liegt in der Zukunft. Prüfe Datum und Uhrzeit deines Geräts.'**
  String get game_event_save_restore_warning_last_seen_future;

  /// Restore warning: last-seen precedes creation.
  ///
  /// In de, this message translates to:
  /// **'Die Zeitstempel des Spielstands sind widersprüchlich.'**
  String get game_event_save_restore_warning_invalid_order;

  /// Notice that a temporary simulation speed boost expired.
  ///
  /// In de, this message translates to:
  /// **'Dein Zeit-Boost ist abgelaufen. Die Simulation läuft mit deinem permanenten Faktor weiter.'**
  String get game_event_boost_expired;

  /// Warning that the device clock moved backwards.
  ///
  /// In de, this message translates to:
  /// **'Die Geräteuhr liegt vor dem letzten Spielzeitpunkt. Es wurde keine Offline-Zeit berechnet.'**
  String get game_event_clock_moved_backwards;

  /// Warning that offline catch-up was capped.
  ///
  /// In de, this message translates to:
  /// **'Die Offline-Simulation wurde auf maximal 60 Tage begrenzt.'**
  String get game_event_catch_up_capped;

  /// Notice that the player unlocked the grow simulation mode.
  ///
  /// In de, this message translates to:
  /// **'Grow-Modus freigeschaltet.'**
  String get game_event_grow_mode_unlocked;

  /// Notice that the player completed a course part or exam.
  ///
  /// In de, this message translates to:
  /// **'Kursteil abgeschlossen.'**
  String get game_event_course_completed;

  /// Notice that the player bought equipment or seeds.
  ///
  /// In de, this message translates to:
  /// **'Ausrüstung oder Samen gekauft.'**
  String get game_event_equipment_purchased;

  /// Notice that the player planted a seed.
  ///
  /// In de, this message translates to:
  /// **'Samen eingepflanzt.'**
  String get game_event_seed_planted;

  /// Notice that the player performed a plant care action.
  ///
  /// In de, this message translates to:
  /// **'Pflegeaktion durchgeführt.'**
  String get game_event_plant_care_performed;

  /// Toggle course exams on or off.
  ///
  /// In de, this message translates to:
  /// **'Teilprüfungen aktivieren'**
  String get settings_screen_exams_enabled;

  /// Explains the alternative course completion rule when exams are disabled.
  ///
  /// In de, this message translates to:
  /// **'Wenn deaktiviert, wird ein Kursteil erst abgeschlossen, wenn alle Basisabschnitte geöffnet und als verstanden markiert sind. Bereits freigeschaltete Kategorien bleiben erhalten.'**
  String get settings_screen_exams_disabled_hint;

  /// No description provided for @home_screen_room_status.
  ///
  /// In de, this message translates to:
  /// **'Status deines Grow-Raums'**
  String get home_screen_room_status;

  /// No description provided for @home_screen_tent_missing.
  ///
  /// In de, this message translates to:
  /// **'Kein Zelt installiert'**
  String get home_screen_tent_missing;

  /// No description provided for @home_screen_tent_installed.
  ///
  /// In de, this message translates to:
  /// **'Zelt installiert'**
  String get home_screen_tent_installed;

  /// No description provided for @home_screen_installed_equipment.
  ///
  /// In de, this message translates to:
  /// **'Installierte Geräte'**
  String get home_screen_installed_equipment;

  /// No description provided for @home_screen_temperature.
  ///
  /// In de, this message translates to:
  /// **'Raumtemperatur'**
  String get home_screen_temperature;

  /// No description provided for @home_screen_humidity.
  ///
  /// In de, this message translates to:
  /// **'Luftfeuchtigkeit'**
  String get home_screen_humidity;

  /// No description provided for @home_screen_simulation_time.
  ///
  /// In de, this message translates to:
  /// **'Spielzeit'**
  String get home_screen_simulation_time;

  /// No description provided for @home_screen_speed_factor.
  ///
  /// In de, this message translates to:
  /// **'Zeitfaktor'**
  String get home_screen_speed_factor;

  /// No description provided for @home_screen_eyebrow.
  ///
  /// In de, this message translates to:
  /// **'DEIN VIRTUELLER GARTEN'**
  String get home_screen_eyebrow;

  /// No description provided for @home_screen_title.
  ///
  /// In de, this message translates to:
  /// **'Dein Grow-Raum'**
  String get home_screen_title;

  /// No description provided for @home_screen_description.
  ///
  /// In de, this message translates to:
  /// **'Behalte Pflanzen, Ressourcen und deinen Fortschritt im Blick.'**
  String get home_screen_description;

  /// No description provided for @home_screen_plants_heading.
  ///
  /// In de, this message translates to:
  /// **'Deine Pflanzen'**
  String get home_screen_plants_heading;

  /// No description provided for @home_screen_empty_slot_message.
  ///
  /// In de, this message translates to:
  /// **'Hier erscheint deine nächste Pflanze.'**
  String get home_screen_empty_slot_message;

  /// No description provided for @grow_room_screen_title.
  ///
  /// In de, this message translates to:
  /// **'DEIN GROW-RAUM'**
  String get grow_room_screen_title;

  /// Count of plants shown in the live grow-room screen.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, one{{count} Pflanze} other{{count} Pflanzen}}'**
  String grow_room_screen_plant_count(int count);

  /// No description provided for @grow_room_screen_live_simulation.
  ///
  /// In de, this message translates to:
  /// **'Grow-Raum · Live-Simulation'**
  String get grow_room_screen_live_simulation;

  /// No description provided for @settings_screen_time_factor_label.
  ///
  /// In de, this message translates to:
  /// **'Simulationsgeschwindigkeit'**
  String get settings_screen_time_factor_label;

  /// No description provided for @settings_screen_time_factor_x1.
  ///
  /// In de, this message translates to:
  /// **'1×'**
  String get settings_screen_time_factor_x1;

  /// No description provided for @settings_screen_time_factor_x2.
  ///
  /// In de, this message translates to:
  /// **'2×'**
  String get settings_screen_time_factor_x2;

  /// No description provided for @settings_screen_delete_save.
  ///
  /// In de, this message translates to:
  /// **'Spielstand löschen'**
  String get settings_screen_delete_save;

  /// No description provided for @settings_screen_delete_save_hint.
  ///
  /// In de, this message translates to:
  /// **'Entfernt den Spielstand und seine Sicherung dauerhaft.'**
  String get settings_screen_delete_save_hint;

  /// No description provided for @settings_screen_delete_save_first.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du deinen Spielstand wirklich löschen? Dieser Schritt kann nicht rückgängig gemacht werden.'**
  String get settings_screen_delete_save_first;

  /// No description provided for @settings_screen_delete_save_final_title.
  ///
  /// In de, this message translates to:
  /// **'Löschen endgültig bestätigen'**
  String get settings_screen_delete_save_final_title;

  /// No description provided for @settings_screen_delete_save_final_body.
  ///
  /// In de, this message translates to:
  /// **'Auch die Sicherung wird gelöscht. Es gibt keine Wiederherstellungsmöglichkeit.'**
  String get settings_screen_delete_save_final_body;

  /// No description provided for @settings_screen_delete_save_final_action.
  ///
  /// In de, this message translates to:
  /// **'Spielstand endgültig löschen'**
  String get settings_screen_delete_save_final_action;

  /// No description provided for @settings_screen_legal_status.
  ///
  /// In de, this message translates to:
  /// **'Rechtsstand'**
  String get settings_screen_legal_status;

  /// Date on which the in-game legal rules were last reviewed.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt geprüft am {date}'**
  String settings_screen_legal_status_reviewed_on(String date);

  /// Legal information disclaimer shown in settings.
  ///
  /// In de, this message translates to:
  /// **'Die Angaben beschreiben den dokumentierten Rechtsstand für die spielinterne Darstellung und ersetzen keine Rechtsberatung. Vor einer Veröffentlichung muss der aktuelle Gesetzestext erneut geprüft werden.'**
  String get settings_screen_legal_status_disclaimer;

  /// No description provided for @harvest_screen_title.
  ///
  /// In de, this message translates to:
  /// **'Ernte & Trocknung'**
  String get harvest_screen_title;

  /// No description provided for @harvest_screen_refresh.
  ///
  /// In de, this message translates to:
  /// **'Mit Simulationszeit abgleichen'**
  String get harvest_screen_refresh;

  /// No description provided for @harvest_screen_sync_failed.
  ///
  /// In de, this message translates to:
  /// **'Ernte-Daten konnten nicht aktualisiert werden.'**
  String get harvest_screen_sync_failed;

  /// No description provided for @harvest_screen_empty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Ernten vorhanden. Reife Pflanzen können im Grow-Raum geerntet werden.'**
  String get harvest_screen_empty;

  /// No description provided for @harvest_screen_pending.
  ///
  /// In de, this message translates to:
  /// **'Ernte wartet auf Berechnung'**
  String get harvest_screen_pending;

  /// No description provided for @harvest_screen_pending_details.
  ///
  /// In de, this message translates to:
  /// **'Dieser ältere Ernte-Eintrag enthält nicht mehr alle Berechnungsdaten.'**
  String get harvest_screen_pending_details;

  /// No description provided for @harvest_screen_stage_drying.
  ///
  /// In de, this message translates to:
  /// **'Trocknung'**
  String get harvest_screen_stage_drying;

  /// No description provided for @harvest_screen_stage_ready_for_curing.
  ///
  /// In de, this message translates to:
  /// **'Trocknung abgeschlossen'**
  String get harvest_screen_stage_ready_for_curing;

  /// No description provided for @harvest_screen_stage_curing.
  ///
  /// In de, this message translates to:
  /// **'Curing'**
  String get harvest_screen_stage_curing;

  /// No description provided for @harvest_screen_stage_stored.
  ///
  /// In de, this message translates to:
  /// **'Eingelagert'**
  String get harvest_screen_stage_stored;

  /// No description provided for @harvest_screen_stage_spoiled.
  ///
  /// In de, this message translates to:
  /// **'Nicht weiterverarbeitbar'**
  String get harvest_screen_stage_spoiled;

  /// No description provided for @harvest_screen_wet_weight.
  ///
  /// In de, this message translates to:
  /// **'Frischgewicht: {grams} g'**
  String harvest_screen_wet_weight(String grams);

  /// No description provided for @harvest_screen_dry_weight.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Trockengewicht: {grams} g'**
  String harvest_screen_dry_weight(String grams);

  /// No description provided for @harvest_screen_drying_progress.
  ///
  /// In de, this message translates to:
  /// **'Trocknungsfortschritt: {percent} %'**
  String harvest_screen_drying_progress(int percent);

  /// No description provided for @harvest_screen_mold_risk.
  ///
  /// In de, this message translates to:
  /// **'Zu hohe Feuchtigkeit hat ein Schimmelrisiko ausgelöst. Dieser Batch kann nicht ins Curing wechseln.'**
  String get harvest_screen_mold_risk;

  /// No description provided for @harvest_screen_start_curing.
  ///
  /// In de, this message translates to:
  /// **'Ins Curing-Glas geben'**
  String get harvest_screen_start_curing;

  /// No description provided for @harvest_screen_curing_days.
  ///
  /// In de, this message translates to:
  /// **'Curing-Zeit: {days} Tage'**
  String harvest_screen_curing_days(String days);

  /// No description provided for @harvest_screen_burp.
  ///
  /// In de, this message translates to:
  /// **'Glas lüften'**
  String get harvest_screen_burp;

  /// No description provided for @harvest_screen_finish_curing.
  ///
  /// In de, this message translates to:
  /// **'Curing abschließen'**
  String get harvest_screen_finish_curing;

  /// No description provided for @harvest_screen_stored_notice.
  ///
  /// In de, this message translates to:
  /// **'Die Ernte ist im Lager verfügbar.'**
  String get harvest_screen_stored_notice;

  /// No description provided for @harvest_screen_spoiled_notice.
  ///
  /// In de, this message translates to:
  /// **'Die Trocknung wurde wegen anhaltend hoher Feuchtigkeit als fehlgeschlagen markiert.'**
  String get harvest_screen_spoiled_notice;

  /// No description provided for @harvest_screen_harvest_action.
  ///
  /// In de, this message translates to:
  /// **'Ernten'**
  String get harvest_screen_harvest_action;

  /// No description provided for @harvest_screen_report_title.
  ///
  /// In de, this message translates to:
  /// **'Erntebericht'**
  String get harvest_screen_report_title;

  /// No description provided for @harvest_screen_report_score.
  ///
  /// In de, this message translates to:
  /// **'Qualität: {score}/100 · {stars} Sterne'**
  String harvest_screen_report_score(int score, int stars);

  /// No description provided for @harvest_screen_recommendations.
  ///
  /// In de, this message translates to:
  /// **'Lernempfehlungen'**
  String get harvest_screen_recommendations;

  /// No description provided for @harvest_screen_component_genetics.
  ///
  /// In de, this message translates to:
  /// **'Genetik'**
  String get harvest_screen_component_genetics;

  /// No description provided for @harvest_screen_component_care.
  ///
  /// In de, this message translates to:
  /// **'Pflege'**
  String get harvest_screen_component_care;

  /// No description provided for @harvest_screen_component_timing.
  ///
  /// In de, this message translates to:
  /// **'Erntezeitpunkt'**
  String get harvest_screen_component_timing;

  /// No description provided for @harvest_screen_component_dry_cure.
  ///
  /// In de, this message translates to:
  /// **'Trocknung & Curing'**
  String get harvest_screen_component_dry_cure;

  /// No description provided for @harvest_screen_component_cleanliness.
  ///
  /// In de, this message translates to:
  /// **'Sauberkeit'**
  String get harvest_screen_component_cleanliness;

  /// No description provided for @harvest_screen_component_equipment.
  ///
  /// In de, this message translates to:
  /// **'Ausstattung'**
  String get harvest_screen_component_equipment;

  /// No description provided for @harvest_screen_learn_genetics.
  ///
  /// In de, this message translates to:
  /// **'Genetik-Grundlagen'**
  String get harvest_screen_learn_genetics;

  /// No description provided for @harvest_screen_learn_care.
  ///
  /// In de, this message translates to:
  /// **'Pflanzenpflege'**
  String get harvest_screen_learn_care;

  /// No description provided for @harvest_screen_learn_timing.
  ///
  /// In de, this message translates to:
  /// **'Erntereife erkennen'**
  String get harvest_screen_learn_timing;

  /// No description provided for @harvest_screen_learn_dry_cure.
  ///
  /// In de, this message translates to:
  /// **'Trocknung und Curing'**
  String get harvest_screen_learn_dry_cure;

  /// No description provided for @harvest_screen_learn_cleanliness.
  ///
  /// In de, this message translates to:
  /// **'Hygiene und Sauberkeit'**
  String get harvest_screen_learn_cleanliness;

  /// No description provided for @harvest_screen_learn_equipment.
  ///
  /// In de, this message translates to:
  /// **'Klima-Ausstattung'**
  String get harvest_screen_learn_equipment;

  /// No description provided for @harvest_screen_storage_title.
  ///
  /// In de, this message translates to:
  /// **'Lagerbestand'**
  String get harvest_screen_storage_title;

  /// No description provided for @harvest_screen_storage_total.
  ///
  /// In de, this message translates to:
  /// **'Gesamtbestand: {grams} g'**
  String harvest_screen_storage_total(String grams);

  /// No description provided for @harvest_screen_storage_legal.
  ///
  /// In de, this message translates to:
  /// **'Innerhalb der 50-g-Grenze'**
  String get harvest_screen_storage_legal;

  /// No description provided for @harvest_screen_storage_admin.
  ///
  /// In de, this message translates to:
  /// **'Über der 50-g-Grenze: Überschuss muss entsorgt werden'**
  String get harvest_screen_storage_admin;

  /// No description provided for @harvest_screen_storage_criminal.
  ///
  /// In de, this message translates to:
  /// **'Über der 60-g-Schwelle: Bestand sofort reduzieren'**
  String get harvest_screen_storage_criminal;

  /// No description provided for @harvest_screen_dispose_surplus.
  ///
  /// In de, this message translates to:
  /// **'Überschuss entsorgen'**
  String get harvest_screen_dispose_surplus;

  /// No description provided for @harvest_screen_disposal_title.
  ///
  /// In de, this message translates to:
  /// **'Überschussentsorgung'**
  String get harvest_screen_disposal_title;

  /// No description provided for @harvest_screen_disposal_body.
  ///
  /// In de, this message translates to:
  /// **'Lege für jede Ernte fest, wie viel im Lager verbleibt. Die Summe darf höchstens {grams} g betragen.'**
  String harvest_screen_disposal_body(String grams);

  /// No description provided for @harvest_screen_disposal_confirm.
  ///
  /// In de, this message translates to:
  /// **'Auswahl bestätigen'**
  String get harvest_screen_disposal_confirm;

  /// No description provided for @harvest_screen_disposal_result.
  ///
  /// In de, this message translates to:
  /// **'{disposed} g entsorgt · {remaining} g verbleiben'**
  String harvest_screen_disposal_result(String disposed, String remaining);

  /// No description provided for @harvest_screen_disposal_invalid.
  ///
  /// In de, this message translates to:
  /// **'Die Auswahl ist ungültig oder liegt weiterhin über der zulässigen Grenze.'**
  String get harvest_screen_disposal_invalid;

  /// No description provided for @harvest_screen_stage_completed.
  ///
  /// In de, this message translates to:
  /// **'Abgeschlossen'**
  String get harvest_screen_stage_completed;

  /// No description provided for @harvest_screen_complete_action.
  ///
  /// In de, this message translates to:
  /// **'Ernte abschließen'**
  String get harvest_screen_complete_action;

  /// No description provided for @harvest_screen_complete_notice.
  ///
  /// In de, this message translates to:
  /// **'Der Grow wurde abgeschlossen. Der Bestand bleibt im Lager dokumentiert.'**
  String get harvest_screen_complete_notice;

  /// No description provided for @harvest_screen_stage_disposed.
  ///
  /// In de, this message translates to:
  /// **'Entsorgt'**
  String get harvest_screen_stage_disposed;

  /// No description provided for @harvest_screen_dispose_waste.
  ///
  /// In de, this message translates to:
  /// **'Abfall entsorgen'**
  String get harvest_screen_dispose_waste;

  /// No description provided for @harvest_screen_waste_disposed_notice.
  ///
  /// In de, this message translates to:
  /// **'Der verdorbene Batch wurde als Abfall zur Entsorgung markiert.'**
  String get harvest_screen_waste_disposed_notice;

  /// No description provided for @harvest_screen_legal_info_title.
  ///
  /// In de, this message translates to:
  /// **'Rechtliche Hinweise zur Besitzgrenze'**
  String get harvest_screen_legal_info_title;

  /// No description provided for @harvest_screen_legal_public_limit.
  ///
  /// In de, this message translates to:
  /// **'Unterwegs gilt eine Grenze von {grams} g getrocknetem Pflanzenmaterial.'**
  String harvest_screen_legal_public_limit(String grams);

  /// No description provided for @harvest_screen_legal_residence_limit.
  ///
  /// In de, this message translates to:
  /// **'Am Wohnsitz gilt eine Grenze von {grams} g getrocknetem Pflanzenmaterial insgesamt. Blüten und anderes getrocknetes Pflanzenmaterial wie Zuckerblätter zählen mit.'**
  String harvest_screen_legal_residence_limit(String grams);

  /// No description provided for @harvest_screen_legal_criminal_threshold.
  ///
  /// In de, this message translates to:
  /// **'Mehr als {grams} g am Wohnsitz überschreiten die strafrechtliche Schwelle. Die spielinterne Anzeige ersetzt keine individuelle Rechtsprüfung.'**
  String harvest_screen_legal_criminal_threshold(String grams);

  /// No description provided for @harvest_screen_legal_disposal.
  ///
  /// In de, this message translates to:
  /// **'Überschuss darf nicht weitergegeben werden, sondern muss vernichtet werden. Konkrete Entsorgungswege können lokal unterschiedlich sein; beachte die örtlichen Vorgaben.'**
  String get harvest_screen_legal_disposal;

  /// No description provided for @harvest_screen_legal_disclaimer.
  ///
  /// In de, this message translates to:
  /// **'Rechtsstand: {date}. Diese Angaben dienen nur der spielinternen Darstellung und sind keine Rechtsberatung.'**
  String harvest_screen_legal_disclaimer(String date);

  /// No description provided for @harvest_screen_disposal_harvest_amount.
  ///
  /// In de, this message translates to:
  /// **'Ernte {number} · {grams} g'**
  String harvest_screen_disposal_harvest_amount(String number, String grams);

  /// No description provided for @harvest_screen_component_score.
  ///
  /// In de, this message translates to:
  /// **'{score} %'**
  String harvest_screen_component_score(String score);

  /// No description provided for @harvest_screen_recommendation_item.
  ///
  /// In de, this message translates to:
  /// **'• {recommendation}'**
  String harvest_screen_recommendation_item(String recommendation);

  /// No description provided for @journal_grow_journal.
  ///
  /// In de, this message translates to:
  /// **'Grow-Tagebuch'**
  String get journal_grow_journal;

  /// No description provided for @journal_no_journal_entries_yet_start.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Tagebucheinträge vorhanden. Starte deinen ersten Grow im Grow-Raum.'**
  String get journal_no_journal_entries_yet_start;

  /// No description provided for @journal_climate_plant_timeline.
  ///
  /// In de, this message translates to:
  /// **'Klima- & Pflanzenverlauf ({p0})'**
  String journal_climate_plant_timeline(Object p0);

  /// No description provided for @journal_moisture_stress.
  ///
  /// In de, this message translates to:
  /// **'Wasser: {p0} % · Stress: {p1} %'**
  String journal_moisture_stress(Object p0, Object p1);

  /// No description provided for @journal_recent_actions.
  ///
  /// In de, this message translates to:
  /// **'Letzte Aktionen ({p0})'**
  String journal_recent_actions(Object p0);

  /// No description provided for @age_gate_growcrafter_academy_is_available_to.
  ///
  /// In de, this message translates to:
  /// **'GrowCrafter Academy ist erst ab 18 Jahren verfügbar.'**
  String get age_gate_growcrafter_academy_is_available_to;

  /// No description provided for @age_gate_no_age_information_has_been.
  ///
  /// In de, this message translates to:
  /// **'Es wurden keine Altersdaten gespeichert.'**
  String get age_gate_no_age_information_has_been;

  /// No description provided for @age_gate_back.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get age_gate_back;

  /// No description provided for @age_gate_age_confirmation.
  ///
  /// In de, this message translates to:
  /// **'Altersbestätigung'**
  String get age_gate_age_confirmation;

  /// No description provided for @age_gate_this_learning_game_is_intended.
  ///
  /// In de, this message translates to:
  /// **'Dieses Lernspiel richtet sich ausschließlich an Erwachsene. Bitte bestätige, dass du mindestens 18 Jahre alt bist.'**
  String get age_gate_this_learning_game_is_intended;

  /// No description provided for @age_gate_i_am_at_least_18.
  ///
  /// In de, this message translates to:
  /// **'Ich bin mindestens 18 Jahre alt'**
  String get age_gate_i_am_at_least_18;

  /// No description provided for @age_gate_no_i_am_under_18.
  ///
  /// In de, this message translates to:
  /// **'Nein, ich bin unter 18'**
  String get age_gate_no_i_am_under_18;

  /// No description provided for @age_gate_no_date_of_birth_is.
  ///
  /// In de, this message translates to:
  /// **'Es wird kein Geburtsdatum abgefragt. Gespeichert wird ausschließlich die Bestätigung mit Zeitstempel.'**
  String get age_gate_no_date_of_birth_is;

  /// No description provided for @legal_notice_legal_notice.
  ///
  /// In de, this message translates to:
  /// **'Rechtlicher Hinweis'**
  String get legal_notice_legal_notice;

  /// No description provided for @legal_notice_growcrafter_academy_depicts_a_virtual.
  ///
  /// In de, this message translates to:
  /// **'GrowCrafter Academy bildet ein virtuelles Szenario in Deutschland ab. Die dargestellten Regeln orientieren sich am Konsumcannabisgesetz (KCanG).'**
  String get legal_notice_growcrafter_academy_depicts_a_virtual;

  /// No description provided for @legal_notice_legal_reference_date_for_this.
  ///
  /// In de, this message translates to:
  /// **'Rechtsstand dieser Lernspiel-Version: {p0}. Gesetze können sich ändern. Maßgeblich sind ausschließlich die jeweils geltenden amtlichen Regelungen.'**
  String legal_notice_legal_reference_date_for_this(Object p0);

  /// No description provided for @legal_notice_this_app_is_an_educational.
  ///
  /// In de, this message translates to:
  /// **'Die App ist ein Lernspiel und keine Rechts- oder Gesundheitsberatung. Sie fordert nicht zu rechtswidrigen Handlungen auf und ersetzt keine Prüfung der geltenden Vorschriften.'**
  String get legal_notice_this_app_is_an_educational;

  /// No description provided for @legal_notice_i_have_read_and_understood.
  ///
  /// In de, this message translates to:
  /// **'Ich habe den Hinweis gelesen und verstanden.'**
  String get legal_notice_i_have_read_and_understood;

  /// No description provided for @legal_notice_continue.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get legal_notice_continue;

  /// No description provided for @settings_extra_log_export_saved.
  ///
  /// In de, this message translates to:
  /// **'Log-Export erstellt'**
  String get settings_extra_log_export_saved;

  /// No description provided for @settings_extra_log_export_failed.
  ///
  /// In de, this message translates to:
  /// **'Log-Export fehlgeschlagen'**
  String get settings_extra_log_export_failed;

  /// No description provided for @settings_extra_backup_import.
  ///
  /// In de, this message translates to:
  /// **'Sicherung & Import'**
  String get settings_extra_backup_import;

  /// No description provided for @settings_extra_supports_android_auto_backup_manually.
  ///
  /// In de, this message translates to:
  /// **'Android Auto Backup aktivierbar · Spielstand manuell exportieren oder importieren'**
  String get settings_extra_supports_android_auto_backup_manually;

  /// No description provided for @settings_extra_export_logs.
  ///
  /// In de, this message translates to:
  /// **'Logs exportieren'**
  String get settings_extra_export_logs;

  /// No description provided for @settings_extra_export_local_diagnostic_logs_no.
  ///
  /// In de, this message translates to:
  /// **'Diagnose-Logs lokal exportieren. Es werden keine personenbezogenen Daten erhoben.'**
  String get settings_extra_export_local_diagnostic_logs_no;

  /// No description provided for @settings_extra_app_version.
  ///
  /// In de, this message translates to:
  /// **'App-Version'**
  String get settings_extra_app_version;

  /// No description provided for @settings_extra_debug_menu.
  ///
  /// In de, this message translates to:
  /// **'Debug-Menü'**
  String get settings_extra_debug_menu;

  /// No description provided for @settings_extra_available_in_debug_builds_only.
  ///
  /// In de, this message translates to:
  /// **'Nur im Debug-Build verfügbar'**
  String get settings_extra_available_in_debug_builds_only;

  /// No description provided for @backup_dialog_please_paste_a_savegame_json.
  ///
  /// In de, this message translates to:
  /// **'Bitte füge zuerst einen Spielstand-JSON-Text ein.'**
  String get backup_dialog_please_paste_a_savegame_json;

  /// No description provided for @backup_dialog_savegame_imported_successfully.
  ///
  /// In de, this message translates to:
  /// **'Spielstand erfolgreich importiert.'**
  String get backup_dialog_savegame_imported_successfully;

  /// No description provided for @backup_dialog_android_auto_backup_automatically_backs.
  ///
  /// In de, this message translates to:
  /// **'Android Auto Backup sichert den lokalen Spielstand automatisch (bis 25 MB), sofern auf dem Gerät aktiviert.'**
  String get backup_dialog_android_auto_backup_automatically_backs;

  /// No description provided for @backup_dialog_notice_all_coins_are_stored.
  ///
  /// In de, this message translates to:
  /// **'Hinweis: Alle Coins sind ausschließlich im lokalen Spielstand gespeichert. Ein Import überschreibt deinen aktuellen Spielstand inklusive Coins.'**
  String get backup_dialog_notice_all_coins_are_stored;

  /// No description provided for @backup_dialog_export.
  ///
  /// In de, this message translates to:
  /// **'Export'**
  String get backup_dialog_export;

  /// No description provided for @backup_dialog_import.
  ///
  /// In de, this message translates to:
  /// **'Import'**
  String get backup_dialog_import;

  /// No description provided for @backup_dialog_exported_json.
  ///
  /// In de, this message translates to:
  /// **'Exportierte JSON-Daten:'**
  String get backup_dialog_exported_json;

  /// No description provided for @backup_dialog_shareable_file_path.
  ///
  /// In de, this message translates to:
  /// **'Freigebbarer Dateipfad:'**
  String get backup_dialog_shareable_file_path;

  /// No description provided for @backup_dialog_copied.
  ///
  /// In de, this message translates to:
  /// **'In Zwischenablage kopiert'**
  String get backup_dialog_copied;

  /// No description provided for @backup_dialog_copy.
  ///
  /// In de, this message translates to:
  /// **'In Zwischenablage kopieren'**
  String get backup_dialog_copy;

  /// No description provided for @backup_dialog_export_savegame.
  ///
  /// In de, this message translates to:
  /// **'Spielstand exportieren'**
  String get backup_dialog_export_savegame;

  /// No description provided for @backup_dialog_pick_json_file.
  ///
  /// In de, this message translates to:
  /// **'JSON-Datei wählen'**
  String get backup_dialog_pick_json_file;

  /// No description provided for @backup_dialog_savegame_json.
  ///
  /// In de, this message translates to:
  /// **'Spielstand-JSON'**
  String get backup_dialog_savegame_json;

  /// No description provided for @backup_dialog_paste_json_here.
  ///
  /// In de, this message translates to:
  /// **'JSON hier einfügen …'**
  String get backup_dialog_paste_json_here;

  /// No description provided for @backup_dialog_import_savegame.
  ///
  /// In de, this message translates to:
  /// **'Spielstand importieren'**
  String get backup_dialog_import_savegame;

  /// No description provided for @backup_dialog_overwrite_your_current_savegame_this.
  ///
  /// In de, this message translates to:
  /// **'Aktuellen Spielstand wirklich überschreiben? Dieser Schritt ersetzt auch deinen gespeicherten Coin-Stand.'**
  String get backup_dialog_overwrite_your_current_savegame_this;

  /// No description provided for @backup_dialog_confirm_overwrite.
  ///
  /// In de, this message translates to:
  /// **'Überschreiben bestätigen'**
  String get backup_dialog_confirm_overwrite;

  /// No description provided for @debug_menu_no_savegame_loaded.
  ///
  /// In de, this message translates to:
  /// **'Kein Spielstand geladen.'**
  String get debug_menu_no_savegame_loaded;

  /// No description provided for @debug_menu_save_json_snapshot.
  ///
  /// In de, this message translates to:
  /// **'Save-JSON-Snapshot'**
  String get debug_menu_save_json_snapshot;

  /// No description provided for @debug_menu_game_state.
  ///
  /// In de, this message translates to:
  /// **'Spielzustand'**
  String get debug_menu_game_state;

  /// No description provided for @debug_menu_rng_seed.
  ///
  /// In de, this message translates to:
  /// **'RNG-Seed'**
  String get debug_menu_rng_seed;

  /// No description provided for @debug_menu_sim_clock.
  ///
  /// In de, this message translates to:
  /// **'Sim-Uhr'**
  String get debug_menu_sim_clock;

  /// No description provided for @debug_menu_coins.
  ///
  /// In de, this message translates to:
  /// **'Coins'**
  String get debug_menu_coins;

  /// No description provided for @debug_menu_plants.
  ///
  /// In de, this message translates to:
  /// **'Pflanzen'**
  String get debug_menu_plants;

  /// No description provided for @debug_menu_time_actions.
  ///
  /// In de, this message translates to:
  /// **'Zeit & Aktionen'**
  String get debug_menu_time_actions;

  /// No description provided for @debug_menu_k_500_coins.
  ///
  /// In de, this message translates to:
  /// **'+500 Coins'**
  String get debug_menu_k_500_coins;

  /// No description provided for @debug_menu_unlock_mvp_core.
  ///
  /// In de, this message translates to:
  /// **'MVP-Kern freischalten'**
  String get debug_menu_unlock_mvp_core;

  /// No description provided for @debug_menu_advance_plant_stage.
  ///
  /// In de, this message translates to:
  /// **'Pflanzenphase +1'**
  String get debug_menu_advance_plant_stage;

  /// No description provided for @debug_menu_recent_logs.
  ///
  /// In de, this message translates to:
  /// **'Letzte Log-Zeilen'**
  String get debug_menu_recent_logs;

  /// No description provided for @debug_menu_refresh_logs.
  ///
  /// In de, this message translates to:
  /// **'Logs aktualisieren'**
  String get debug_menu_refresh_logs;

  /// No description provided for @debug_menu_no_log_entries_available.
  ///
  /// In de, this message translates to:
  /// **'Keine Log-Einträge vorhanden.'**
  String get debug_menu_no_log_entries_available;

  /// No description provided for @offline_summary_while_you_were_away.
  ///
  /// In de, this message translates to:
  /// **'Während du weg warst'**
  String get offline_summary_while_you_were_away;

  /// No description provided for @offline_summary_real_time_elapsed.
  ///
  /// In de, this message translates to:
  /// **'Echtzeit vergangen'**
  String get offline_summary_real_time_elapsed;

  /// No description provided for @offline_summary_simulation_time.
  ///
  /// In de, this message translates to:
  /// **'Simulationszeit'**
  String get offline_summary_simulation_time;

  /// No description provided for @offline_summary_stage_changes.
  ///
  /// In de, this message translates to:
  /// **'Phasenwechsel'**
  String get offline_summary_stage_changes;

  /// No description provided for @offline_summary_coins_earned.
  ///
  /// In de, this message translates to:
  /// **'Verdienst'**
  String get offline_summary_coins_earned;

  /// No description provided for @offline_summary_plant_losses.
  ///
  /// In de, this message translates to:
  /// **'Pflanzenverluste'**
  String get offline_summary_plant_losses;

  /// No description provided for @offline_summary_warnings.
  ///
  /// In de, this message translates to:
  /// **'Hinweise'**
  String get offline_summary_warnings;

  /// No description provided for @offline_summary_the_device_clock_was_earlier.
  ///
  /// In de, this message translates to:
  /// **'Die Geräteuhr lag vor dem letzten Spielstand. Die Zeit wurde nicht zurückgerechnet.'**
  String get offline_summary_the_device_clock_was_earlier;

  /// No description provided for @offline_summary_offline_simulation_was_limited_to.
  ///
  /// In de, this message translates to:
  /// **'Die Offline-Simulation wurde auf die zulässige Höchstdauer begrenzt.'**
  String get offline_summary_offline_simulation_was_limited_to;

  /// No description provided for @death_report_plant_lost.
  ///
  /// In de, this message translates to:
  /// **'Pflanze verloren'**
  String get death_report_plant_lost;

  /// No description provided for @death_report_cause.
  ///
  /// In de, this message translates to:
  /// **'Ursache: '**
  String get death_report_cause;

  /// No description provided for @death_report_recent_timeline.
  ///
  /// In de, this message translates to:
  /// **'Verlauf der letzten Tage'**
  String get death_report_recent_timeline;

  /// No description provided for @death_report_there_are_not_enough_saved.
  ///
  /// In de, this message translates to:
  /// **'Für diesen Zeitraum liegen nicht genügend Messwerte vor.'**
  String get death_report_there_are_not_enough_saved;

  /// No description provided for @death_report_contributing_factors.
  ///
  /// In de, this message translates to:
  /// **'Begünstigende Faktoren'**
  String get death_report_contributing_factors;

  /// No description provided for @death_report_related_learning_content.
  ///
  /// In de, this message translates to:
  /// **'Passende Lerninhalte'**
  String get death_report_related_learning_content;

  /// No description provided for @death_report_close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get death_report_close;

  /// No description provided for @death_report_start_a_new_grow.
  ///
  /// In de, this message translates to:
  /// **'Neuen Grow starten'**
  String get death_report_start_a_new_grow;

  /// No description provided for @death_report_heat_damage.
  ///
  /// In de, this message translates to:
  /// **'Hitzeschaden'**
  String get death_report_heat_damage;

  /// No description provided for @death_report_cold_damage.
  ///
  /// In de, this message translates to:
  /// **'Kälteschaden'**
  String get death_report_cold_damage;

  /// No description provided for @death_report_underwatering.
  ///
  /// In de, this message translates to:
  /// **'Zu wenig Wasser'**
  String get death_report_underwatering;

  /// No description provided for @death_report_overwatering.
  ///
  /// In de, this message translates to:
  /// **'Zu viel Wasser'**
  String get death_report_overwatering;

  /// No description provided for @death_report_nutrient_deficiency.
  ///
  /// In de, this message translates to:
  /// **'Nährstoffmangel'**
  String get death_report_nutrient_deficiency;

  /// No description provided for @death_report_heat_stress.
  ///
  /// In de, this message translates to:
  /// **'Hitzestress'**
  String get death_report_heat_stress;

  /// No description provided for @death_report_cold_stress.
  ///
  /// In de, this message translates to:
  /// **'Kältestress'**
  String get death_report_cold_stress;

  /// No description provided for @death_report_elevated_humidity.
  ///
  /// In de, this message translates to:
  /// **'Erhöhte Luftfeuchtigkeit'**
  String get death_report_elevated_humidity;

  /// No description provided for @death_report_low_humidity.
  ///
  /// In de, this message translates to:
  /// **'Niedrige Luftfeuchtigkeit'**
  String get death_report_low_humidity;

  /// No description provided for @death_report_mold_pressure.
  ///
  /// In de, this message translates to:
  /// **'Schimmeldruck'**
  String get death_report_mold_pressure;

  /// No description provided for @death_report_insufficient_light.
  ///
  /// In de, this message translates to:
  /// **'Zu wenig Licht'**
  String get death_report_insufficient_light;

  /// No description provided for @death_report_lamp_too_close.
  ///
  /// In de, this message translates to:
  /// **'Lampe zu nah'**
  String get death_report_lamp_too_close;

  /// No description provided for @death_report_substrate_ph_outside_range.
  ///
  /// In de, this message translates to:
  /// **'Substrat-pH außerhalb des Bereichs'**
  String get death_report_substrate_ph_outside_range;

  /// No description provided for @death_report_germination_failed.
  ///
  /// In de, this message translates to:
  /// **'Keimung fehlgeschlagen'**
  String get death_report_germination_failed;

  /// No description provided for @death_report_watering.
  ///
  /// In de, this message translates to:
  /// **'Wasser & Gießen'**
  String get death_report_watering;

  /// No description provided for @death_report_nutrients.
  ///
  /// In de, this message translates to:
  /// **'Nährstoffe'**
  String get death_report_nutrients;

  /// No description provided for @death_report_climate_humidity.
  ///
  /// In de, this message translates to:
  /// **'Klima & Luftfeuchtigkeit'**
  String get death_report_climate_humidity;

  /// No description provided for @death_report_lighting.
  ///
  /// In de, this message translates to:
  /// **'Licht & Beleuchtung'**
  String get death_report_lighting;

  /// No description provided for @death_report_substrate_pots.
  ///
  /// In de, this message translates to:
  /// **'Substrat & Töpfe'**
  String get death_report_substrate_pots;

  /// No description provided for @death_report_seeds_genetics.
  ///
  /// In de, this message translates to:
  /// **'Samen & Genetik'**
  String get death_report_seeds_genetics;

  /// No description provided for @dmi_growshop_purchased.
  ///
  /// In de, this message translates to:
  /// **'Gekauft: {p0}'**
  String dmi_growshop_purchased(Object p0);

  /// No description provided for @dmi_growshop_equipment_installed.
  ///
  /// In de, this message translates to:
  /// **'Ausrüstung platziert.'**
  String get dmi_growshop_equipment_installed;

  /// No description provided for @dmi_growshop_grow_shop_s01.
  ///
  /// In de, this message translates to:
  /// **'Growshop (S01)'**
  String get dmi_growshop_grow_shop_s01;

  /// No description provided for @dmi_growshop_seed_shop.
  ///
  /// In de, this message translates to:
  /// **'Seedshop'**
  String get dmi_growshop_seed_shop;

  /// No description provided for @dmi_growshop_catalogue.
  ///
  /// In de, this message translates to:
  /// **'Sortiment'**
  String get dmi_growshop_catalogue;

  /// No description provided for @dmi_growshop_inventory.
  ///
  /// In de, this message translates to:
  /// **'Inventar'**
  String get dmi_growshop_inventory;

  /// No description provided for @dmi_growshop_loading_savegame.
  ///
  /// In de, this message translates to:
  /// **'Spielstand wird geladen.'**
  String get dmi_growshop_loading_savegame;

  /// No description provided for @dmi_growshop_counter_show_all_mvp_items.
  ///
  /// In de, this message translates to:
  /// **'Theke · Alle MVP-Artikel anzeigen'**
  String get dmi_growshop_counter_show_all_mvp_items;

  /// No description provided for @dmi_growshop_demo_tent_filter_tents_structures.
  ///
  /// In de, this message translates to:
  /// **'Demo-Zelt · Zelte & Strukturen filtern'**
  String get dmi_growshop_demo_tent_filter_tents_structures;

  /// No description provided for @dmi_growshop_door_go_to_seed_shop.
  ///
  /// In de, this message translates to:
  /// **'Tür · Zum Seedshop (S02) wechseln'**
  String get dmi_growshop_door_go_to_seed_shop;

  /// No description provided for @dmi_growshop_all_mvp.
  ///
  /// In de, this message translates to:
  /// **'Alle MVP ({p0})'**
  String dmi_growshop_all_mvp(Object p0);

  /// No description provided for @dmi_growshop_inventory_is_empty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Artikel im Inventar.'**
  String get dmi_growshop_inventory_is_empty;

  /// No description provided for @dmi_growshop_qty_remaining.
  ///
  /// In de, this message translates to:
  /// **'Menge: {p0} · Rest: {p1}'**
  String dmi_growshop_qty_remaining(Object p0, Object p1);

  /// No description provided for @dmi_growshop_qty.
  ///
  /// In de, this message translates to:
  /// **'Menge: {p0}'**
  String dmi_growshop_qty(Object p0);

  /// No description provided for @dmi_growshop_pots_installed_3.
  ///
  /// In de, this message translates to:
  /// **'Töpfe platziert: {p0}/3'**
  String dmi_growshop_pots_installed_3(Object p0);

  /// No description provided for @dmi_growshop_install.
  ///
  /// In de, this message translates to:
  /// **'Platzieren'**
  String get dmi_growshop_install;

  /// No description provided for @dmi_growshop_complete_the_required_academy_unit.
  ///
  /// In de, this message translates to:
  /// **'Zuerst die zugehörige Kurs-Einheit abschließen.'**
  String get dmi_growshop_complete_the_required_academy_unit;

  /// No description provided for @dmi_growshop_insufficient_coins.
  ///
  /// In de, this message translates to:
  /// **'Nicht genügend Coins vorhanden.'**
  String get dmi_growshop_insufficient_coins;

  /// No description provided for @dmi_growshop_maximum_installation_limit_3_pots.
  ///
  /// In de, this message translates to:
  /// **'Maximale Platzierungsanzahl (3 Töpfe) erreicht.'**
  String get dmi_growshop_maximum_installation_limit_3_pots;

  /// No description provided for @dmi_growshop_action_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Aktion nicht verfügbar.'**
  String get dmi_growshop_action_unavailable;

  /// No description provided for @seedshop_purchased_seed_pack.
  ///
  /// In de, this message translates to:
  /// **'Saatgut-Pack gekauft: {p0}'**
  String seedshop_purchased_seed_pack(Object p0);

  /// No description provided for @seedshop_seed_shop_s02.
  ///
  /// In de, this message translates to:
  /// **'Seedshop (S02)'**
  String get seedshop_seed_shop_s02;

  /// No description provided for @seedshop_viewing_window_switch_to_counter.
  ///
  /// In de, this message translates to:
  /// **'Sichtfenster · Zur Tresen-Nahansicht wechseln'**
  String get seedshop_viewing_window_switch_to_counter;

  /// No description provided for @seedshop_back_to_cleanroom_view.
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Reinraum-Ansicht'**
  String get seedshop_back_to_cleanroom_view;

  /// No description provided for @seedshop_seeds_offers.
  ///
  /// In de, this message translates to:
  /// **'Saatgut ({p0} Angebote)'**
  String seedshop_seeds_offers(Object p0);

  /// No description provided for @seedshop_clones_available_from_phase_f1.
  ///
  /// In de, this message translates to:
  /// **'Stecklinge ({p0} · erst ab Phase F1)'**
  String seedshop_clones_available_from_phase_f1(Object p0);

  /// No description provided for @seedshop_disabled_in_mvp_phase_f1.
  ///
  /// In de, this message translates to:
  /// **'In MVP deaktiviert (Phase F1 & Legal Review ausstehend)'**
  String get seedshop_disabled_in_mvp_phase_f1;

  /// No description provided for @seedshop_regular_seeds_available_in_a.
  ///
  /// In de, this message translates to:
  /// **'Reguläre Samen erst in späterer Phase spielbar'**
  String get seedshop_regular_seeds_available_in_a;

  /// No description provided for @seedshop_in_inventory_seeds.
  ///
  /// In de, this message translates to:
  /// **'Im Inventar: {p0} Samen'**
  String seedshop_in_inventory_seeds(Object p0);

  /// No description provided for @seedshop_seeds_per_pack.
  ///
  /// In de, this message translates to:
  /// **'{p0} Samen pro Pack'**
  String seedshop_seeds_per_pack(Object p0);

  /// No description provided for @seedshop_clones_are_disabled_in_the.
  ///
  /// In de, this message translates to:
  /// **'Stecklinge sind im MVP gesperrt.'**
  String get seedshop_clones_are_disabled_in_the;

  /// No description provided for @seedshop_this_seed_type_is_not.
  ///
  /// In de, this message translates to:
  /// **'Diese Saatgut-Art ist erst nach dem MVP spielbar.'**
  String get seedshop_this_seed_type_is_not;

  /// No description provided for @seedshop_complete_the_required_academy_unit.
  ///
  /// In de, this message translates to:
  /// **'Bitte schließe zuerst die zugehörige Kurs-Einheit ab.'**
  String get seedshop_complete_the_required_academy_unit;

  /// No description provided for @seedshop_purchase_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Kauf nicht möglich.'**
  String get seedshop_purchase_unavailable;

  /// No description provided for @academy_ui_academy_mvp_core.
  ///
  /// In de, this message translates to:
  /// **'Akademie · MVP-Kerntracks'**
  String get academy_ui_academy_mvp_core;

  /// No description provided for @academy_ui_font_size.
  ///
  /// In de, this message translates to:
  /// **'Schriftgröße'**
  String get academy_ui_font_size;

  /// No description provided for @academy_ui_light_dark_reader.
  ///
  /// In de, this message translates to:
  /// **'Lesemodus hell/dunkel'**
  String get academy_ui_light_dark_reader;

  /// No description provided for @academy_ui_grow_mode_unlocked.
  ///
  /// In de, this message translates to:
  /// **'Grow-Modus freigeschaltet'**
  String get academy_ui_grow_mode_unlocked;

  /// No description provided for @academy_ui_complete_tier_1_in_t1.
  ///
  /// In de, this message translates to:
  /// **'Schließe Tier 1 in T1, T8 und T9 ab'**
  String get academy_ui_complete_tier_1_in_t1;

  /// No description provided for @academy_ui_completed_units.
  ///
  /// In de, this message translates to:
  /// **'Abgeschlossene Einheiten: {p0}'**
  String academy_ui_completed_units(Object p0);

  /// No description provided for @academy_ui_stages.
  ///
  /// In de, this message translates to:
  /// **'{p0} Stufen · {p1}'**
  String academy_ui_stages(Object p0, Object p1);

  /// No description provided for @academy_ui_content_for_is_pending_verified.
  ///
  /// In de, this message translates to:
  /// **'Inhalt für {p0} ({p1}) ist in Vorbereitung (Gemini-Import & Freigabe ausstehend).'**
  String academy_ui_content_for_is_pending_verified(Object p0, Object p1);

  /// No description provided for @academy_ui_essentials.
  ///
  /// In de, this message translates to:
  /// **'Basiswissen'**
  String get academy_ui_essentials;

  /// No description provided for @academy_ui_deep_dive.
  ///
  /// In de, this message translates to:
  /// **'Vertiefung'**
  String get academy_ui_deep_dive;

  /// No description provided for @academy_ui_understood.
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get academy_ui_understood;

  /// No description provided for @academy_ui_start_exam.
  ///
  /// In de, this message translates to:
  /// **'Prüfung starten'**
  String get academy_ui_start_exam;

  /// No description provided for @academy_ui_exam_passed.
  ///
  /// In de, this message translates to:
  /// **'Prüfung bestanden!'**
  String get academy_ui_exam_passed;

  /// No description provided for @academy_ui_not_passed_yet.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht bestanden'**
  String get academy_ui_not_passed_yet;

  /// No description provided for @academy_ui_correct.
  ///
  /// In de, this message translates to:
  /// **'{p0}/{p1} richtig ({p2} %).'**
  String academy_ui_correct(Object p0, Object p1, Object p2);

  /// No description provided for @academy_ui_next_question.
  ///
  /// In de, this message translates to:
  /// **'Nächste Frage'**
  String get academy_ui_next_question;

  /// No description provided for @academy_ui_submit.
  ///
  /// In de, this message translates to:
  /// **'Abgeben'**
  String get academy_ui_submit;

  /// No description provided for @legacy_shop_grow_shop.
  ///
  /// In de, this message translates to:
  /// **'Growshop'**
  String get legacy_shop_grow_shop;

  /// No description provided for @legacy_shop_catalogue.
  ///
  /// In de, this message translates to:
  /// **'Katalog'**
  String get legacy_shop_catalogue;

  /// No description provided for @legacy_shop_loading_game_state.
  ///
  /// In de, this message translates to:
  /// **'Spielstand wird geladen.'**
  String get legacy_shop_loading_game_state;

  /// No description provided for @legacy_shop_the_shop_catalogue_could_not.
  ///
  /// In de, this message translates to:
  /// **'Der Shop-Katalog konnte nicht geladen werden.'**
  String get legacy_shop_the_shop_catalogue_could_not;

  /// No description provided for @legacy_shop_equipment_and_supplies_for_your.
  ///
  /// In de, this message translates to:
  /// **'Ausrüstung und Verbrauchsmaterial für deinen Grow.'**
  String get legacy_shop_equipment_and_supplies_for_your;

  /// No description provided for @legacy_shop_category_locked.
  ///
  /// In de, this message translates to:
  /// **'Kategorie gesperrt'**
  String get legacy_shop_category_locked;

  /// No description provided for @legacy_shop_complete_course_part.
  ///
  /// In de, this message translates to:
  /// **'Kursteil {p0} abschließen'**
  String legacy_shop_complete_course_part(Object p0);

  /// No description provided for @legacy_shop_complete_the_matching_indoor_basics.
  ///
  /// In de, this message translates to:
  /// **'Schließe den zugehörigen Teil von Indoor Basics ab, um diese Artikel freizuschalten.'**
  String get legacy_shop_complete_the_matching_indoor_basics;

  /// No description provided for @legacy_shop_your_inventory_is_empty_purchase.
  ///
  /// In de, this message translates to:
  /// **'Dein Inventar ist noch leer. Kaufe Artikel im Katalog.'**
  String get legacy_shop_your_inventory_is_empty_purchase;

  /// No description provided for @legacy_shop_installed_equipment.
  ///
  /// In de, this message translates to:
  /// **'Platziert'**
  String get legacy_shop_installed_equipment;

  /// No description provided for @legacy_shop_placed_in_the_grow_room.
  ///
  /// In de, this message translates to:
  /// **'Im Grow-Raum platziert'**
  String get legacy_shop_placed_in_the_grow_room;

  /// No description provided for @legacy_shop_no_additional_items_in_inventory.
  ///
  /// In de, this message translates to:
  /// **'Keine weiteren Artikel im Inventar.'**
  String get legacy_shop_no_additional_items_in_inventory;

  /// No description provided for @legacy_shop_items_in_inventory.
  ///
  /// In de, this message translates to:
  /// **'Nicht platzierte Artikel'**
  String get legacy_shop_items_in_inventory;

  /// No description provided for @legacy_shop_unknown_catalogue_item.
  ///
  /// In de, this message translates to:
  /// **'Unbekannter Katalogeintrag'**
  String get legacy_shop_unknown_catalogue_item;

  /// No description provided for @legacy_shop_quantity.
  ///
  /// In de, this message translates to:
  /// **'Menge: {p0}'**
  String legacy_shop_quantity(Object p0);

  /// No description provided for @legacy_shop_remaining.
  ///
  /// In de, this message translates to:
  /// **'Restmenge: {p0}'**
  String legacy_shop_remaining(Object p0);

  /// No description provided for @legacy_shop_installed.
  ///
  /// In de, this message translates to:
  /// **'Installiert'**
  String get legacy_shop_installed;

  /// No description provided for @legacy_shop_place.
  ///
  /// In de, this message translates to:
  /// **'Platzieren'**
  String get legacy_shop_place;

  /// No description provided for @legacy_shop_confirm_purchase.
  ///
  /// In de, this message translates to:
  /// **'Kauf bestätigen'**
  String get legacy_shop_confirm_purchase;

  /// No description provided for @legacy_shop_buy_for_coins.
  ///
  /// In de, this message translates to:
  /// **'{p0} für {p1} Coins kaufen?'**
  String legacy_shop_buy_for_coins(Object p0, Object p1);

  /// No description provided for @legacy_shop_purchase.
  ///
  /// In de, this message translates to:
  /// **'Kaufen'**
  String get legacy_shop_purchase;

  /// No description provided for @legacy_shop_was_added_to_your_inventory.
  ///
  /// In de, this message translates to:
  /// **'{p0} wurde ins Inventar gelegt.'**
  String legacy_shop_was_added_to_your_inventory(Object p0);

  /// No description provided for @legacy_shop_was_placed.
  ///
  /// In de, this message translates to:
  /// **'{p0} wurde platziert.'**
  String legacy_shop_was_placed(Object p0);

  /// No description provided for @legacy_shop_item_not_found.
  ///
  /// In de, this message translates to:
  /// **'Artikel nicht gefunden.'**
  String get legacy_shop_item_not_found;

  /// No description provided for @legacy_shop_complete_the_course_part_first.
  ///
  /// In de, this message translates to:
  /// **'Schließe zuerst den Kursteil ab.'**
  String get legacy_shop_complete_the_course_part_first;

  /// No description provided for @legacy_shop_you_do_not_have_enough.
  ///
  /// In de, this message translates to:
  /// **'Du hast nicht genügend Coins.'**
  String get legacy_shop_you_do_not_have_enough;

  /// No description provided for @legacy_shop_this_item_is_not_in.
  ///
  /// In de, this message translates to:
  /// **'Der Artikel ist nicht im Inventar.'**
  String get legacy_shop_this_item_is_not_in;

  /// No description provided for @legacy_shop_this_item_is_already_placed.
  ///
  /// In de, this message translates to:
  /// **'Der Artikel ist bereits platziert.'**
  String get legacy_shop_this_item_is_already_placed;

  /// No description provided for @legacy_shop_this_item_cannot_be_placed.
  ///
  /// In de, this message translates to:
  /// **'Dieser Artikel kann nicht platziert werden.'**
  String get legacy_shop_this_item_cannot_be_placed;

  /// No description provided for @legacy_shop_the_matching_slot_is_already.
  ///
  /// In de, this message translates to:
  /// **'Der passende Platz ist bereits belegt.'**
  String get legacy_shop_the_matching_slot_is_already;

  /// No description provided for @legacy_shop_owned.
  ///
  /// In de, this message translates to:
  /// **'Im Inventar: {p0}'**
  String legacy_shop_owned(Object p0);

  /// No description provided for @legacy_shop_no_further_details.
  ///
  /// In de, this message translates to:
  /// **'Keine weiteren Angaben'**
  String get legacy_shop_no_further_details;

  /// No description provided for @legacy_shop_too_expensive.
  ///
  /// In de, this message translates to:
  /// **'Zu teuer'**
  String get legacy_shop_too_expensive;

  /// No description provided for @legacy_shop_buy.
  ///
  /// In de, this message translates to:
  /// **'Kaufen'**
  String get legacy_shop_buy;

  /// No description provided for @legacy_shop_lighting.
  ///
  /// In de, this message translates to:
  /// **'Beleuchtung'**
  String get legacy_shop_lighting;

  /// No description provided for @legacy_shop_tent_climate.
  ///
  /// In de, this message translates to:
  /// **'Zelt & Klima'**
  String get legacy_shop_tent_climate;

  /// No description provided for @legacy_shop_watering.
  ///
  /// In de, this message translates to:
  /// **'Bewässerung'**
  String get legacy_shop_watering;

  /// No description provided for @legacy_shop_harvest_post_harvest.
  ///
  /// In de, this message translates to:
  /// **'Ernte & Nachernte'**
  String get legacy_shop_harvest_post_harvest;

  /// No description provided for @legacy_shop_plant_slots.
  ///
  /// In de, this message translates to:
  /// **'Pflanzplätze'**
  String get legacy_shop_plant_slots;

  /// No description provided for @legacy_shop_size.
  ///
  /// In de, this message translates to:
  /// **'Größe'**
  String get legacy_shop_size;

  /// No description provided for @legacy_shop_tier.
  ///
  /// In de, this message translates to:
  /// **'Stufe'**
  String get legacy_shop_tier;

  /// No description provided for @legacy_shop_dimmable.
  ///
  /// In de, this message translates to:
  /// **'Dimmbar'**
  String get legacy_shop_dimmable;

  /// No description provided for @legacy_shop_controller_ready.
  ///
  /// In de, this message translates to:
  /// **'Controller-kompatibel'**
  String get legacy_shop_controller_ready;

  /// No description provided for @legacy_shop_compatible_fan_tier.
  ///
  /// In de, this message translates to:
  /// **'Passende Lüfterstufe'**
  String get legacy_shop_compatible_fan_tier;

  /// No description provided for @legacy_shop_speed_steps.
  ///
  /// In de, this message translates to:
  /// **'Stufen'**
  String get legacy_shop_speed_steps;

  /// No description provided for @legacy_shop_temperature_sensing.
  ///
  /// In de, this message translates to:
  /// **'Temperaturmessung'**
  String get legacy_shop_temperature_sensing;

  /// No description provided for @legacy_shop_humidity_sensing.
  ///
  /// In de, this message translates to:
  /// **'Feuchtemessung'**
  String get legacy_shop_humidity_sensing;

  /// No description provided for @legacy_shop_schedule_slots.
  ///
  /// In de, this message translates to:
  /// **'Zeitpläne'**
  String get legacy_shop_schedule_slots;

  /// No description provided for @legacy_shop_lock_type.
  ///
  /// In de, this message translates to:
  /// **'Schlossart'**
  String get legacy_shop_lock_type;

  /// No description provided for @legacy_shop_capacity_l.
  ///
  /// In de, this message translates to:
  /// **'Fassungsvermögen (l)'**
  String get legacy_shop_capacity_l;

  /// No description provided for @legacy_shop_volume_l.
  ///
  /// In de, this message translates to:
  /// **'Volumen (l)'**
  String get legacy_shop_volume_l;

  /// No description provided for @legacy_shop_substrate_type.
  ///
  /// In de, this message translates to:
  /// **'Substrattyp'**
  String get legacy_shop_substrate_type;

  /// No description provided for @legacy_shop_growth_blend.
  ///
  /// In de, this message translates to:
  /// **'Wachstumsdünger'**
  String get legacy_shop_growth_blend;

  /// No description provided for @legacy_shop_bloom_blend.
  ///
  /// In de, this message translates to:
  /// **'Blütedünger'**
  String get legacy_shop_bloom_blend;

  /// No description provided for @legacy_shop_layers.
  ///
  /// In de, this message translates to:
  /// **'Ebenen'**
  String get legacy_shop_layers;

  /// No description provided for @legacy_shop_capacity.
  ///
  /// In de, this message translates to:
  /// **'Kapazität'**
  String get legacy_shop_capacity;

  /// No description provided for @legacy_shop_precision_g.
  ///
  /// In de, this message translates to:
  /// **'Genauigkeit (g)'**
  String get legacy_shop_precision_g;

  /// No description provided for @legacy_shop_lockable.
  ///
  /// In de, this message translates to:
  /// **'Abschließbar'**
  String get legacy_shop_lockable;

  /// No description provided for @legacy_shop_seeds_per_pack.
  ///
  /// In de, this message translates to:
  /// **'Samen pro Packung'**
  String get legacy_shop_seeds_per_pack;

  /// No description provided for @legacy_shop_price_tier.
  ///
  /// In de, this message translates to:
  /// **'Preisklasse'**
  String get legacy_shop_price_tier;

  /// No description provided for @grow_room_locked_during_your_work_shift.
  ///
  /// In de, this message translates to:
  /// **'Während deiner Arbeitsschicht gesperrt'**
  String get grow_room_locked_during_your_work_shift;

  /// No description provided for @grow_room_work_schedule_is_currently_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Arbeitszeit-Prüfung derzeit nicht verfügbar'**
  String get grow_room_work_schedule_is_currently_unavailable;

  /// No description provided for @grow_room_care_actions_become_available_again.
  ///
  /// In de, this message translates to:
  /// **'Pflegeaktionen sind nach Ende der Schicht wieder verfügbar.'**
  String get grow_room_care_actions_become_available_again;

  /// No description provided for @grow_room_your_selected_job_has_no.
  ///
  /// In de, this message translates to:
  /// **'Für deinen ausgewählten Job fehlt noch ein hinterlegter Schichtplan. Aktionen bleiben vorsichtshalber gesperrt.'**
  String get grow_room_your_selected_job_has_no;

  /// No description provided for @grow_room_tent_climate.
  ///
  /// In de, this message translates to:
  /// **'Klima im Zelt'**
  String get grow_room_tent_climate;

  /// No description provided for @grow_room_temperature.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get grow_room_temperature;

  /// No description provided for @grow_room_humidity.
  ///
  /// In de, this message translates to:
  /// **'Luftfeuchtigkeit'**
  String get grow_room_humidity;

  /// No description provided for @grow_room_air_exchange.
  ///
  /// In de, this message translates to:
  /// **'Luftaustausch'**
  String get grow_room_air_exchange;

  /// No description provided for @grow_room_plants_grow_slots.
  ///
  /// In de, this message translates to:
  /// **'Pflanzen & Pflanzplätze'**
  String get grow_room_plants_grow_slots;

  /// No description provided for @grow_room_up_to_three_slots_in.
  ///
  /// In de, this message translates to:
  /// **'Bis zu drei Plätze im Zelt'**
  String get grow_room_up_to_three_slots_in;

  /// No description provided for @grow_room_water_amount.
  ///
  /// In de, this message translates to:
  /// **'Gießmenge'**
  String get grow_room_water_amount;

  /// No description provided for @grow_room_install_a_grow_tent_from.
  ///
  /// In de, this message translates to:
  /// **'Installiere zuerst ein Grow-Zelt im Shop.'**
  String get grow_room_install_a_grow_tent_from;

  /// No description provided for @grow_room_grow_slot_empty.
  ///
  /// In de, this message translates to:
  /// **'Pflanzplatz {p0} · Frei'**
  String grow_room_grow_slot_empty(Object p0);

  /// No description provided for @grow_room_plant.
  ///
  /// In de, this message translates to:
  /// **'Pflanzen'**
  String get grow_room_plant;

  /// No description provided for @grow_room_plant_seed_in_slot.
  ///
  /// In de, this message translates to:
  /// **'Samen in Platz {p0} pflanzen'**
  String grow_room_plant_seed_in_slot(Object p0);

  /// No description provided for @grow_room_no_playable_seeds_in_inventory.
  ///
  /// In de, this message translates to:
  /// **'Keine spielbaren Samen im Inventar. Kaufe zuerst Saatgut im Seedshop (S02).'**
  String get grow_room_no_playable_seeds_in_inventory;

  /// No description provided for @grow_room_light.
  ///
  /// In de, this message translates to:
  /// **'Leicht'**
  String get grow_room_light;

  /// No description provided for @grow_room_pre_fed.
  ///
  /// In de, this message translates to:
  /// **'Vorgedüngt'**
  String get grow_room_pre_fed;

  /// No description provided for @grow_room_seeds_available.
  ///
  /// In de, this message translates to:
  /// **'{p0} Samen verfügbar'**
  String grow_room_seeds_available(Object p0);

  /// No description provided for @grow_room_plant_2.
  ///
  /// In de, this message translates to:
  /// **'Einpflanzen'**
  String get grow_room_plant_2;

  /// No description provided for @grow_room_plant_3.
  ///
  /// In de, this message translates to:
  /// **'Pflanze {p0}'**
  String grow_room_plant_3(Object p0);

  /// No description provided for @grow_room_health.
  ///
  /// In de, this message translates to:
  /// **'Gesundheit'**
  String get grow_room_health;

  /// No description provided for @grow_room_moisture.
  ///
  /// In de, this message translates to:
  /// **'Feuchtigkeit'**
  String get grow_room_moisture;

  /// No description provided for @grow_room_stress.
  ///
  /// In de, this message translates to:
  /// **'Stress'**
  String get grow_room_stress;

  /// No description provided for @grow_room_root_health.
  ///
  /// In de, this message translates to:
  /// **'Wurzelgesundheit'**
  String get grow_room_root_health;

  /// No description provided for @grow_room_diagnosis.
  ///
  /// In de, this message translates to:
  /// **'Diagnose'**
  String get grow_room_diagnosis;

  /// No description provided for @grow_room_no_notable_symptoms_detected.
  ///
  /// In de, this message translates to:
  /// **'Keine auffälligen Symptome erkannt.'**
  String get grow_room_no_notable_symptoms_detected;

  /// No description provided for @grow_room_water_ml.
  ///
  /// In de, this message translates to:
  /// **'{p0} ml gießen'**
  String grow_room_water_ml(Object p0);

  /// No description provided for @grow_room_feed_10.
  ///
  /// In de, this message translates to:
  /// **'Düngen (+10)'**
  String get grow_room_feed_10;

  /// No description provided for @grow_room_remove_dead_plant.
  ///
  /// In de, this message translates to:
  /// **'Tote Pflanze entfernen'**
  String get grow_room_remove_dead_plant;

  /// No description provided for @grow_room_equipment_controls.
  ///
  /// In de, this message translates to:
  /// **'Geräte & Steuerung'**
  String get grow_room_equipment_controls;

  /// No description provided for @grow_room_light_schedule.
  ///
  /// In de, this message translates to:
  /// **'Licht-Zeitplan'**
  String get grow_room_light_schedule;

  /// No description provided for @grow_room_on.
  ///
  /// In de, this message translates to:
  /// **'Ein'**
  String get grow_room_on;

  /// No description provided for @grow_room_off.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get grow_room_off;

  /// No description provided for @grow_room_save_schedule.
  ///
  /// In de, this message translates to:
  /// **'Zeitplan speichern'**
  String get grow_room_save_schedule;

  /// No description provided for @grow_room_lamp_distance.
  ///
  /// In de, this message translates to:
  /// **'Lampenabstand'**
  String get grow_room_lamp_distance;

  /// No description provided for @grow_room_apply_distance.
  ///
  /// In de, this message translates to:
  /// **'Abstand übernehmen'**
  String get grow_room_apply_distance;

  /// No description provided for @grow_room_exhaust_fan.
  ///
  /// In de, this message translates to:
  /// **'Abluft'**
  String get grow_room_exhaust_fan;

  /// No description provided for @grow_room_circulation_fan.
  ///
  /// In de, this message translates to:
  /// **'Umluft'**
  String get grow_room_circulation_fan;

  /// No description provided for @grow_room_apply_speed.
  ///
  /// In de, this message translates to:
  /// **'Drehzahl übernehmen'**
  String get grow_room_apply_speed;

  /// No description provided for @grow_room_no_controllable_equipment_installed_plac.
  ///
  /// In de, this message translates to:
  /// **'Noch keine steuerbaren Geräte platziert. Installiere Timer, LED-Lampe und Lüfter im Inventar.'**
  String get grow_room_no_controllable_equipment_installed_plac;

  /// No description provided for @grow_room_history_appears_as_the_simulation.
  ///
  /// In de, this message translates to:
  /// **'Verlaufsdaten erscheinen mit dem Simulationsfortschritt.'**
  String get grow_room_history_appears_as_the_simulation;

  /// No description provided for @grow_room_moisture_2.
  ///
  /// In de, this message translates to:
  /// **'Feuchte'**
  String get grow_room_moisture_2;

  /// No description provided for @grow_room_humidity_2.
  ///
  /// In de, this message translates to:
  /// **'Luftfeuchte'**
  String get grow_room_humidity_2;

  /// No description provided for @grow_room_recent_actions.
  ///
  /// In de, this message translates to:
  /// **'Letzte Aktionen'**
  String get grow_room_recent_actions;

  /// No description provided for @grow_room_this_action_was_already_applied.
  ///
  /// In de, this message translates to:
  /// **'Diese Aktion wurde bereits ausgeführt.'**
  String get grow_room_this_action_was_already_applied;

  /// No description provided for @grow_room_action_saved.
  ///
  /// In de, this message translates to:
  /// **'Aktion gespeichert.'**
  String get grow_room_action_saved;

  /// No description provided for @grow_room_unavailable_during_your_work_shift.
  ///
  /// In de, this message translates to:
  /// **'Während der Arbeitsschicht nicht möglich.'**
  String get grow_room_unavailable_during_your_work_shift;

  /// No description provided for @grow_room_the_shift_schedule_is_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Der Schichtplan ist nicht verfügbar; die Aktion wurde gesperrt.'**
  String get grow_room_the_shift_schedule_is_unavailable;

  /// No description provided for @grow_room_complete_the_related_course_part.
  ///
  /// In de, this message translates to:
  /// **'Schließe zuerst den zugehörigen Kursteil ab.'**
  String get grow_room_complete_the_related_course_part;

  /// No description provided for @grow_room_the_required_equipment_is_not.
  ///
  /// In de, this message translates to:
  /// **'Das benötigte Gerät ist nicht installiert.'**
  String get grow_room_the_required_equipment_is_not;

  /// No description provided for @grow_room_the_supplied_value_is_invalid.
  ///
  /// In de, this message translates to:
  /// **'Der eingegebene Wert ist ungültig.'**
  String get grow_room_the_supplied_value_is_invalid;

  /// No description provided for @grow_room_plant_not_found.
  ///
  /// In de, this message translates to:
  /// **'Pflanze nicht gefunden.'**
  String get grow_room_plant_not_found;

  /// No description provided for @grow_room_the_plant_is_not_ready.
  ///
  /// In de, this message translates to:
  /// **'Die Pflanze ist noch nicht erntereif.'**
  String get grow_room_the_plant_is_not_ready;

  /// No description provided for @grow_room_the_plant_is_not_dead.
  ///
  /// In de, this message translates to:
  /// **'Die Pflanze ist nicht abgestorben.'**
  String get grow_room_the_plant_is_not_dead;

  /// No description provided for @grow_room_three_living_plants_already_exist.
  ///
  /// In de, this message translates to:
  /// **'Es sind bereits drei lebende Pflanzen vorhanden.'**
  String get grow_room_three_living_plants_already_exist;

  /// No description provided for @grow_room_this_grow_slot_is_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Dieser Pflanzplatz ist nicht verfügbar.'**
  String get grow_room_this_grow_slot_is_unavailable;

  /// No description provided for @grow_room_this_strain_is_not_approved.
  ///
  /// In de, this message translates to:
  /// **'Diese Sorte ist nicht freigegeben.'**
  String get grow_room_this_strain_is_not_approved;

  /// No description provided for @grow_room_the_required_item_is_not.
  ///
  /// In de, this message translates to:
  /// **'Der benötigte Artikel ist nicht im Inventar.'**
  String get grow_room_the_required_item_is_not;

  /// No description provided for @grow_room_the_action_could_not_be.
  ///
  /// In de, this message translates to:
  /// **'Die Aktion konnte nicht zugeordnet werden.'**
  String get grow_room_the_action_could_not_be;

  /// No description provided for @grow_room_seed.
  ///
  /// In de, this message translates to:
  /// **'Samen'**
  String get grow_room_seed;

  /// No description provided for @grow_room_germination.
  ///
  /// In de, this message translates to:
  /// **'Keimung'**
  String get grow_room_germination;

  /// No description provided for @grow_room_seedling.
  ///
  /// In de, this message translates to:
  /// **'Sämling'**
  String get grow_room_seedling;

  /// No description provided for @grow_room_vegetative.
  ///
  /// In de, this message translates to:
  /// **'Wachstum'**
  String get grow_room_vegetative;

  /// No description provided for @grow_room_pre_flowering.
  ///
  /// In de, this message translates to:
  /// **'Vorblüte'**
  String get grow_room_pre_flowering;

  /// No description provided for @grow_room_flowering.
  ///
  /// In de, this message translates to:
  /// **'Blüte'**
  String get grow_room_flowering;

  /// No description provided for @grow_room_ripe.
  ///
  /// In de, this message translates to:
  /// **'Reif'**
  String get grow_room_ripe;

  /// No description provided for @grow_room_day.
  ///
  /// In de, this message translates to:
  /// **'Tag {p0}'**
  String grow_room_day(Object p0);

  /// No description provided for @grow_room_hr.
  ///
  /// In de, this message translates to:
  /// **'{p0} Std.'**
  String grow_room_hr(Object p0);

  /// No description provided for @grow_room_drooping_leaves.
  ///
  /// In de, this message translates to:
  /// **'Hängende Blätter'**
  String get grow_room_drooping_leaves;

  /// No description provided for @grow_room_crispy_leaf_tips.
  ///
  /// In de, this message translates to:
  /// **'Trockene Blattspitzen'**
  String get grow_room_crispy_leaf_tips;

  /// No description provided for @grow_room_yellow_lower_leaves.
  ///
  /// In de, this message translates to:
  /// **'Gelbe untere Blätter'**
  String get grow_room_yellow_lower_leaves;

  /// No description provided for @grow_room_upward_leaf_curl.
  ///
  /// In de, this message translates to:
  /// **'Nach oben eingerollte Blätter'**
  String get grow_room_upward_leaf_curl;

  /// No description provided for @grow_room_white_fuzzy_growth.
  ///
  /// In de, this message translates to:
  /// **'Weißer Flaum'**
  String get grow_room_white_fuzzy_growth;

  /// No description provided for @grow_room_watering.
  ///
  /// In de, this message translates to:
  /// **'Gießen'**
  String get grow_room_watering;

  /// No description provided for @grow_room_feeding.
  ///
  /// In de, this message translates to:
  /// **'Düngen'**
  String get grow_room_feeding;

  /// No description provided for @grow_room_light_schedule_changed.
  ///
  /// In de, this message translates to:
  /// **'Licht-Zeitplan geändert'**
  String get grow_room_light_schedule_changed;

  /// No description provided for @grow_room_lamp_distance_changed.
  ///
  /// In de, this message translates to:
  /// **'Lampenabstand geändert'**
  String get grow_room_lamp_distance_changed;

  /// No description provided for @grow_room_fan_adjusted.
  ///
  /// In de, this message translates to:
  /// **'Lüfter eingestellt'**
  String get grow_room_fan_adjusted;

  /// No description provided for @seedshop_unlock_via.
  ///
  /// In de, this message translates to:
  /// **'Freischaltung über: {p0}'**
  String seedshop_unlock_via(Object p0);

  /// No description provided for @dmi_growshop_locked_unlock.
  ///
  /// In de, this message translates to:
  /// **'Gesperrt · Freischaltung: {p0}'**
  String dmi_growshop_locked_unlock(Object p0);

  /// No description provided for @settings_audio_music.
  ///
  /// In de, this message translates to:
  /// **'Musik-Lautstärke'**
  String get settings_audio_music;

  /// No description provided for @settings_audio_sfx.
  ///
  /// In de, this message translates to:
  /// **'Effekt-Lautstärke'**
  String get settings_audio_sfx;

  /// No description provided for @settings_reminders_title.
  ///
  /// In de, this message translates to:
  /// **'Erinnerungen'**
  String get settings_reminders_title;

  /// No description provided for @settings_reminders_hint.
  ///
  /// In de, this message translates to:
  /// **'Optionale, neutrale Hinweise, wenn dein Zelt Aufmerksamkeit braucht. Standardmäßig aus.'**
  String get settings_reminders_hint;

  /// No description provided for @reminder_notification_title.
  ///
  /// In de, this message translates to:
  /// **'GrowCrafter Academy'**
  String get reminder_notification_title;

  /// No description provided for @reminder_notification_body.
  ///
  /// In de, this message translates to:
  /// **'Dein Zelt wartet auf einen kurzen Check.'**
  String get reminder_notification_body;

  /// No description provided for @settings_reminders_interval_label.
  ///
  /// In de, this message translates to:
  /// **'Erinnerungsintervall'**
  String get settings_reminders_interval_label;

  /// No description provided for @settings_reminders_interval_hours.
  ///
  /// In de, this message translates to:
  /// **'{hours} Std.'**
  String settings_reminders_interval_hours(int hours);

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Dein Charakter'**
  String get character_selection_title;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Wähle deinen Spielercharakter für den Start. Im MVP steht eine Figur zur Verfügung.'**
  String get character_selection_description;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'MVP-Charakter'**
  String get character_selection_name;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Dein Charakter begleitet dich durch dein Zuhause und deine Academy.'**
  String get character_selection_character_description;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Weitere Charaktere folgen in einem späteren Update.'**
  String get character_selection_future_label;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get character_selection_continue;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Growshop'**
  String get world_scene_growshop;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Seedshop'**
  String get world_scene_seedshop;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Wohnzimmer'**
  String get world_scene_living_room;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Schlafzimmer & Growzelt'**
  String get world_scene_bedroom;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Warenlager'**
  String get world_scene_job_warehouse;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Entsorgungsstation'**
  String get world_scene_disposal_station;

  /// No description provided for @world_scene_residential_street.
  ///
  /// In de, this message translates to:
  /// **'Wohnstraße'**
  String get world_scene_residential_street;

  /// No description provided for @world_scene_shopping_street.
  ///
  /// In de, this message translates to:
  /// **'Einkaufsstraße'**
  String get world_scene_shopping_street;

  /// No description provided for @world_scene_balcony.
  ///
  /// In de, this message translates to:
  /// **'Balkon'**
  String get world_scene_balcony;

  /// No description provided for @world_scene_city_park.
  ///
  /// In de, this message translates to:
  /// **'Stadtpark'**
  String get world_scene_city_park;

  /// No description provided for @city_map_scene_assets_pending.
  ///
  /// In de, this message translates to:
  /// **'Szenenassets sind noch nicht freigegeben.'**
  String get city_map_scene_assets_pending;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get world_hud_map;

  /// No description provided for @world_hud_weather.
  ///
  /// In de, this message translates to:
  /// **'Wetter'**
  String get world_hud_weather;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Rucksack'**
  String get world_hud_backpack;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'GrowLink'**
  String get world_hud_phone;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get world_hud_settings;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Academy-Tablet'**
  String get world_hud_tablet;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Tagebuch'**
  String get world_hud_notebook;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Zum Schlafzimmer'**
  String get world_hud_bedroom_door;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Wohnung verlassen'**
  String get world_hud_apartment_door;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Schicht starten'**
  String get world_hud_start_shift;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Überschuss entsorgen'**
  String get world_hud_dispose_surplus;

  /// Reason why the disposal destination is locked on the city map.
  ///
  /// In de, this message translates to:
  /// **'Erst verfügbar, wenn mehr als 50 g trockene Ernte gelagert sind.'**
  String get city_map_disposal_locked_reason;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Wohin möchtest du gehen?'**
  String get world_hud_navigation_title;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get world_hud_back;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Spielercharakter'**
  String get world_hud_character;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Szenenillustration wird als Ersatzdarstellung angezeigt.'**
  String get world_hud_asset_fallback;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Coins: {count}'**
  String world_hud_coins(int count);

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Spielzeit: {time}'**
  String world_hud_time(String time);

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Zum Growzelt gehen'**
  String get tent_open_action;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Du gehst zum Growzelt …'**
  String get tent_opening_action;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Zelt schließen'**
  String get tent_close_action;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Abluft & Aktivkohlefilter'**
  String get tent_zone_ceiling;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Lampe'**
  String get tent_zone_lamp;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Sensoren, Controller & Lüfter'**
  String get tent_zone_pole_wall;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Pflanzen ({count}/3)'**
  String tent_zone_plants(int count);

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Werkzeuge & Zubehör'**
  String get tent_zone_utility;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Die Fingerprobe hilft dir, die Feuchtigkeit des Substrats einzuschätzen.'**
  String get tent_finger_check;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Der Reißverschluss des Zelts wird geöffnet.'**
  String get tent_zip_opening;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Kein Funksensor oder Smart-Controller gekoppelt'**
  String get growlink_no_sensor_title;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Prüfe das Zelt direkt vor Ort. Ohne passende Hardware sind keine Messwerte aus der Ferne verfügbar.'**
  String get growlink_no_sensor_body;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Verbundene Messwerte'**
  String get growlink_readings_title;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Messwerte empfangen.'**
  String get growlink_no_readings;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Alarmkanäle'**
  String get growlink_alarm_channels;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Ruhezeit (UTC)'**
  String get growlink_quiet_hours;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Manuelle Erinnerung'**
  String get growlink_manual_reminder;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get growlink_reminder_off;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Alle 6 Stunden'**
  String get growlink_reminder_every_six_hours;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Alle 12 Stunden'**
  String get growlink_reminder_every_twelve_hours;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Täglich'**
  String get growlink_reminder_daily;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Von'**
  String get growlink_from;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Bis'**
  String get growlink_until;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Minimum'**
  String get growlink_minimum;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Maximum'**
  String get growlink_maximum;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Wartezeit'**
  String get growlink_cooldown;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'{count} Minuten'**
  String growlink_minutes(int count);

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Temperatur zu hoch'**
  String get growlink_channel_temp_high;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Temperatur zu niedrig'**
  String get growlink_channel_temp_low;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Luftfeuchte zu hoch'**
  String get growlink_channel_humidity_high;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Luftfeuchte zu niedrig'**
  String get growlink_channel_humidity_low;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'VPD außerhalb des Bereichs'**
  String get growlink_channel_vpd;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Lichtzyklus'**
  String get growlink_channel_light_cycle;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Lüfterstatus'**
  String get growlink_channel_fan;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Substratfeuchte'**
  String get growlink_channel_substrate_moisture;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'pH-Wert'**
  String get growlink_channel_ph;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'EC-Wert'**
  String get growlink_channel_ec;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Blatttemperatur'**
  String get growlink_channel_leaf_temp;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'CO₂-Wert'**
  String get growlink_channel_co2;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Stromversorgung'**
  String get growlink_channel_power;

  /// Localized label or message used by the Game-First comic interface.
  ///
  /// In de, this message translates to:
  /// **'Für die schriftliche Leseansicht wird das Gerät ins Hochformat gedreht. Beim Verlassen kehrt das Spiel ins Querformat zurück.'**
  String get ebook_portrait_hint;

  /// Removes the selected installed Growshop equipment from the grow room.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get dmi_growshop_remove_equipment;

  /// Confirmation shown after installed equipment was removed.
  ///
  /// In de, this message translates to:
  /// **'Ausrüstung wurde aus dem Growzelt entfernt.'**
  String get dmi_growshop_equipment_removed;

  /// Button in the grow room that opens the 3D plant inspector.
  ///
  /// In de, this message translates to:
  /// **'3D-Pflanze untersuchen'**
  String get grow_inspector_open;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
