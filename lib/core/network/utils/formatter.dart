import 'package:intl/intl.dart';

import '../../core.dart';

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
        text: newValue.text.toUpperCase(), selection: newValue.selection);
  }
}

class NumberInputFormatter extends TextInputFormatter {
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) {
      print(true);
      return newValue;
    }

    double value = double.parse(newValue.text.replaceAll('.', ''));

    final formatter = NumberFormat.decimalPattern('vi_VI');

    String newText = formatter.format(value);

    return newValue.copyWith(
        text: newText,
        selection: new TextSelection.collapsed(offset: newText.length));
  }
}

extension DateTimeFormatter on String {
  String toFormattedDateTime() {
    try {
      final DateTime parsedDate = DateTime.parse(this);

      final String formattedDate =
          "${parsedDate.day.toString().padLeft(2, '0')}/"
          "${parsedDate.month.toString().padLeft(2, '0')}/"
          "${parsedDate.year} "
          "${parsedDate.hour.toString().padLeft(2, '0')}:"
          "${parsedDate.minute.toString().padLeft(2, '0')}";

      return formattedDate;
    } catch (e) {
      return this;
    }
  }
}

extension StringCasingExtension on String? {
  String capitalizeFirst() {
    if (this == null || this!.isEmpty) return "-";
    return this![0].toUpperCase() + this!.substring(1);
  }

  String capitalizeEachWord() {
    if (this == null || this!.isEmpty) return "-";
    return this!
        .split(' ')
        .map((word) =>
            word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}

extension ISOToDeviceTime on String {
  String toDeviceDateTimeFormat() {
    try {
      DateTime utcDateTime = DateTime.parse(this).toUtc();

      DateTime localDateTime = utcDateTime.toLocal();

      return DateFormat('dd/MM/yyyy - HH:mm').format(localDateTime);
    } catch (e) {
      return "Invalid date";
    }
  }

  String toDeviceDateFormat() {
    try {
      DateTime utcDateTime = DateTime.parse(this).toUtc();

      DateTime localDateTime = utcDateTime.toLocal();

      return DateFormat('dd/MM/yyyy').format(localDateTime);
    } catch (e) {
      return "Invalid date";
    }
  }
}

extension TimeFormat on String {
  String toDeviceTimeFormat() {
    try {
      DateTime dateTime = DateFormat("HH:mm:ss").parse(this);

      return DateFormat("HH:mm").format(dateTime);
    } catch (e) {
      return "Invalid time";
    }
  }
}
