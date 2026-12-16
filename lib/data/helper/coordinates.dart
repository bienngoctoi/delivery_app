({double latitude, double longitude})? parseCoordinates(
  String? latitude,
  String? longitude,
) {
  final lat = double.tryParse(latitude ?? '');
  final lng = double.tryParse(longitude ?? '');
  if (lat == null || !lat.isFinite || lat.abs() > 90 ||
      lng == null || !lng.isFinite || lng.abs() > 180) {
    return null;
  }
  return (latitude: lat, longitude: lng);
}
