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
  String get menu_subtitle;

  /// Open the existing game dashboard.
  String get menu_continue;

  /// Start a new game.
  String get menu_new_game;

  /// Open the grow room scene.
  String get menu_grow_room;

  /// Exit the mobile application.
  String get menu_exit;

  /// Status shown while the saved game is loading.
  String get menu_waiting;

  /// Title of the new-game overwrite confirmation.
  String get menu_new_game_confirm_title;

  /// Warning that starting a new game overwrites the existing save.
  String get menu_new_game_confirm_body;

  /// Cancel the new-game overwrite confirmation.
  String get menu_cancel;

  /// Confirm starting a new game.
  String get menu_confirm;

  /// Skip the startup animation.
  String get intro_skip;

  /// Academy navigation label or availability hint.
  String get academy_nav_home;

  /// Academy navigation label or availability hint.
  String get academy_nav_learning;

  /// Academy navigation label or availability hint.
  String get academy_nav_shop;

  /// Academy navigation label or availability hint.
  String get academy_nav_diary;

  /// Academy navigation label or availability hint.
  String get academy_nav_menu;

  /// Academy navigation label or availability hint.
  String get academy_nav_unavailable;

  /// Current in-game coin balance displayed in the Academy shell.
  String academy_shell_coins(int count);

  /// Count of active plant slots shown on the home screen.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine aktiven Pflanzen} one{{count} aktive Pflanze} other{{count} aktive Pflanzen}}'**
  String home_screen_active_plants(int count);

  /// Dashboard room and simulation status.
  String get home_screen_room_status;

  /// Dashboard room and simulation status.
  String get home_screen_tent_missing;

  /// Dashboard room and simulation status.
  String get home_screen_tent_installed;

  /// Dashboard room and simulation status.
  String get home_screen_installed_equipment;

  /// Dashboard room and simulation status.
  String get home_screen_temperature;

  /// Dashboard room and simulation status.
  String get home_screen_humidity;

  /// Dashboard room and simulation status.
  String get home_screen_simulation_time;

  /// Dashboard room and simulation status.
  String get home_screen_speed_factor;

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
