/// Mise en forme des libellés, heures, durées, dates et nombres selon la
/// locale courante de l'application (consultée via [currentLocale]).
library;

import '../l10n/app_locale.dart';

const List<String> _frMonths = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

const List<String> _enMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _frMonthShort = [
  'Jan',
  'Fév',
  'Mar',
  'Avr',
  'Mai',
  'Juin',
  'Juil',
  'Août',
  'Sept',
  'Oct',
  'Nov',
  'Déc',
];

const List<String> _enMonthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Libellés étroits (une lettre) des jours pour les calendriers.
const List<String> _frWeekdayNarrow = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
const List<String> _enWeekdayNarrow = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> _frWeekday = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

const List<String> _enWeekday = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

bool get _fr => isLocaleFrench;

/// Noms complets des mois dans la langue active.
List<String> get monthNames => _fr ? _frMonths : _enMonths;

/// Abréviations de mois pour l'en-tête du calendrier annuel.
List<String> get monthShortNames => _fr ? _frMonthShort : _enMonthShort;

/// Libellés étroits (une lettre) des jours de la semaine.
List<String> get weekdayNarrow => _fr ? _frWeekdayNarrow : _enWeekdayNarrow;

/// Noms complets des jours de la semaine.
List<String> get weekdayNames => _fr ? _frWeekday : _enWeekday;

/// `23:05` à partir de minutes depuis minuit (identique dans les deux langues).
String formatTime(int minutes) {
  final h = (minutes ~/ 60).toString().padLeft(2, '0');
  final m = (minutes % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// Durée en heures/minutes : `7 h 32` (fr) ou `7h 32` (en).
String formatDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = (minutes % 60).toString().padLeft(2, '0');
  return _fr ? '$h h $m' : '${h}h $m';
}

/// Date courte `15/09/2026` (format numérique identique dans les deux langues).
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// `septembre 2026` ou `September 2026`.
String formatMonthYear(DateTime month) =>
    '${monthNames[month.month - 1]} ${month.year}';

/// Date longue : `mercredi 16 septembre` / `Wednesday 16 September`.
String formatDateLong(DateTime d) =>
    '${weekdayNames[d.weekday - 1]} ${d.day} ${monthNames[d.month - 1]}';

/// Date courte sans année `16/09` (ordre identique dans les deux langues,
/// comme [formatDate]).
String formatDayMonth(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

/// Nombre avec une décimale : `72,4` (fr) ou `72.4` (en).
String formatNumber(double v) {
  final text = v.toStringAsFixed(1);
  return _fr ? text.replaceAll('.', ',') : text;
}

/// Nombre signé avec une décimale : `+0,3` (fr) ou `-0.3` (en).
String formatSigned(double v) => v > 0 ? '+${formatNumber(v)}' : formatNumber(v);

/// Minuscules sans diacritiques : "Epinards" et "creme fraiche" deviennent
/// "epinards" et "creme fraiche", pour que la recherche des aliments ignore
/// les accents.
String foldDiacritics(String input) {
  const accents = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
  const plain = 'aaaaaaceeeeiiiinooooouuuuyy';
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final ch in lower.split('')) {
    final i = accents.indexOf(ch);
    buffer.write(i >= 0 ? plain[i] : ch);
  }
  return buffer.toString();
}

double averageOf(Iterable<num> values) {
  var sum = 0.0;
  var count = 0;
  for (final v in values) {
    sum += v;
    count++;
  }
  return count == 0 ? 0 : sum / count;
}