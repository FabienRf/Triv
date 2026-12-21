import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Triv'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get saving;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @deleteThis.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteThis;

  /// No description provided for @see.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get see;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @noData.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée'**
  String get noData;

  /// No description provided for @noDataPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée sur la période sélectionnée.'**
  String get noDataPeriod;

  /// No description provided for @newEntry.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle saisie'**
  String get newEntry;

  /// No description provided for @newEntryFor.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle saisie — {title}'**
  String newEntryFor(Object title);

  /// No description provided for @loadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement : {error}'**
  String loadError(Object error);

  /// No description provided for @menu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @helloGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour,'**
  String get helloGreeting;

  /// No description provided for @sectionToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get sectionToday;

  /// No description provided for @sleep.
  ///
  /// In fr, this message translates to:
  /// **'Sommeil'**
  String get sleep;

  /// No description provided for @weight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get weight;

  /// No description provided for @nutrition.
  ///
  /// In fr, this message translates to:
  /// **'Nutrition'**
  String get nutrition;

  /// No description provided for @notRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Non saisi'**
  String get notRecorded;

  /// No description provided for @felt.
  ///
  /// In fr, this message translates to:
  /// **'Ressenti {value}/5'**
  String felt(Object value);

  /// No description provided for @noWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pesée'**
  String get noWeighIn;

  /// No description provided for @addGoal.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objectif'**
  String get addGoal;

  /// No description provided for @goalTarget.
  ///
  /// In fr, this message translates to:
  /// **'Objectif : {weight} kg'**
  String goalTarget(Object weight);

  /// No description provided for @noMealEntered.
  ///
  /// In fr, this message translates to:
  /// **'Aucun repas saisi'**
  String get noMealEntered;

  /// No description provided for @kcalFraction.
  ///
  /// In fr, this message translates to:
  /// **'{kcal} / {kcalGoal} kcal'**
  String kcalFraction(Object kcal, Object kcalGoal);

  /// No description provided for @avgNights7d.
  ///
  /// In fr, this message translates to:
  /// **'Moy. 7 nuits'**
  String get avgNights7d;

  /// No description provided for @kcalRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{kcal} kcal restantes'**
  String kcalRemaining(Object kcal);

  /// No description provided for @mealsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 repas} other{{count} repas}}'**
  String mealsCount(num count);

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get hello;

  /// No description provided for @welcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcome;

  /// No description provided for @howToCallYou.
  ///
  /// In fr, this message translates to:
  /// **'Comment devons-nous vous appeler ?'**
  String get howToCallYou;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @yourFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Votre prénom'**
  String get yourFirstName;

  /// No description provided for @getStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get getStarted;

  /// No description provided for @importBackup.
  ///
  /// In fr, this message translates to:
  /// **'Importer une sauvegarde'**
  String get importBackup;

  /// No description provided for @cannotReadFile.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire le fichier.'**
  String get cannotReadFile;

  /// No description provided for @invalidJson.
  ///
  /// In fr, this message translates to:
  /// **'Fichier JSON invalide.'**
  String get invalidJson;

  /// No description provided for @importFailed.
  ///
  /// In fr, this message translates to:
  /// **'Import impossible : {message}'**
  String importFailed(Object message);

  /// No description provided for @importFailedHeader.
  ///
  /// In fr, this message translates to:
  /// **'Import impossible'**
  String get importFailedHeader;

  /// No description provided for @accountSection.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountSection;

  /// No description provided for @notProvided.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get notProvided;

  /// No description provided for @appearanceSection.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get appearanceSection;

  /// No description provided for @darkTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème sombre'**
  String get darkTheme;

  /// No description provided for @preferDark.
  ///
  /// In fr, this message translates to:
  /// **'Préférer le thème sombre'**
  String get preferDark;

  /// No description provided for @primaryColor.
  ///
  /// In fr, this message translates to:
  /// **'Couleur principale'**
  String get primaryColor;

  /// No description provided for @primaryColorSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Teinte des boutons, barres et graphiques'**
  String get primaryColorSubtitle;

  /// No description provided for @defaultColor.
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get defaultColor;

  /// No description provided for @colorPickerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Couleur principale'**
  String get colorPickerTitle;

  /// No description provided for @languageSection.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageSection;

  /// No description provided for @languageFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFr;

  /// No description provided for @languageEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @dataSection.
  ///
  /// In fr, this message translates to:
  /// **'Données'**
  String get dataSection;

  /// No description provided for @exportBackup.
  ///
  /// In fr, this message translates to:
  /// **'Exporter une sauvegarde'**
  String get exportBackup;

  /// No description provided for @exportBackupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les données en un fichier JSON'**
  String get exportBackupSubtitle;

  /// No description provided for @importBackupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplace les données locales'**
  String get importBackupSubtitle;

  /// No description provided for @exportDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Exporter la sauvegarde'**
  String get exportDialogTitle;

  /// No description provided for @exportCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Export annulé.'**
  String get exportCancelled;

  /// No description provided for @backupExported.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde exportée.\n{uri}'**
  String backupExported(Object uri);

  /// No description provided for @importBackupQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Importer la sauvegarde ?'**
  String get importBackupQuestion;

  /// No description provided for @importWarning.
  ///
  /// In fr, this message translates to:
  /// **'Les données locales actuelles seront remplacées par celles contenues dans le fichier. Cette action est irréversible.'**
  String get importWarning;

  /// No description provided for @importSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Données importées avec succès.'**
  String get importSuccess;

  /// No description provided for @appLocalData.
  ///
  /// In fr, this message translates to:
  /// **'Triv — données 100% locales'**
  String get appLocalData;

  /// No description provided for @hydration.
  ///
  /// In fr, this message translates to:
  /// **'Hydratation'**
  String get hydration;

  /// No description provided for @waterGoal.
  ///
  /// In fr, this message translates to:
  /// **'Objectif d\'eau'**
  String get waterGoal;

  /// No description provided for @waterGoalMl.
  ///
  /// In fr, this message translates to:
  /// **'Objectif journalier (ml)'**
  String get waterGoalMl;

  /// No description provided for @waterCustomAmount.
  ///
  /// In fr, this message translates to:
  /// **'Quantité personnalisée (ml)'**
  String get waterCustomAmount;

  /// No description provided for @waterTodayTotal.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get waterTodayTotal;

  /// No description provided for @waterAvg7d.
  ///
  /// In fr, this message translates to:
  /// **'Moy. 7 jours'**
  String get waterAvg7d;

  /// No description provided for @waterGoalReached.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint'**
  String get waterGoalReached;

  /// No description provided for @waterRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{ml} ml restants'**
  String waterRemaining(int ml);

  /// No description provided for @waterNoEntries.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise aujourd\'hui'**
  String get waterNoEntries;

  /// No description provided for @waterAdded.
  ///
  /// In fr, this message translates to:
  /// **'+{ml} ml ajoutés.'**
  String waterAdded(int ml);

  /// No description provided for @waterTodayEntries.
  ///
  /// In fr, this message translates to:
  /// **'Prises du jour'**
  String get waterTodayEntries;

  /// No description provided for @customizeBlocks.
  ///
  /// In fr, this message translates to:
  /// **'Blocs & ordre'**
  String get customizeBlocks;

  /// No description provided for @customizeBlocksSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Réorganiser ou masquer les blocs'**
  String get customizeBlocksSubtitle;

  /// No description provided for @customizeBlocksHint.
  ///
  /// In fr, this message translates to:
  /// **'Glissez pour réordonner. Au moins un bloc doit rester visible.'**
  String get customizeBlocksHint;

  /// No description provided for @resetOrder.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetOrder;

  /// No description provided for @correlationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Calories / Poids (14 j)'**
  String get correlationTitle;

  /// No description provided for @correlationAvgKcal.
  ///
  /// In fr, this message translates to:
  /// **'Moy. {kcal} kcal/j'**
  String correlationAvgKcal(int kcal);

  /// No description provided for @correlationWeightDelta.
  ///
  /// In fr, this message translates to:
  /// **'Poids : {delta} kg'**
  String correlationWeightDelta(String delta);

  /// No description provided for @correlationInsufficient.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez au moins 2 jours de repas et 2 pesées sur 14 jours pour voir la tendance.'**
  String get correlationInsufficient;

  /// No description provided for @correlationDeficitLoss.
  ///
  /// In fr, this message translates to:
  /// **'Déficit calorique moyen ({delta} kcal/j) cohérent avec une perte de poids.'**
  String correlationDeficitLoss(int delta);

  /// No description provided for @correlationSurplusGain.
  ///
  /// In fr, this message translates to:
  /// **'Surplus calorique moyen (+{delta} kcal/j) cohérent avec une prise de poids.'**
  String correlationSurplusGain(int delta);

  /// No description provided for @correlationDeficitGain.
  ///
  /// In fr, this message translates to:
  /// **'Déficit calorique moyen ({delta} kcal/j) mais poids en hausse.'**
  String correlationDeficitGain(int delta);

  /// No description provided for @correlationSurplusLoss.
  ///
  /// In fr, this message translates to:
  /// **'Surplus calorique moyen (+{delta} kcal/j) mais poids en baisse.'**
  String correlationSurplusLoss(int delta);

  /// No description provided for @correlationStable.
  ///
  /// In fr, this message translates to:
  /// **'Apports proches de l\'objectif et poids stable.'**
  String get correlationStable;

  /// No description provided for @autoBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde automatique'**
  String get autoBackup;

  /// No description provided for @autoBackupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quotidienne · 2 versions max conservées'**
  String get autoBackupSubtitle;

  /// No description provided for @autoBackupLast.
  ///
  /// In fr, this message translates to:
  /// **'Dernière : {date}'**
  String autoBackupLast(String date);

  /// No description provided for @autoBackupNever.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sauvegarde automatique encore effectuée'**
  String get autoBackupNever;

  /// No description provided for @autoBackupNow.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder maintenant'**
  String get autoBackupNow;

  /// No description provided for @autoBackupDone.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde automatique effectuée ({count}/2 conservées).'**
  String autoBackupDone(int count);

  /// No description provided for @periodMonth.
  ///
  /// In fr, this message translates to:
  /// **'1 mois'**
  String get periodMonth;

  /// No description provided for @periodSixMonths.
  ///
  /// In fr, this message translates to:
  /// **'6 mois'**
  String get periodSixMonths;

  /// No description provided for @periodYear.
  ///
  /// In fr, this message translates to:
  /// **'1 an'**
  String get periodYear;

  /// No description provided for @periodAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get periodAll;

  /// No description provided for @periodDays.
  ///
  /// In fr, this message translates to:
  /// **'{count} jours'**
  String periodDays(int count);

  /// No description provided for @sinceDate.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le {date}'**
  String sinceDate(Object date);

  /// No description provided for @fromDate.
  ///
  /// In fr, this message translates to:
  /// **'À partir du {date}'**
  String fromDate(Object date);

  /// No description provided for @customPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisée'**
  String get customPeriod;

  /// No description provided for @dietTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation'**
  String get dietTitle;

  /// No description provided for @dailyGoals.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs journaliers'**
  String get dailyGoals;

  /// No description provided for @addMeal.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un repas'**
  String get addMeal;

  /// No description provided for @myMeals.
  ///
  /// In fr, this message translates to:
  /// **'Mes repas'**
  String get myMeals;

  /// No description provided for @noMyMeals.
  ///
  /// In fr, this message translates to:
  /// **'Aucun repas enregistré. Créez un modèle pour gagner du temps.'**
  String get noMyMeals;

  /// No description provided for @createMyMeal.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau modèle'**
  String get createMyMeal;

  /// No description provided for @editMyMeal.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le modèle'**
  String get editMyMeal;

  /// No description provided for @mealTemplateName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du modèle'**
  String get mealTemplateName;

  /// No description provided for @saveAsTemplate.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer dans Mes repas'**
  String get saveAsTemplate;

  /// No description provided for @templateSaved.
  ///
  /// In fr, this message translates to:
  /// **'Modèle « {name} » enregistré.'**
  String templateSaved(String name);

  /// No description provided for @templateDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Modèle supprimé.'**
  String get templateDeleted;

  /// No description provided for @useTemplate.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get useTemplate;

  /// No description provided for @backToToday.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à aujourd’hui'**
  String get backToToday;

  /// No description provided for @mealsOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Repas du jour'**
  String get mealsOfDay;

  /// No description provided for @todayBadge.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get todayBadge;

  /// No description provided for @noDailyGoal.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objectif journalier défini pour le moment.'**
  String get noDailyGoal;

  /// No description provided for @configureGoals.
  ///
  /// In fr, this message translates to:
  /// **'Configurer les objectifs'**
  String get configureGoals;

  /// No description provided for @noMealForDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucun repas pour ce jour.\nTouchez « ＋ » pour en ajouter un.'**
  String get noMealForDay;

  /// No description provided for @thisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get thisWeek;

  /// No description provided for @weekOf.
  ///
  /// In fr, this message translates to:
  /// **'Semaine du {date}'**
  String weekOf(Object date);

  /// No description provided for @backToTodayLabel.
  ///
  /// In fr, this message translates to:
  /// **'→ revenir à aujourd’hui'**
  String get backToTodayLabel;

  /// No description provided for @previousWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine précédente'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine suivante'**
  String get nextWeek;

  /// No description provided for @mealTypeBreakfast.
  ///
  /// In fr, this message translates to:
  /// **'Petit-déj'**
  String get mealTypeBreakfast;

  /// No description provided for @mealTypeLunch.
  ///
  /// In fr, this message translates to:
  /// **'Déjeuner'**
  String get mealTypeLunch;

  /// No description provided for @mealTypeDinner.
  ///
  /// In fr, this message translates to:
  /// **'Dîner'**
  String get mealTypeDinner;

  /// No description provided for @mealTypeSnack.
  ///
  /// In fr, this message translates to:
  /// **'En-cas'**
  String get mealTypeSnack;

  /// No description provided for @macroCalories.
  ///
  /// In fr, this message translates to:
  /// **'kcal'**
  String get macroCalories;

  /// No description provided for @macroProtein.
  ///
  /// In fr, this message translates to:
  /// **'Protéines'**
  String get macroProtein;

  /// No description provided for @macroFat.
  ///
  /// In fr, this message translates to:
  /// **'Lipides'**
  String get macroFat;

  /// No description provided for @macroCarbs.
  ///
  /// In fr, this message translates to:
  /// **'Glucides'**
  String get macroCarbs;

  /// No description provided for @macroProteinLetter.
  ///
  /// In fr, this message translates to:
  /// **'P'**
  String get macroProteinLetter;

  /// No description provided for @macroFatLetter.
  ///
  /// In fr, this message translates to:
  /// **'L'**
  String get macroFatLetter;

  /// No description provided for @macroCarbsLetter.
  ///
  /// In fr, this message translates to:
  /// **'G'**
  String get macroCarbsLetter;

  /// No description provided for @caloriesField.
  ///
  /// In fr, this message translates to:
  /// **'Calories (kcal)'**
  String get caloriesField;

  /// No description provided for @proteinGrams.
  ///
  /// In fr, this message translates to:
  /// **'Protéines (g)'**
  String get proteinGrams;

  /// No description provided for @fatGrams.
  ///
  /// In fr, this message translates to:
  /// **'Lipides (g)'**
  String get fatGrams;

  /// No description provided for @carbsGrams.
  ///
  /// In fr, this message translates to:
  /// **'Glucides (g)'**
  String get carbsGrams;

  /// No description provided for @addMealTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un repas'**
  String get addMealTitle;

  /// No description provided for @editMealTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le repas'**
  String get editMealTitle;

  /// No description provided for @mealTypeField.
  ///
  /// In fr, this message translates to:
  /// **'Type de repas'**
  String get mealTypeField;

  /// No description provided for @searchFood.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un aliment'**
  String get searchFood;

  /// No description provided for @newFood.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel aliment'**
  String get newFood;

  /// No description provided for @noFoodFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun aliment trouvé.'**
  String get noFoodFound;

  /// No description provided for @oneServing.
  ///
  /// In fr, this message translates to:
  /// **'1 portion'**
  String get oneServing;

  /// No description provided for @gramsAbbr.
  ///
  /// In fr, this message translates to:
  /// **'g'**
  String get gramsAbbr;

  /// No description provided for @todayDash.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui — {date}'**
  String todayDash(Object date);

  /// No description provided for @reduce50g.
  ///
  /// In fr, this message translates to:
  /// **'Réduire de 50 g'**
  String get reduce50g;

  /// No description provided for @increase50g.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter de 50 g'**
  String get increase50g;

  /// No description provided for @remove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get remove;

  /// No description provided for @mealAdded.
  ///
  /// In fr, this message translates to:
  /// **'Repas ajouté ({type}).'**
  String mealAdded(Object type);

  /// No description provided for @mealModified.
  ///
  /// In fr, this message translates to:
  /// **'Repas modifié ({type}).'**
  String mealModified(Object type);

  /// No description provided for @mealDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Repas supprimé.'**
  String get mealDeleted;

  /// No description provided for @deleteMealQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce repas ?'**
  String get deleteMealQuestion;

  /// No description provided for @deleteMealButton.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le repas'**
  String get deleteMealButton;

  /// No description provided for @newFoodTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel aliment'**
  String get newFoodTitle;

  /// No description provided for @nameFrField.
  ///
  /// In fr, this message translates to:
  /// **'Nom (français)'**
  String get nameFrField;

  /// No description provided for @nameEnField.
  ///
  /// In fr, this message translates to:
  /// **'Nom (anglais)'**
  String get nameEnField;

  /// No description provided for @nameAtLeastOne.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez au moins l\'un des deux noms.'**
  String get nameAtLeastOne;

  /// No description provided for @nameField.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get nameField;

  /// No description provided for @invalidFoodValues.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez un nom et des valeurs valides.'**
  String get invalidFoodValues;

  /// No description provided for @editFoodTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'aliment'**
  String get editFoodTitle;

  /// No description provided for @deleteFoodQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet aliment ?'**
  String get deleteFoodQuestion;

  /// No description provided for @foodModified.
  ///
  /// In fr, this message translates to:
  /// **'Aliment modifié.'**
  String get foodModified;

  /// No description provided for @foodDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Aliment supprimé.'**
  String get foodDeleted;

  /// No description provided for @sectionFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get sectionFavorites;

  /// No description provided for @sectionRecents.
  ///
  /// In fr, this message translates to:
  /// **'Récents'**
  String get sectionRecents;

  /// No description provided for @sectionBase.
  ///
  /// In fr, this message translates to:
  /// **'Base'**
  String get sectionBase;

  /// No description provided for @noRecentFoods.
  ///
  /// In fr, this message translates to:
  /// **'Aucun aliment récent.'**
  String get noRecentFoods;

  /// No description provided for @goalsHint.
  ///
  /// In fr, this message translates to:
  /// **'En grammes pour les macronutriments.'**
  String get goalsHint;

  /// No description provided for @goalsSaved.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs journaliers enregistrés.'**
  String get goalsSaved;

  /// No description provided for @photosOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Photos du jour'**
  String get photosOfDay;

  /// No description provided for @photoShortLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get photoShortLabel;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get chooseFromGallery;

  /// No description provided for @allPhotosCount.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les photos ({count})'**
  String allPhotosCount(int count);

  /// No description provided for @foodPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos alimentaires'**
  String get foodPhotosTitle;

  /// No description provided for @photosMenuTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Menu photos'**
  String get photosMenuTooltip;

  /// No description provided for @noPhotoForDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucune photo ce jour'**
  String get noPhotoForDay;

  /// No description provided for @noPhotoForDayHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la caméra ou le menu ⋯'**
  String get noPhotoForDayHint;

  /// No description provided for @noPhotosYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune photo pour l’instant.'**
  String get noPhotosYet;

  /// No description provided for @photosGroupedByDaySummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Classées uniquement par jour · 1 photo au total} other{Classées uniquement par jour · {count} photos au total}}'**
  String photosGroupedByDaySummary(int count);

  /// No description provided for @photosCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 photo} other{{count} photos}}'**
  String photosCountLabel(int count);

  /// No description provided for @photoAddedForDay.
  ///
  /// In fr, this message translates to:
  /// **'Photo ajoutée au {date}.'**
  String photoAddedForDay(String date);

  /// No description provided for @photoDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Photo supprimée.'**
  String get photoDeleted;

  /// No description provided for @deletePhotoQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette photo ?'**
  String get deletePhotoQuestion;

  /// No description provided for @deletePhotoButton.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deletePhotoButton;

  /// No description provided for @photoStoredForDay.
  ///
  /// In fr, this message translates to:
  /// **'Rangée dans la journée du {date}'**
  String photoStoredForDay(String date);

  /// No description provided for @photoFileMissing.
  ///
  /// In fr, this message translates to:
  /// **'Fichier image introuvable'**
  String get photoFileMissing;

  /// No description provided for @photoError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ajouter la photo.'**
  String get photoError;

  /// No description provided for @yesterdayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterdayLabel;

  /// No description provided for @sleepTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sommeil'**
  String get sleepTitle;

  /// No description provided for @newNight.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle nuit'**
  String get newNight;

  /// No description provided for @now.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get now;

  /// No description provided for @noEntryYear.
  ///
  /// In fr, this message translates to:
  /// **'Aucune entrée en {year}. Touchez un jour pour en saisir une.'**
  String noEntryYear(Object year);

  /// No description provided for @avgSleep7d.
  ///
  /// In fr, this message translates to:
  /// **'Temps de sommeil'**
  String get avgSleep7d;

  /// No description provided for @avgBedtime7d.
  ///
  /// In fr, this message translates to:
  /// **'Heure de coucher'**
  String get avgBedtime7d;

  /// No description provided for @avgFallAsleep7d.
  ///
  /// In fr, this message translates to:
  /// **'Endormissement'**
  String get avgFallAsleep7d;

  /// No description provided for @avgFeeling7d.
  ///
  /// In fr, this message translates to:
  /// **'Ressenti'**
  String get avgFeeling7d;

  /// No description provided for @minutesUnit.
  ///
  /// In fr, this message translates to:
  /// **'min'**
  String get minutesUnit;

  /// No description provided for @nightOf.
  ///
  /// In fr, this message translates to:
  /// **'Nuit du {date}'**
  String nightOf(Object date);

  /// No description provided for @bedtimeField.
  ///
  /// In fr, this message translates to:
  /// **'Coucher'**
  String get bedtimeField;

  /// No description provided for @fallAsleepField.
  ///
  /// In fr, this message translates to:
  /// **'Endormissement'**
  String get fallAsleepField;

  /// No description provided for @wakeTimeField.
  ///
  /// In fr, this message translates to:
  /// **'Réveil'**
  String get wakeTimeField;

  /// No description provided for @wakeFeeling.
  ///
  /// In fr, this message translates to:
  /// **'Ressenti au réveil'**
  String get wakeFeeling;

  /// No description provided for @sleepSaved.
  ///
  /// In fr, this message translates to:
  /// **'Sommeil du {date} enregistré.'**
  String sleepSaved(Object date);

  /// No description provided for @sleepEntryDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Entrée du {date} supprimée.'**
  String sleepEntryDeleted(Object date);

  /// No description provided for @deleteSleepEntry.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’entrée'**
  String get deleteSleepEntry;

  /// No description provided for @sleepScheduleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Régularité du sommeil'**
  String get sleepScheduleTitle;

  /// No description provided for @weightTitle.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get weightTitle;

  /// No description provided for @periodLabel.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get periodLabel;

  /// No description provided for @evolutionPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Évolution (période)'**
  String get evolutionPeriod;

  /// No description provided for @startWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids de départ'**
  String get startWeight;

  /// No description provided for @gapToGoal.
  ///
  /// In fr, this message translates to:
  /// **'Écart à l’objectif'**
  String get gapToGoal;

  /// No description provided for @goalReached.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint'**
  String get goalReached;

  /// No description provided for @goalRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Encore {kg} kg'**
  String goalRemaining(Object kg);

  /// No description provided for @goalOvershot.
  ///
  /// In fr, this message translates to:
  /// **'Dépassé de {kg} kg'**
  String goalOvershot(Object kg);

  /// No description provided for @currentWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids actuel'**
  String get currentWeight;

  /// No description provided for @editGoal.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’objectif'**
  String get editGoal;

  /// No description provided for @manageWeighIns.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les pesées'**
  String get manageWeighIns;

  /// No description provided for @goalSummary.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % · {weight} · {remaining}'**
  String goalSummary(Object percent, Object remaining, Object weight);

  /// No description provided for @addWeightGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objectif de poids'**
  String get addWeightGoalTitle;

  /// No description provided for @editWeightGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’objectif de poids'**
  String get editWeightGoalTitle;

  /// No description provided for @usePlusForWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez le bouton « + » pour ajouter une pesée.\nL’évolution apparaîtra ici.'**
  String get usePlusForWeighIn;

  /// No description provided for @weightField.
  ///
  /// In fr, this message translates to:
  /// **'Poids (kg)'**
  String get weightField;

  /// No description provided for @goalWeightField.
  ///
  /// In fr, this message translates to:
  /// **'Poids objectif (kg)'**
  String get goalWeightField;

  /// No description provided for @startWeightField.
  ///
  /// In fr, this message translates to:
  /// **'Poids de départ (kg)'**
  String get startWeightField;

  /// No description provided for @startDateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Départ le : {date}'**
  String startDateLabel(Object date);

  /// No description provided for @weighInDateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Date de pesée : {date}'**
  String weighInDateLabel(Object date);

  /// No description provided for @validWeightError.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un poids valide (en kg).'**
  String get validWeightError;

  /// No description provided for @weighInSaved.
  ///
  /// In fr, this message translates to:
  /// **'Pesée du {date} enregistrée.'**
  String weighInSaved(Object date);

  /// No description provided for @weighInDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Pesée du {date} supprimée.'**
  String weighInDeleted(Object date);

  /// No description provided for @deleteWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la pesée'**
  String get deleteWeighIn;

  /// No description provided for @weightGoalSaved.
  ///
  /// In fr, this message translates to:
  /// **'Objectif de poids enregistré.'**
  String get weightGoalSaved;

  /// No description provided for @weightGoalDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Objectif de poids supprimé.'**
  String get weightGoalDeleted;

  /// No description provided for @validGoalError.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l’objectif et le poids de départ (en kg).'**
  String get validGoalError;

  /// No description provided for @deleteGoal.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’objectif'**
  String get deleteGoal;

  /// No description provided for @myWeighIns.
  ///
  /// In fr, this message translates to:
  /// **'Mes pesées'**
  String get myWeighIns;

  /// No description provided for @deleteThisWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette pesée ?'**
  String get deleteThisWeighIn;

  /// No description provided for @weightEntryInfo.
  ///
  /// In fr, this message translates to:
  /// **'Pesée du {date} : {weight} kg.'**
  String weightEntryInfo(Object date, Object weight);

  /// No description provided for @deleteEntriesQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {count, plural, one{1 pesée} other{{count} pesées}} ?'**
  String deleteEntriesQuestion(num count);

  /// No description provided for @irreversible.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible.'**
  String get irreversible;

  /// No description provided for @addWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une pesée'**
  String get addWeighIn;

  /// No description provided for @manageMultiple.
  ///
  /// In fr, this message translates to:
  /// **'Gérer plusieurs pesées'**
  String get manageMultiple;

  /// No description provided for @deleteAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout supprimer'**
  String get deleteAll;

  /// No description provided for @deleteSelectedCount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {count, plural, one{1 pesée} other{{count} pesées}}'**
  String deleteSelectedCount(num count);

  /// No description provided for @entriesDeleted.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 pesée supprimée.} other{{count} pesées supprimées.}}'**
  String entriesDeleted(num count);

  /// No description provided for @options.
  ///
  /// In fr, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @deselectAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout désélectionner'**
  String get deselectAll;

  /// No description provided for @selectMultiple.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner plusieurs'**
  String get selectMultiple;

  /// No description provided for @noWeighInsYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pesée enregistrée.\nUtilisez « + » pour en ajouter une.'**
  String get noWeighInsYet;

  /// No description provided for @newWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle pesée'**
  String get newWeighIn;

  /// No description provided for @editWeighIn.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la pesée'**
  String get editWeighIn;

  /// No description provided for @backupInvalidApp.
  ///
  /// In fr, this message translates to:
  /// **'Fichier de sauvegarde invalide (clé « app » manquante).'**
  String get backupInvalidApp;

  /// No description provided for @backupInvalidKey.
  ///
  /// In fr, this message translates to:
  /// **'Structure invalide : « {key} » manquant ou incorrect.'**
  String backupInvalidKey(Object key);

  /// No description provided for @kcal.
  ///
  /// In fr, this message translates to:
  /// **'{value} kcal'**
  String kcal(Object value);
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
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
