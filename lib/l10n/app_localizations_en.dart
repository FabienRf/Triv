// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Triv';

  @override
  String get settings => 'Settings';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get deleteThis => 'Delete';

  @override
  String get see => 'View';

  @override
  String get ok => 'OK';

  @override
  String get noData => 'No data';

  @override
  String get noDataPeriod => 'No data for the selected period.';

  @override
  String get newEntry => 'New entry';

  @override
  String newEntryFor(Object title) {
    return 'New entry — $title';
  }

  @override
  String loadError(Object error) {
    return 'Loading error: $error';
  }

  @override
  String get menu => 'Menu';

  @override
  String get helloGreeting => 'Hello,';

  @override
  String get sectionToday => 'Today';

  @override
  String get sleep => 'Sleep';

  @override
  String get weight => 'Weight';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String felt(Object value) {
    return 'Felt $value/5';
  }

  @override
  String get noWeighIn => 'No weigh-in';

  @override
  String get addGoal => 'Add a goal';

  @override
  String goalTarget(Object weight) {
    return 'Goal: $weight kg';
  }

  @override
  String get noMealEntered => 'No meal entered';

  @override
  String kcalFraction(Object kcal, Object kcalGoal) {
    return '$kcal / $kcalGoal kcal';
  }

  @override
  String get avgNights7d => '7-night avg';

  @override
  String kcalRemaining(Object kcal) {
    return '$kcal kcal left';
  }

  @override
  String mealsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
  }

  @override
  String get hello => 'Hello';

  @override
  String get welcome => 'Welcome';

  @override
  String get howToCallYou => 'What should we call you?';

  @override
  String get firstName => 'First name';

  @override
  String get yourFirstName => 'Your first name';

  @override
  String get getStarted => 'Get started';

  @override
  String get importBackup => 'Import a backup';

  @override
  String get cannotReadFile => 'Could not read the file.';

  @override
  String get invalidJson => 'Invalid JSON file.';

  @override
  String importFailed(Object message) {
    return 'Import failed: $message';
  }

  @override
  String get importFailedHeader => 'Import failed';

  @override
  String get accountSection => 'Account';

  @override
  String get notProvided => 'Not provided';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get preferDark => 'Prefer the dark theme';

  @override
  String get primaryColor => 'Primary color';

  @override
  String get primaryColorSubtitle => 'Tint used by buttons, bars and charts';

  @override
  String get defaultColor => 'Default';

  @override
  String get colorPickerTitle => 'Primary color';

  @override
  String get languageSection => 'Language';

  @override
  String get languageFr => 'Français';

  @override
  String get languageEn => 'English';

  @override
  String get dataSection => 'Data';

  @override
  String get exportBackup => 'Export a backup';

  @override
  String get exportBackupSubtitle => 'All your data in a single JSON file';

  @override
  String get importBackupSubtitle => 'Replaces local data';

  @override
  String get exportDialogTitle => 'Export the backup';

  @override
  String get exportCancelled => 'Export cancelled.';

  @override
  String backupExported(Object uri) {
    return 'Backup exported.\n$uri';
  }

  @override
  String get importBackupQuestion => 'Import the backup?';

  @override
  String get importWarning =>
      'Your current local data will be replaced with the data in the file. This action cannot be undone.';

  @override
  String get importSuccess => 'Data imported successfully.';

  @override
  String get appLocalData => 'Triv — 100% local data';

  @override
  String get hydration => 'Hydration';

  @override
  String get waterGoal => 'Water goal';

  @override
  String get waterGoalMl => 'Daily goal (ml)';

  @override
  String get waterCustomAmount => 'Custom amount (ml)';

  @override
  String get waterTodayTotal => 'Today';

  @override
  String get waterAvg7d => '7-day avg';

  @override
  String get waterGoalReached => 'Goal reached';

  @override
  String waterRemaining(int ml) {
    return '$ml ml left';
  }

  @override
  String get waterNoEntries => 'No water logged today';

  @override
  String waterAdded(int ml) {
    return '+$ml ml added.';
  }

  @override
  String get waterTodayEntries => 'Today\'s entries';

  @override
  String get customizeBlocks => 'Blocks & order';

  @override
  String get customizeBlocksSubtitle => 'Reorder or hide blocks';

  @override
  String get customizeBlocksHint =>
      'Drag to reorder. At least one block must stay visible.';

  @override
  String get resetOrder => 'Reset';

  @override
  String get correlationTitle => 'Calories / Weight (14d)';

  @override
  String correlationAvgKcal(int kcal) {
    return 'Avg $kcal kcal/d';
  }

  @override
  String correlationWeightDelta(String delta) {
    return 'Weight: $delta kg';
  }

  @override
  String get correlationInsufficient =>
      'Log at least 2 days of meals and 2 weigh-ins over 14 days to see the trend.';

  @override
  String correlationDeficitLoss(int delta) {
    return 'Average calorie deficit ($delta kcal/d) aligns with weight loss.';
  }

  @override
  String correlationSurplusGain(int delta) {
    return 'Average calorie surplus (+$delta kcal/d) aligns with weight gain.';
  }

  @override
  String correlationDeficitGain(int delta) {
    return 'Average calorie deficit ($delta kcal/d) yet weight increased.';
  }

  @override
  String correlationSurplusLoss(int delta) {
    return 'Average calorie surplus (+$delta kcal/d) yet weight decreased.';
  }

  @override
  String get correlationStable => 'Intake close to goal and stable weight.';

  @override
  String get autoBackup => 'Scheduled backup';

  @override
  String get autoBackupSubtitle => 'Daily · keeps at most 2 versions';

  @override
  String autoBackupLast(String date) {
    return 'Last: $date';
  }

  @override
  String get autoBackupNever => 'No automatic backup yet';

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String autoBackupDone(int count) {
    return 'Automatic backup completed ($count/2 kept).';
  }

  @override
  String get periodMonth => '1 month';

  @override
  String get periodSixMonths => '6 months';

  @override
  String get periodYear => '1 year';

  @override
  String get periodAll => 'All';

  @override
  String periodDays(int count) {
    return '$count days';
  }

  @override
  String sinceDate(Object date) {
    return 'Since $date';
  }

  @override
  String fromDate(Object date) {
    return 'From $date';
  }

  @override
  String get customPeriod => 'Custom';

  @override
  String get dietTitle => 'Diet';

  @override
  String get dailyGoals => 'Daily goals';

  @override
  String get addMeal => 'Add a meal';

  @override
  String get myMeals => 'My meals';

  @override
  String get noMyMeals => 'No saved meals yet. Create a template to save time.';

  @override
  String get createMyMeal => 'New template';

  @override
  String get editMyMeal => 'Edit template';

  @override
  String get mealTemplateName => 'Template name';

  @override
  String get saveAsTemplate => 'Save to My meals';

  @override
  String templateSaved(String name) {
    return 'Template \"$name\" saved.';
  }

  @override
  String get templateDeleted => 'Template deleted.';

  @override
  String get useTemplate => 'Use';

  @override
  String get backToToday => 'Back to today';

  @override
  String get mealsOfDay => 'Meals of the day';

  @override
  String get todayBadge => 'Today';

  @override
  String get noDailyGoal => 'No daily goal set yet.';

  @override
  String get configureGoals => 'Set up goals';

  @override
  String get noMealForDay => 'No meal for this day.\nTap “＋” to add one.';

  @override
  String get thisWeek => 'This week';

  @override
  String weekOf(Object date) {
    return 'Week of $date';
  }

  @override
  String get backToTodayLabel => '→ back to today';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get mealTypeBreakfast => 'Breakfast';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeDinner => 'Dinner';

  @override
  String get mealTypeSnack => 'Snack';

  @override
  String get macroCalories => 'kcal';

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroFat => 'Fat';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroProteinLetter => 'P';

  @override
  String get macroFatLetter => 'F';

  @override
  String get macroCarbsLetter => 'C';

  @override
  String get caloriesField => 'Calories (kcal)';

  @override
  String get proteinGrams => 'Protein (g)';

  @override
  String get fatGrams => 'Fat (g)';

  @override
  String get carbsGrams => 'Carbs (g)';

  @override
  String get addMealTitle => 'Add a meal';

  @override
  String get editMealTitle => 'Edit meal';

  @override
  String get mealTypeField => 'Meal type';

  @override
  String get searchFood => 'Search for a food';

  @override
  String get newFood => 'New food';

  @override
  String get noFoodFound => 'No food found.';

  @override
  String get oneServing => '1 serving';

  @override
  String get gramsAbbr => 'g';

  @override
  String todayDash(Object date) {
    return 'Today — $date';
  }

  @override
  String get reduce50g => 'Reduce by 50 g';

  @override
  String get increase50g => 'Increase by 50 g';

  @override
  String get remove => 'Remove';

  @override
  String mealAdded(Object type) {
    return 'Meal added ($type).';
  }

  @override
  String mealModified(Object type) {
    return 'Meal updated ($type).';
  }

  @override
  String get mealDeleted => 'Meal deleted.';

  @override
  String get deleteMealQuestion => 'Delete this meal?';

  @override
  String get deleteMealButton => 'Delete meal';

  @override
  String get newFoodTitle => 'New food';

  @override
  String get nameFrField => 'Name (French)';

  @override
  String get nameEnField => 'Name (English)';

  @override
  String get nameAtLeastOne => 'Enter at least one of the two names.';

  @override
  String get nameField => 'Name';

  @override
  String get invalidFoodValues => 'Enter a name and valid values.';

  @override
  String get editFoodTitle => 'Edit food';

  @override
  String get deleteFoodQuestion => 'Delete this food?';

  @override
  String get foodModified => 'Food modified.';

  @override
  String get foodDeleted => 'Food deleted.';

  @override
  String get sectionFavorites => 'Favorites';

  @override
  String get sectionRecents => 'Recent';

  @override
  String get sectionBase => 'Basics';

  @override
  String get noRecentFoods => 'No recent foods.';

  @override
  String get goalsHint => 'In grams for the macronutrients.';

  @override
  String get goalsSaved => 'Daily goals saved.';

  @override
  String get photosOfDay => 'Photos of the day';

  @override
  String get photoShortLabel => 'Photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String allPhotosCount(int count) {
    return 'All photos ($count)';
  }

  @override
  String get foodPhotosTitle => 'Food photos';

  @override
  String get photosMenuTooltip => 'Photos menu';

  @override
  String get noPhotoForDay => 'No photos for this day';

  @override
  String get noPhotoForDayHint => 'Tap the camera or the ⋯ menu';

  @override
  String get noPhotosYet => 'No photos yet.';

  @override
  String photosGroupedByDaySummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Grouped by day only · $count photos total',
      one: 'Grouped by day only · 1 photo total',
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
    return 'Photo added to $date.';
  }

  @override
  String get photoDeleted => 'Photo deleted.';

  @override
  String get deletePhotoQuestion => 'Delete this photo?';

  @override
  String get deletePhotoButton => 'Delete';

  @override
  String photoStoredForDay(String date) {
    return 'Stored in day $date';
  }

  @override
  String get photoFileMissing => 'Image file not found';

  @override
  String get photoError => 'Could not add the photo.';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get sleepTitle => 'Sleep';

  @override
  String get newNight => 'New night';

  @override
  String get now => 'Now';

  @override
  String noEntryYear(Object year) {
    return 'No entries in $year. Tap a day to add one.';
  }

  @override
  String get avgSleep7d => 'Sleep duration';

  @override
  String get avgBedtime7d => 'Bedtime';

  @override
  String get avgFallAsleep7d => 'Time to fall asleep';

  @override
  String get avgFeeling7d => 'Feeling';

  @override
  String get minutesUnit => 'min';

  @override
  String nightOf(Object date) {
    return 'Night of $date';
  }

  @override
  String get bedtimeField => 'Bedtime';

  @override
  String get fallAsleepField => 'Fall asleep';

  @override
  String get wakeTimeField => 'Wake up';

  @override
  String get wakeFeeling => 'Wake-up feeling';

  @override
  String sleepSaved(Object date) {
    return 'Sleep of $date saved.';
  }

  @override
  String sleepEntryDeleted(Object date) {
    return 'Entry of $date deleted.';
  }

  @override
  String get deleteSleepEntry => 'Delete entry';

  @override
  String get sleepScheduleTitle => 'Sleep schedule';

  @override
  String get weightTitle => 'Weight';

  @override
  String get periodLabel => 'Period';

  @override
  String get evolutionPeriod => 'Change (period)';

  @override
  String get startWeight => 'Start weight';

  @override
  String get gapToGoal => 'Distance to goal';

  @override
  String get goalReached => 'Goal reached';

  @override
  String goalRemaining(Object kg) {
    return '$kg kg to go';
  }

  @override
  String goalOvershot(Object kg) {
    return 'Overshot by $kg kg';
  }

  @override
  String get currentWeight => 'Current weight';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get manageWeighIns => 'Manage weigh-ins';

  @override
  String goalSummary(Object percent, Object remaining, Object weight) {
    return '$percent % · $weight · $remaining';
  }

  @override
  String get addWeightGoalTitle => 'Add a weight goal';

  @override
  String get editWeightGoalTitle => 'Edit weight goal';

  @override
  String get usePlusForWeighIn =>
      'Use the “+” button to add a weigh-in.\nThe trend will appear here.';

  @override
  String get weightField => 'Weight (kg)';

  @override
  String get goalWeightField => 'Target weight (kg)';

  @override
  String get startWeightField => 'Start weight (kg)';

  @override
  String startDateLabel(Object date) {
    return 'Start date: $date';
  }

  @override
  String weighInDateLabel(Object date) {
    return 'Weigh-in date: $date';
  }

  @override
  String get validWeightError => 'Enter a valid weight (in kg).';

  @override
  String weighInSaved(Object date) {
    return 'Weigh-in for $date saved.';
  }

  @override
  String weighInDeleted(Object date) {
    return 'Weigh-in for $date deleted.';
  }

  @override
  String get deleteWeighIn => 'Delete weigh-in';

  @override
  String get weightGoalSaved => 'Weight goal saved.';

  @override
  String get weightGoalDeleted => 'Weight goal deleted.';

  @override
  String get validGoalError => 'Enter a goal and starting weight (in kg).';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get myWeighIns => 'My weigh-ins';

  @override
  String get deleteThisWeighIn => 'Delete this weigh-in?';

  @override
  String weightEntryInfo(Object date, Object weight) {
    return 'Weigh-in for $date: $weight kg.';
  }

  @override
  String deleteEntriesQuestion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weigh-ins',
      one: '1 weigh-in',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get irreversible => 'This action cannot be undone.';

  @override
  String get addWeighIn => 'Add a weigh-in';

  @override
  String get manageMultiple => 'Manage multiple weigh-ins';

  @override
  String get deleteAll => 'Delete all';

  @override
  String deleteSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weigh-ins',
      one: '1 weigh-in',
    );
    return 'Delete $_temp0';
  }

  @override
  String entriesDeleted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weigh-ins deleted.',
      one: '1 weigh-in deleted.',
    );
    return '$_temp0';
  }

  @override
  String get options => 'Options';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get selectMultiple => 'Select multiple';

  @override
  String get noWeighInsYet => 'No weigh-ins recorded.\nUse “+” to add one.';

  @override
  String get newWeighIn => 'New weigh-in';

  @override
  String get editWeighIn => 'Edit weigh-in';

  @override
  String get backupInvalidApp => 'Invalid backup file (missing “app” key).';

  @override
  String backupInvalidKey(Object key) {
    return 'Invalid structure: “$key” missing or incorrect.';
  }

  @override
  String kcal(Object value) {
    return '$value kcal';
  }
}
