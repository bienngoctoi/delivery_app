/// Preserve the precision of quoted values when the API mixes strings and numbers.
String? numberAsText(Object? value) => switch (value) {
      null => null,
      String text => text,
      num number => number.toString(),
      _ => throw const FormatException('Expected a number or numeric string'),
    };
