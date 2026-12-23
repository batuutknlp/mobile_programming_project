import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/venue.dart';
import '../theme.dart';
import '../viewmodels/map_navigation_viewmodel.dart';
import '../viewmodels/venue_search_viewmodel.dart';
import '../widgets/campus_map_canvas.dart';

class RouteScreen extends StatelessWidget {
  final String? venueId;

  const RouteScreen({super.key, this.venueId});

  Venue? _resolveVenue(
    VenueSearchViewModel searchVm,
    MapNavigationViewModel mapVm,
  ) {
    if (venueId != null && venueId!.isNotEmpty) {
      final found = searchVm.findById(venueId!);
      if (found != null) return found;
    }
    if (mapVm.selectedVenue != null) return mapVm.selectedVenue;
    if (searchVm.results.isNotEmpty) return searchVm.results.first;
    if (searchVm.allVenues.isNotEmpty) return searchVm.allVenues.first;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final searchVm = context.watch<VenueSearchViewModel>();
    final mapVm = context.watch<MapNavigationViewModel>();
    final venue = _resolveVenue(searchVm, mapVm);
    final routePoints = venue != null
        ? mapVm.buildWalkingRoute(venue)
        : const <RoutePoint>[];

    return Scaffold(
      backgroundColor: FoodRouteColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CampusMapCanvas(
                    venues: venue != null ? [venue] : searchVm.allVenues,
                    selectedVenue: venue,
                    routePoints: routePoints,
                    showPins: true,
                    showRoute: venue != null,
                    showLabels: true,
                  ),
                ),

                // Sol üst geri butonu (PNG 5)
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(227, 229, 231, 0.94),
                      shape: BoxShape.circle,
                      boxShadow: FoodRouteColors.softShadow,
                    ),
                    child: IconButton(
                      tooltip: 'Geri',
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: FoodRouteColors.textPrimary,
                        size: 22,
                      ),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/map');
                        }
                      },
                    ),
                  ),
                ),

                // Sağ üst GPS toggle (kenar durumu demo için)
                Positioned(
                  right: 14,
                  top: 14,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(227, 229, 231, 0.94),
                      shape: BoxShape.circle,
                      boxShadow: FoodRouteColors.softShadow,
                    ),
                    child: IconButton(
                      tooltip: mapVm.isGpsEnabled
                          ? 'GPS Açık (Kapat)'
                          : 'GPS Kapalı (Aç)',
                      icon: Icon(
                        mapVm.isGpsEnabled
                            ? Icons.gps_fixed_rounded
                            : Icons.gps_off_rounded,
                        color: mapVm.isGpsEnabled
                            ? FoodRouteColors.checkGreen
                            : FoodRouteColors.ratingNotBad,
                        size: 20,
                      ),
                      onPressed: () => mapVm.toggleGps(!mapVm.isGpsEnabled),
                    ),
                  ),
                ),

                // Alt özet kartı
                if (venue != null)
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(227, 229, 231, 0.96),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: FoodRouteColors.softShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: FoodRouteColors.routeBadge,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_walk_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${venue.walkMinutes} dk. • ${venue.distanceMeters} m',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: FoodRouteColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${mapVm.origin.label} → ${venue.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: FoodRouteColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  venue.address,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: FoodRouteColors.textHint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
