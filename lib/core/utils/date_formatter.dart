import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  /// e.g. "10 avril 2026 à 18:30"
  static String full(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      return DateFormat("d MMMM yyyy 'à' HH:mm", 'fr').format(dt);
    } catch (_) {
      return isoString;
    }
  }

  /// e.g. "10/04/2026"
  static String short(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (_) {
      return isoString;
    }
  }

  /// e.g. "il y a 2 jours"
  static String relative(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'à l\'instant';
      if (diff.inHours < 1) return 'il y a ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'il y a ${diff.inHours}h';
      if (diff.inDays == 1) return 'hier';
      if (diff.inDays < 7) return 'il y a ${diff.inDays} jours';
      return short(isoString);
    } catch (_) {
      return isoString;
    }
  }

  /// Format for tracker: "Lundi 7 avril"
  static String dayLabel(DateTime dt) {
    return DateFormat("EEEE d MMMM", 'fr').format(dt);
  }

  /// Format for database/API: "2026-04-10"
  static String ymd(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  /// Format for chat bubbles: "18:30"
  static String hm(DateTime dt) {
    return DateFormat('HH:mm').format(dt);
  }

  /// Format as "10/04" for charts
  static String dayMonth(DateTime dt) {
    return DateFormat('dd/MM').format(dt);
  }

  /// Parse from "2026-04-10"
  static DateTime parseYmd(String ymd) {
    return DateFormat('yyyy-MM-dd').parse(ymd);
  }

  /// e.g. "Bonjour" / "Bonsoir" based on time
  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bonjour';
    if (h < 18) return 'Bonsoir';
    return 'Bonne soirée';
  }
}
