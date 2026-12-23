import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/venue.dart';
import '../theme.dart';
import '../viewmodels/map_navigation_viewmodel.dart';

class CampusMapCanvas extends StatelessWidget {
  final List<Venue> venues;
  final Venue? selectedVenue;
  final List<RoutePoint> routePoints;
  final bool showPins;
  final bool showRoute;
  final bool showLabels;
  final bool compact;
  final ValueChanged<Venue>? onVenueTap;

  const CampusMapCanvas({
    super.key,
    this.venues = const [],
    this.selectedVenue,
    this.routePoints = const [],
    this.showPins = true,
    this.showRoute = true,
    this.showLabels = true,
    this.compact = false,
    this.onVenueTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final originPx = Offset(
          MapNavigationViewModel.originMapPoint.x * w,
          MapNavigationViewModel.originMapPoint.y * h,
        );

        final scaledRoute = routePoints
            .map((p) => Offset(p.x * w, p.y * h))
            .toList(growable: false);

        Offset? badgeCenter;
        if (scaledRoute.length >= 2) {
          final mid = scaledRoute.length ~/ 2;
          badgeCenter = scaledRoute[mid];
        }

        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DavutpasaMapPainter(
                    routePoints: showRoute ? scaledRoute : const [],
                    compact: compact,
                  ),
                ),
              ),
              if (showLabels && !compact) ...[
                _mapLabel(w * 0.62, h * 0.14, 'Atatürk Cd.'),
                _mapLabel(w * 0.08, h * 0.41, 'GSB Fatih Sultan\nMehmet Yurdu'),
                _mapLabel(w * 0.34, h * 0.87, 'YTÜ Elektrik Elektronik\nFakültesi'),
                _mapLabel(
                  (originPx.dx - 110).clamp(6.0, w - 116.0),
                  (originPx.dy + 12).clamp(6.0, h - 24.0),
                  'Fakülte B Kapısı',
                  bold: true,
                ),
              ],
              if (showRoute && !compact)
                Positioned(
                  left: originPx.dx - 9,
                  top: originPx.dy - 9,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: FoodRouteColors.routeBadge,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: FoodRouteColors.pressedShadow,
                    ),
                  ),
                ),
              if (showPins && !compact)
                for (final venue in venues)
                  _buildVenuePin(
                    venue: venue,
                    left: venue.mapX * w,
                    top: venue.mapY * h,
                    isSelected: selectedVenue?.id == venue.id,
                  ),
              if (showRoute &&
                  selectedVenue != null &&
                  badgeCenter != null &&
                  !compact)
                Positioned(
                  left: (badgeCenter.dx - 44).clamp(8.0, w - 96.0),
                  top: (badgeCenter.dy - 24).clamp(8.0, h - 54.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: FoodRouteColors.routeBadge,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: FoodRouteColors.pressedShadow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.directions_walk,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${selectedVenue!.walkMinutes} dk.',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.05,
                              ),
                            ),
                            Text(
                              '${selectedVenue!.distanceMeters} m',
                              style: const TextStyle(
                                color: Color(0xFFE0E7FF),
                                fontSize: 10,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVenuePin({
    required Venue venue,
    required double left,
    required double top,
    required bool isSelected,
  }) {
    final pinColor = FoodRouteColors.ratingColor(venue.ratingBand);
    final size = isSelected ? 34.0 : 22.0;

    return Positioned(
      left: left - size / 2,
      top: top - size / 2,
      child: GestureDetector(
        onTap: onVenueTap == null ? null : () => onVenueTap!(venue),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: pinColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: FoodRouteColors.pressedShadow,
              ),
              child: Icon(
                isSelected ? Icons.star : Icons.restaurant,
                color: Colors.white,
                size: isSelected ? 19 : 11,
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.94),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: FoodRouteColors.pressedShadow,
                ),
                child: Text(
                  venue.name,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: FoodRouteColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _mapLabel(
    double left,
    double top,
    String text, {
    bool bold = false,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: bold
                ? FoodRouteColors.textPrimary
                : const Color(0xFF5D6670),
            shadows: const [
              Shadow(color: Colors.white, blurRadius: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _DavutpasaMapPainter extends CustomPainter {
  final List<Offset> routePoints;
  final bool compact;

  const _DavutpasaMapPainter({
    required this.routePoints,
    required this.compact,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Taban alan
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = FoodRouteColors.mapLand,
    );

    // Park ve kampüs yeşil alanları
    final parkPaint = Paint()..color = FoodRouteColors.mapPark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.50, h * 0.25, w * 0.16, h * 0.22),
        const Radius.circular(10),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.62, w * 0.18, h * 0.20),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    // Bina blokları
    final blockPaint = Paint()..color = FoodRouteColors.mapBlock;
    final blocks = [
      Rect.fromLTWH(w * 0.08, h * 0.10, w * 0.18, h * 0.14),
      Rect.fromLTWH(w * 0.34, h * 0.08, w * 0.20, h * 0.12),
      Rect.fromLTWH(w * 0.72, h * 0.16, w * 0.20, h * 0.18),
      Rect.fromLTWH(w * 0.10, h * 0.34, w * 0.22, h * 0.18),
      Rect.fromLTWH(w * 0.36, h * 0.56, w * 0.20, h * 0.16),
      Rect.fromLTWH(w * 0.72, h * 0.44, w * 0.18, h * 0.22),
      Rect.fromLTWH(w * 0.28, h * 0.78, w * 0.30, h * 0.14),
    ];
    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        blockPaint,
      );
    }

    // Ana ve ara yollar
    final roadBorderPaint = Paint()
      ..color = const Color(0xFFD0D5DA)
      ..strokeWidth = compact ? 7 : 13
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roadPaint = Paint()
      ..color = FoodRouteColors.mapRoad
      ..strokeWidth = compact ? 5 : 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roads = <List<Offset>>[
      [Offset(0, h * 0.22), Offset(w, h * 0.16)],
      [Offset(0, h * 0.54), Offset(w, h * 0.48)],
      [Offset(w * 0.28, 0), Offset(w * 0.18, h)],
      [Offset(w * 0.54, 0), Offset(w * 0.46, h)],
      [Offset(w * 0.80, 0), Offset(w * 0.68, h)],
      [Offset(w * 0.16, h * 0.24), Offset(w * 0.84, h * 0.78)],
      [Offset(0, h * 0.82), Offset(w, h * 0.72)],
    ];

    for (final road in roads) {
      final path = Path()
        ..moveTo(road.first.dx, road.first.dy)
        ..lineTo(road.last.dx, road.last.dy);
      canvas.drawPath(path, roadBorderPaint);
      canvas.drawPath(path, roadPaint);
    }

    // Yürüyüş rotası (PNG tasarımındaki mavi-mor noktalı hat)
    if (routePoints.length >= 2) {
      final linePaint = Paint()
        ..color = const Color.fromRGBO(49, 34, 198, 0.24)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final routePath = Path()
        ..moveTo(routePoints.first.dx, routePoints.first.dy);
      for (int i = 1; i < routePoints.length; i++) {
        routePath.lineTo(routePoints[i].dx, routePoints[i].dy);
      }
      canvas.drawPath(routePath, linePaint);

      final dotPaint = Paint()..color = FoodRouteColors.routeDots;
      final dotBorder = Paint()..color = Colors.white;

      for (int i = 0; i < routePoints.length - 1; i++) {
        final p1 = routePoints[i];
        final p2 = routePoints[i + 1];
        final dx = p2.dx - p1.dx;
        final dy = p2.dy - p1.dy;
        final dist = math.sqrt(dx * dx + dy * dy);
        final steps = (dist / 13).floor().clamp(1, 45);
        for (int s = 0; s <= steps; s++) {
          final t = s / steps;
          final c = Offset(p1.dx + dx * t, p1.dy + dy * t);
          canvas.drawCircle(c, 5.2, dotBorder);
          canvas.drawCircle(c, 3.8, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DavutpasaMapPainter oldDelegate) {
    return oldDelegate.compact != compact ||
        oldDelegate.routePoints.length != routePoints.length ||
        (routePoints.isNotEmpty &&
            oldDelegate.routePoints.isNotEmpty &&
            oldDelegate.routePoints.last != routePoints.last);
  }
}
