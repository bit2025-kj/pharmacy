import 'package:intl/intl.dart';

class AppUtils {
  static String formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return '${formatter.format(amount)} FCFA';
  }

  static String formatDate(String? isoDate) {
    if (isoDate == null) return '-';
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
    } catch (_) {
      return isoDate;
    }
  }

  static String formatDateTime(String? isoDate) {
    if (isoDate == null) return '-';
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(date);
    } catch (_) {
      return isoDate;
    }
  }

  static String formatDateTimeFromDate(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(date);
  }

  static num parseAmount(String value) {
    return num.tryParse(value.replaceAll(' ', '').replaceAll(',', '.')) ?? 0;
  }

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}
