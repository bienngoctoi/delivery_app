import 'package:delivery_app/data/helper/coordinates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses valid coordinates including the equator and boundaries', () {
    expect(parseCoordinates(' 0 ', '0'), (latitude: 0.0, longitude: 0.0));
    expect(parseCoordinates('-90', '180'), (latitude: -90.0, longitude: 180.0));
    expect(parseCoordinates('10.5', '-123.2'), (latitude: 10.5, longitude: -123.2));
  });

  test('rejects incomplete, nonfinite, and out-of-range coordinate pairs', () {
    for (final input in [null, '', 'bad', 'NaN', 'Infinity', '-Infinity', '181']) {
      expect(parseCoordinates(input, '100'), isNull);
      expect(parseCoordinates('10', input), isNull);
    }
    expect(parseCoordinates('-90.1', '105'), isNull);
    expect(parseCoordinates('10', '-180.1'), isNull);
  });
}
