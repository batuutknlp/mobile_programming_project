import 'package:flutter/foundation.dart';

import '../models/venue.dart';
import '../services/location_manager.dart';

class RoutePoint {
  final double x; // 0.0 - 1.0 harita ici yatay oran
  final double y; // 0.0 - 1.0 harita ici dikey oran

  const RoutePoint(this.x, this.y);
}

class MapNavigationViewModel extends ChangeNotifier {
  /// PNG tasarimindaki sag-alt "Fakülte B Kapısı" baslangic noktasi.
  static const RoutePoint originMapPoint = RoutePoint(0.76, 0.72);

  final LocationManager _locationManager;

  GeoPoint _origin = LocationManager.campusDefault;
  bool _isLocating = false;
  bool _showGpsWarning = false;
  Venue? _selectedVenue;

  MapNavigationViewModel({LocationManager? locationManager})
      : _locationManager = locationManager ?? LocationManager();

  GeoPoint get origin => _origin;
  bool get isGpsEnabled => _locationManager.isGpsEnabled;
  bool get isLocating => _isLocating;
  bool get showGpsWarning => _showGpsWarning;
  Venue? get selectedVenue => _selectedVenue;

  Future<void> refreshOrigin() async {
    _isLocating = true;
    notifyListeners();

    final point = await _locationManager.getCurrentOrigin();
    _origin = point;
    _showGpsWarning = !_locationManager.isGpsEnabled;
    _isLocating = false;
    notifyListeners();
  }

  Future<void> toggleGps(bool enabled) async {
    _locationManager.setGpsEnabled(enabled);
    await refreshOrigin();
  }

  void dismissGpsWarning() {
    if (!_showGpsWarning) return;
    _showGpsWarning = false;
    notifyListeners();
  }

  void selectVenue(Venue? venue) {
    _selectedVenue = venue;
    notifyListeners();
  }

  void selectVenueOrDefault(List<Venue> candidates, String? preferredId) {
    if (candidates.isEmpty) {
      _selectedVenue = null;
      notifyListeners();
      return;
    }
    if (preferredId != null && preferredId.isNotEmpty) {
      for (final v in candidates) {
        if (v.id == preferredId) {
          _selectedVenue = v;
          notifyListeners();
          return;
        }
      }
    }
    if (_selectedVenue != null) {
      for (final v in candidates) {
        if (v.id == _selectedVenue!.id) {
          _selectedVenue = v;
          notifyListeners();
          return;
        }
      }
    }
    _selectedVenue = candidates.first;
    notifyListeners();
  }

  /// Baslangic noktasindan secili mekana gercekci yuruyus rotasi uretir.
  List<RoutePoint> buildWalkingRoute(Venue venue) {
    final end = RoutePoint(venue.mapX, venue.mapY);
    final midX1 = originMapPoint.x + (end.x - originMapPoint.x) * 0.28;
    final midY1 = originMapPoint.y + (end.y - originMapPoint.y) * 0.20;
    final midX2 = originMapPoint.x + (end.x - originMapPoint.x) * 0.56;
    final midY2 = originMapPoint.y + (end.y - originMapPoint.y) * 0.52;
    final midX3 = originMapPoint.x + (end.x - originMapPoint.x) * 0.78;
    final midY3 = originMapPoint.y + (end.y - originMapPoint.y) * 0.72;

    return [
      originMapPoint,
      RoutePoint(midX1 + 0.03, midY1),
      RoutePoint(midX2 - 0.02, midY2),
      RoutePoint(midX3 + 0.015, midY3),
      end,
    ];
  }
}
