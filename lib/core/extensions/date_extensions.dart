import 'package:intl/intl.dart';

extension DateExtensions on DateTime {
  String get formattedDate => DateFormat('MMM d, yyyy').format(this);
  String get formattedShortDate => DateFormat('MMM d').format(this);
  String get formattedTime => DateFormat('h:mm a').format(this);
  String get dayName => DateFormat('EEEE').format(this);
  String get shortDayName => DateFormat('EEE').format(this);
  String get monthYear => DateFormat('MMMM yyyy').format(this);

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  String get relativeLabel {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    final diff = DateTime.now().difference(this).inDays;
    if (diff < 7) return '$diff days ago';
    return formattedDate;
  }
}
