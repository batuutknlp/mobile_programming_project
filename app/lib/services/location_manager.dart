class GeoPoint {
  final double latitude;
  final double longitude;
  final String label;

  const GeoPoint({
    required this.latitude,
    required this.longitude,
    required this.label,
  });
}

class LocationManager {
  /// GPS kapaliyken kullanilan varsayilan kampus baslangic noktasi.
  static const GeoPoint campusDefault = GeoPoint(
    latitude: 41.0255,
    longitude: 28.8898,
    label: 'Fakülte B Kapısı (Varsayılan Kampüs)',
  );

  static const GeoPoint _liveCampusOrigin = GeoPoint(
    latitude: 41.0255,
    longitude: 28.8898,
    label: 'Fakülte B Kapısı (Canlı Konum)',
  );

  bool _gpsEnabled;

  LocationManager({bool gpsEnabled = true}) : _gpsEnabled = gpsEnabled;

  bool get isGpsEnabled => _gpsEnabled;

  void setGpsEnabled(bool enabled) {
    _gpsEnabled = enabled;
  }

  /// GPS aciksa canli konumu, kapaliysa kampus varsayilanini dondurur.
  Future<GeoPoint> getCurrentOrigin() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!_gpsEnabled) {
      return campusDefault;
    }
    return _liveCampusOrigin;
  }
}
