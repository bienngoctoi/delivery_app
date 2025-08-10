import 'package:geolocator/geolocator.dart';
import 'package:vietmap_flutter_navigation/vietmap_flutter_navigation.dart';

extension PositionExtension on Position {
  LatLng toLatLng() => LatLng(latitude, longitude);
}
