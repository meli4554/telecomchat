import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  const DateFormatter._();

  static void init() {
    timeago.setLocaleMessages('pt_BR', timeago.PtBrMessages());
  }

  static String relative(DateTime date) {
    return timeago.format(date, locale: 'pt_BR');
  }

  static String full(DateTime date) {
    return DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR').format(date);
  }

  static String short(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'pt_BR').format(date);
  }

  static String time(DateTime date) {
    return DateFormat('HH:mm', 'pt_BR').format(date);
  }

  static String dateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(date);
  }
}
