import 'package:flutter/services.dart';
import 'package:intl/intl.dart';


String formatDate(DateTime date) {
  return '${monthAbbr(date.month)} ${date.day}, ${date.year}';
}

String monthAbbr(int month) {
  const months = [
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
  return months[month - 1];
}

extension CurrencyExtension on num {
  String toCurrency() {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(this);
  }

  String toCurrencyWithoutSymbol() {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '',
      decimalDigits: 0,
    );
    return formatter.format(this);
  }
}

// add extension or with parameter optional

extension StringExtension on String? {
  String get orEmpty => this ?? '';

  String or(String defaultValue) => this ?? defaultValue;

  int get toColor => int.parse(orEmpty);
}

String formatDateTime(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);

  final timeFormat = DateFormat('h:mm a'); // e.g., 2:45 PM

  if (dateOnly == today) {
    return 'Today, ${formatDate(dateTime)}';
  } else if (dateOnly == today.subtract(const Duration(days: 1))) {
    return 'Yesterday, ${formatDate(dateTime)}';
  } else {
    // For other dates, show a full date format, e.g., "Apr 1, 2026, 2:45 PM"
    return DateFormat('MMM d, yyyy, h:mm a').format(dateTime);
  }
}

String formatTime(DateTime dateTime) {
  final timeFormat = DateFormat('h:mm a'); // e.g., 2:45 PM
  return timeFormat.format(dateTime);
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remove all non-digit characters
    final cleanText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (cleanText.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final number = int.parse(cleanText);
    final formatted = NumberFormat.currency(
      locale: 'id',
      decimalDigits: 0,
      symbol: '',
    ).format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
