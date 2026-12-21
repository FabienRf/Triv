// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Triv';

  @override
  String get settings => 'Paramètres';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get deleteThis => 'Supprimer';

  @override
  String get see => 'Voir';

  @override
  String get ok => 'OK';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get noDataPeriod => 'Aucune donnée sur la période sélectionnée.';

  @override
  String get newEntry => 'Nouvelle saisie';

  @override
  String newEntryFor(Object title) {
    return 'Nouvelle saisie — $title';
  }

  @override
  String loadError(Object error) {
    return 'Erreur de chargement : $error';
  }

  @override
  String get menu => 'Menu';

  @override
  String get helloGreeting => 'Bonjour,';

  @override
  String get sectionToday => 'Aujourd’hui';

  @override
  String get sleep => 'Sommeil';

  @override
  String get weight => 'Poids';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get notRecorded => 'Non saisi';

  @override
  String felt(Object value) {
    return 'Ressenti $value/5';
  }

  @override
  String get noWeighIn => 'Aucune pesée';

  @override
  String get addGoal => 'Ajouter un objectif';

  @override
  String goalTarget(Object weight) {
    return 'Objectif : $weight kg';
  }

  @override
  String get noMealEntered => 'Aucun repas saisi';

  @override
  String kcalFraction(Object kcal, Object kcalGoal) {
    return '$kcal / $kcalGoal kcal';
  }

  @override
  String get avgNights7d => 'Moy. 7 nuits';

  @override
  String kcalRemaining(Object kcal) {
    return '$kcal kcal restantes';
  }

  @override
  String mealsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repas',
      one: '1 repas',
    );
    return '$_temp0';
  }

  @override
  String get hello => 'Bonjour';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get howToCallYou => 'Comment devons-nous vous appeler ?';

  @override
  String get firstName => 'Prénom';

  @override
  String get yourFirstName => 'Votre prénom';

  @override
  String get getStarted => 'Commencer';

  @override
  String get importBackup => 'Importer une sauvegarde';

  @override
  String get cannotReadFile => 'Impossible de lire le fichier.';

  @override
  String get invalidJson => 'Fichier JSON invalide.';

  @override
  String importFailed(Object message) {
    return 'Import impossible : $message';
  }

  @override
  String get importFailedHeader => 'Import impossible';

  @override
  String get accountSection => 'Compte';

  @override
  String get notProvided => 'Non renseigné';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get preferDark => 'Préférer le thème sombre';

  @override
  String get primaryColor => 'Couleur principale';

  @override
  String get primaryColorSubtitle => 'Teinte des boutons, barres et graphiques';

  @override
  String get defaultColor => 'Par défaut';

  @override
  String get colorPickerTitle => 'Couleur principale';

  @override
  String get languageSection => 'Langue';

  @override
  String get languageFr => 'Français';

  @override
  String get languageEn => 'English';

  @override
  String get dataSection => 'Données';

  @override
  String get exportBackup => 'Exporter une sauvegarde';

  @override
  String get exportBackupSubtitle => 'Toutes les données en un fichier JSON';

  @override
  String get importBackupSubtitle => 'Remplace les données locales';

  @override
  String get exportDialogTitle => 'Exporter la sauvegarde';

  @override
  String get exportCancelled => 'Export annulé.';

  @override
  String backupExported(Object uri) {
    return 'Sauvegarde exportée.\n$uri';
  }

  @override
  String get importBackupQuestion => 'Importer la sauvegarde ?';

  @override
  String get importWarning =>
      'Les données locales actuelles seront remplacées par celles contenues dans le fichier. Cette action est irréversible.';

  @override
  String get importSuccess => 'Données importées avec succès.';

  @override
  String get appLocalData => 'Triv — données 100% locales';

  @override
  String get hydration => 'Hydratation';

  @override
  String get waterGoal => 'Objectif d\'eau';

  @override
  String get waterGoalMl => 'Objectif journalier (ml)';

  @override
  String get waterCustomAmount => 'Quantité personnalisée (ml)';

  @override
  String get waterTodayTotal => 'Aujourd\'hui';

  @override
  String get waterAvg7d => 'Moy. 7 jours';

  @override
  String get waterGoalReached => 'Objectif atteint';

  @override
  String waterRemaining(int ml) {
    return '$ml ml restants';
  }

  @override
  String get waterNoEntries => 'Aucune prise aujourd\'hui';

  @override
  String waterAdded(int ml) {
    return '+$ml ml ajoutés.';
  }

  @override
  String get waterTodayEntries => 'Prises du jour';

  @override
  String get customizeBlocks => 'Blocs & ordre';

  @override
  String get customizeBlocksSubtitle => 'Réorganiser ou masquer les blocs';

  @override
  String get customizeBlocksHint =>
      'Glissez pour réordonner. Au moins un bloc doit rester visible.';

  @override
  String get resetOrder => 'Réinitialiser';

  @override
  String get correlationTitle => 'Calories / Poids (14 j)';

  @override
  String correlationAvgKcal(int kcal) {
    return 'Moy. $kcal kcal/j';
  }

  @override
  String correlationWeightDelta(String delta) {
    return 'Poids : $delta kg';
  }

  @override
  String get correlationInsufficient =>
      'Saisissez au moins 2 jours de repas et 2 pesées sur 14 jours pour voir la tendance.';

  @override
  String correlationDeficitLoss(int delta) {
    return 'Déficit calorique moyen ($delta kcal/j) cohérent avec une perte de poids.';
  }

  @override
  String correlationSurplusGain(int delta) {
    return 'Surplus calorique moyen (+$delta kcal/j) cohérent avec une prise de poids.';
  }

  @override
  String correlationDeficitGain(int delta) {
    return 'Déficit calorique moyen ($delta kcal/j) mais poids en hausse.';
  }

  @override
  String correlationSurplusLoss(int delta) {
    return 'Surplus calorique moyen (+$delta kcal/j) mais poids en baisse.';
  }

  @override
  String get correlationStable =>
      'Apports proches de l\'objectif et poids stable.';

  @override
  String get autoBackup => 'Sauvegarde automatique';

  @override
  String get autoBackupSubtitle => 'Quotidienne · 2 versions max conservées';

  @override
  String autoBackupLast(String date) {
    return 'Dernière : $date';
  }

  @override
  String get autoBackupNever =>
      'Aucune sauvegarde automatique encore effectuée';

  @override
  String get autoBackupNow => 'Sauvegarder maintenant';

  @override
  String autoBackupDone(int count) {
    return 'Sauvegarde automatique effectuée ($count/2 conservées).';
  }

  @override
  String get periodMonth => '1 mois';

  @override
  String get periodSixMonths => '6 mois';

  @override
  String get periodYear => '1 an';

  @override
  String get periodAll => 'Tout';

  @override
  String periodDays(int count) {
    return '$count jours';
  }

  @override
  String sinceDate(Object date) {
    return 'Depuis le $date';
  }

  @override
  String fromDate(Object date) {
    return 'À partir du $date';
  }

  @override
  String get customPeriod => 'Personnalisée';

  @override
  String get dietTitle => 'Alimentation';

  @override
  String get dailyGoals => 'Objectifs journaliers';

  @override
  String get addMeal => 'Ajouter un repas';

  @override
  String get myMeals => 'Mes repas';

  @override
  String get noMyMeals =>
      'Aucun repas enregistré. Créez un modèle pour gagner du temps.';

  @override
  String get createMyMeal => 'Nouveau modèle';

  @override
  String get editMyMeal => 'Modifier le modèle';

  @override
  String get mealTemplateName => 'Nom du modèle';

  @override
  String get saveAsTemplate => 'Enregistrer dans Mes repas';

  @override
  String templateSaved(String name) {
    return 'Modèle « $name » enregistré.';
  }

  @override
  String get templateDeleted => 'Modèle supprimé.';

  @override
  String get useTemplate => 'Utiliser';

  @override
  String get backToToday => 'Revenir à aujourd’hui';

  @override
  String get mealsOfDay => 'Repas du jour';

  @override
  String get todayBadge => 'Aujourd’hui';

  @override
  String get noDailyGoal => 'Aucun objectif journalier défini pour le moment.';

  @override
  String get configureGoals => 'Configurer les objectifs';

  @override
  String get noMealForDay =>
      'Aucun repas pour ce jour.\nTouchez « ＋ » pour en ajouter un.';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String weekOf(Object date) {
    return 'Semaine du $date';
  }

  @override
  String get backToTodayLabel => '→ revenir à aujourd’hui';

  @override
  String get previousWeek => 'Semaine précédente';

  @override
  String get nextWeek => 'Semaine suivante';

  @override
  String get mealTypeBreakfast => 'Petit-déj';

  @override
  String get mealTypeLunch => 'Déjeuner';

  @override
  String get mealTypeDinner => 'Dîner';

  @override
  String get mealTypeSnack => 'En-cas';

  @override
  String get macroCalories => 'kcal';

  @override
  String get macroProtein => 'Protéines';

  @override
  String get macroFat => 'Lipides';

  @override
  String get macroCarbs => 'Glucides';

  @override
  String get macroProteinLetter => 'P';

  @override
  String get macroFatLetter => 'L';

  @override
  String get macroCarbsLetter => 'G';

  @override
  String get caloriesField => 'Calories (kcal)';

  @override
  String get proteinGrams => 'Protéines (g)';

  @override
  String get fatGrams => 'Lipides (g)';

  @override
  String get carbsGrams => 'Glucides (g)';

  @override
  String get addMealTitle => 'Ajouter un repas';

  @override
  String get editMealTitle => 'Modifier le repas';

  @override
  String get mealTypeField => 'Type de repas';

  @override
  String get searchFood => 'Rechercher un aliment';

  @override
  String get newFood => 'Nouvel aliment';

  @override
  String get noFoodFound => 'Aucun aliment trouvé.';

  @override
  String get oneServing => '1 portion';

  @override
  String get gramsAbbr => 'g';

  @override
  String todayDash(Object date) {
    return 'Aujourd’hui — $date';
  }

  @override
  String get reduce50g => 'Réduire de 50 g';

  @override
  String get increase50g => 'Augmenter de 50 g';

  @override
  String get remove => 'Retirer';

  @override
  String mealAdded(Object type) {
    return 'Repas ajouté ($type).';
  }

  @override
  String mealModified(Object type) {
    return 'Repas modifié ($type).';
  }

  @override
  String get mealDeleted => 'Repas supprimé.';

  @override
  String get deleteMealQuestion => 'Supprimer ce repas ?';

  @override
  String get deleteMealButton => 'Supprimer le repas';

  @override
  String get newFoodTitle => 'Nouvel aliment';

  @override
  String get nameFrField => 'Nom (français)';

  @override
  String get nameEnField => 'Nom (anglais)';

  @override
  String get nameAtLeastOne => 'Renseignez au moins l\'un des deux noms.';

  @override
  String get nameField => 'Nom';

  @override
  String get invalidFoodValues => 'Renseignez un nom et des valeurs valides.';

  @override
  String get editFoodTitle => 'Modifier l\'aliment';

  @override
  String get deleteFoodQuestion => 'Supprimer cet aliment ?';

  @override
  String get foodModified => 'Aliment modifié.';

  @override
  String get foodDeleted => 'Aliment supprimé.';

  @override
  String get sectionFavorites => 'Favoris';

  @override
  String get sectionRecents => 'Récents';

  @override
  String get sectionBase => 'Base';

  @override
  String get noRecentFoods => 'Aucun aliment récent.';

  @override
  String get goalsHint => 'En grammes pour les macronutriments.';

  @override
  String get goalsSaved => 'Objectifs journaliers enregistrés.';

  @override
  String get photosOfDay => 'Photos du jour';

  @override
  String get photoShortLabel => 'Photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String allPhotosCount(int count) {
    return 'Toutes les photos ($count)';
  }

  @override
  String get foodPhotosTitle => 'Photos alimentaires';

  @override
  String get photosMenuTooltip => 'Menu photos';

  @override
  String get noPhotoForDay => 'Aucune photo ce jour';

  @override
  String get noPhotoForDayHint => 'Touchez la caméra ou le menu ⋯';

  @override
  String get noPhotosYet => 'Aucune photo pour l’instant.';

  @override
  String photosGroupedByDaySummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Classées uniquement par jour · $count photos au total',
      one: 'Classées uniquement par jour · 1 photo au total',
    );
    return '$_temp0';
  }

  @override
  String photosCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String photoAddedForDay(String date) {
    return 'Photo ajoutée au $date.';
  }

  @override
  String get photoDeleted => 'Photo supprimée.';

  @override
  String get deletePhotoQuestion => 'Supprimer cette photo ?';

  @override
  String get deletePhotoButton => 'Supprimer';

  @override
  String photoStoredForDay(String date) {
    return 'Rangée dans la journée du $date';
  }

  @override
  String get photoFileMissing => 'Fichier image introuvable';

  @override
  String get photoError => 'Impossible d’ajouter la photo.';

  @override
  String get yesterdayLabel => 'Hier';

  @override
  String get sleepTitle => 'Sommeil';

  @override
  String get newNight => 'Nouvelle nuit';

  @override
  String get now => 'Maintenant';

  @override
  String noEntryYear(Object year) {
    return 'Aucune entrée en $year. Touchez un jour pour en saisir une.';
  }

  @override
  String get avgSleep7d => 'Temps de sommeil';

  @override
  String get avgBedtime7d => 'Heure de coucher';

  @override
  String get avgFallAsleep7d => 'Endormissement';

  @override
  String get avgFeeling7d => 'Ressenti';

  @override
  String get minutesUnit => 'min';

  @override
  String nightOf(Object date) {
    return 'Nuit du $date';
  }

  @override
  String get bedtimeField => 'Coucher';

  @override
  String get fallAsleepField => 'Endormissement';

  @override
  String get wakeTimeField => 'Réveil';

  @override
  String get wakeFeeling => 'Ressenti au réveil';

  @override
  String sleepSaved(Object date) {
    return 'Sommeil du $date enregistré.';
  }

  @override
  String sleepEntryDeleted(Object date) {
    return 'Entrée du $date supprimée.';
  }

  @override
  String get deleteSleepEntry => 'Supprimer l’entrée';

  @override
  String get sleepScheduleTitle => 'Régularité du sommeil';

  @override
  String get weightTitle => 'Poids';

  @override
  String get periodLabel => 'Période';

  @override
  String get evolutionPeriod => 'Évolution (période)';

  @override
  String get startWeight => 'Poids de départ';

  @override
  String get gapToGoal => 'Écart à l’objectif';

  @override
  String get goalReached => 'Objectif atteint';

  @override
  String goalRemaining(Object kg) {
    return 'Encore $kg kg';
  }

  @override
  String goalOvershot(Object kg) {
    return 'Dépassé de $kg kg';
  }

  @override
  String get currentWeight => 'Poids actuel';

  @override
  String get editGoal => 'Modifier l’objectif';

  @override
  String get manageWeighIns => 'Gérer les pesées';

  @override
  String goalSummary(Object percent, Object remaining, Object weight) {
    return '$percent % · $weight · $remaining';
  }

  @override
  String get addWeightGoalTitle => 'Ajouter un objectif de poids';

  @override
  String get editWeightGoalTitle => 'Modifier l’objectif de poids';

  @override
  String get usePlusForWeighIn =>
      'Utilisez le bouton « + » pour ajouter une pesée.\nL’évolution apparaîtra ici.';

  @override
  String get weightField => 'Poids (kg)';

  @override
  String get goalWeightField => 'Poids objectif (kg)';

  @override
  String get startWeightField => 'Poids de départ (kg)';

  @override
  String startDateLabel(Object date) {
    return 'Départ le : $date';
  }

  @override
  String weighInDateLabel(Object date) {
    return 'Date de pesée : $date';
  }

  @override
  String get validWeightError => 'Saisissez un poids valide (en kg).';

  @override
  String weighInSaved(Object date) {
    return 'Pesée du $date enregistrée.';
  }

  @override
  String weighInDeleted(Object date) {
    return 'Pesée du $date supprimée.';
  }

  @override
  String get deleteWeighIn => 'Supprimer la pesée';

  @override
  String get weightGoalSaved => 'Objectif de poids enregistré.';

  @override
  String get weightGoalDeleted => 'Objectif de poids supprimé.';

  @override
  String get validGoalError =>
      'Saisissez l’objectif et le poids de départ (en kg).';

  @override
  String get deleteGoal => 'Supprimer l’objectif';

  @override
  String get myWeighIns => 'Mes pesées';

  @override
  String get deleteThisWeighIn => 'Supprimer cette pesée ?';

  @override
  String weightEntryInfo(Object date, Object weight) {
    return 'Pesée du $date : $weight kg.';
  }

  @override
  String deleteEntriesQuestion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesées',
      one: '1 pesée',
    );
    return 'Supprimer $_temp0 ?';
  }

  @override
  String get irreversible => 'Cette action est irréversible.';

  @override
  String get addWeighIn => 'Ajouter une pesée';

  @override
  String get manageMultiple => 'Gérer plusieurs pesées';

  @override
  String get deleteAll => 'Tout supprimer';

  @override
  String deleteSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesées',
      one: '1 pesée',
    );
    return 'Supprimer $_temp0';
  }

  @override
  String entriesDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesées supprimées.',
      one: '1 pesée supprimée.',
    );
    return '$_temp0';
  }

  @override
  String get options => 'Options';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectMultiple => 'Sélectionner plusieurs';

  @override
  String get noWeighInsYet =>
      'Aucune pesée enregistrée.\nUtilisez « + » pour en ajouter une.';

  @override
  String get newWeighIn => 'Nouvelle pesée';

  @override
  String get editWeighIn => 'Modifier la pesée';

  @override
  String get backupInvalidApp =>
      'Fichier de sauvegarde invalide (clé « app » manquante).';

  @override
  String backupInvalidKey(Object key) {
    return 'Structure invalide : « $key » manquant ou incorrect.';
  }

  @override
  String kcal(Object value) {
    return '$value kcal';
  }
}
