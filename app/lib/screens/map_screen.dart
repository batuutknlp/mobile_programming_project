import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/venue.dart';
import '../theme.dart';
import '../viewmodels/filter_viewmodel.dart';
import '../viewmodels/map_navigation_viewmodel.dart';
import '../viewmodels/venue_search_viewmodel.dart';
import '../widgets/campus_map_canvas.dart';

class MapScreen extends StatefulWidget {
  final String? initialVenueId;

  const MapScreen({super.key, this.initialVenueId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final TextEditingController _searchController;
  bool _showLegend = false;

  @override
  void initState() {
    super.initState();
    final filterVm = context.read<FilterViewModel>();
    _searchController = TextEditingController(text: filterVm.applied.query);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final searchVm = context.read<VenueSearchViewModel>();
      final mapVm = context.read<MapNavigationViewModel>();
      if (!searchVm.initialized) {
        await searchVm.initialize();
      }
      if (!mounted) return;
      final candidates =
          searchVm.results.isNotEmpty ? searchVm.results : searchVm.allVenues;
      mapVm.selectVenueOrDefault(candidates, widget.initialVenueId);
    });
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialVenueId != oldWidget.initialVenueId &&
        widget.initialVenueId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final searchVm = context.read<VenueSearchViewModel>();
        final candidates =
            searchVm.results.isNotEmpty ? searchVm.results : searchVm.allVenues;
        context
            .read<MapNavigationViewModel>()
            .selectVenueOrDefault(candidates, widget.initialVenueId);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _submitSearch([String? overrideQuery]) async {
    final text = (overrideQuery ?? _searchController.text).trim();
    _searchController.text = text;
    FocusScope.of(context).unfocus();

    final params = context.read<FilterViewModel>().applyQuickQuery(text);
    final searchVm = context.read<VenueSearchViewModel>();
    await searchVm.search(params);
    if (!mounted) return;
    context.read<MapNavigationViewModel>().selectVenueOrDefault(
          searchVm.results,
          null,
        );
  }

  Future<void> _resetFilters() async {
    final defaults = context.read<FilterViewModel>().resetAll();
    _searchController.clear();
    final searchVm = context.read<VenueSearchViewModel>();
    await searchVm.search(defaults);
    if (!mounted) return;
    context.read<MapNavigationViewModel>().selectVenueOrDefault(
          searchVm.results,
          'makarina',
        );
  }

  Venue? _resolveActiveVenue(
    VenueSearchViewModel searchVm,
    MapNavigationViewModel mapVm,
  ) {
    final list = searchVm.results;
    if (list.isEmpty) return null;
    final selected = mapVm.selectedVenue;
    if (selected != null) {
      for (final v in list) {
        if (v.id == selected.id) return v;
      }
    }
    return list.first;
  }

  @override
  Widget build(BuildContext context) {
    final filterVm = context.watch<FilterViewModel>();
    final searchVm = context.watch<VenueSearchViewModel>();
    final mapVm = context.watch<MapNavigationViewModel>();

    final results = searchVm.results;
    final activeVenue = _resolveActiveVenue(searchVm, mapVm);
    final routePoints =
        activeVenue != null ? mapVm.buildWalkingRoute(activeVenue) : const <RoutePoint>[];

    return Scaffold(
      backgroundColor: FoodRouteColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                // Üst Harita Alanı + Floating Arama Çubuğu
                Expanded(
                  flex: 5,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: activeVenue == null
                              ? null
                              : () {
                                  searchVm.markVisited(activeVenue.id);
                                  context.push('/route?venueId=${activeVenue.id}');
                                },
                          child: CampusMapCanvas(
                            venues: results.isNotEmpty
                                ? results
                                : searchVm.allVenues,
                            selectedVenue: activeVenue,
                            routePoints: routePoints,
                            showPins: true,
                            showRoute: activeVenue != null,
                            showLabels: true,
                            onVenueTap: (venue) {
                              searchVm.markVisited(venue.id);
                              mapVm.selectVenue(venue);
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        top: 10,
                        child: _buildFloatingSearchBar(
                          filterCount: filterVm.activeFilterCount,
                          gpsEnabled: mapVm.isGpsEnabled,
                          onToggleGps: () => mapVm.toggleGps(!mapVm.isGpsEnabled),
                        ),
                      ),
                      if (mapVm.showGpsWarning)
                        Positioned(
                          left: 12,
                          right: 12,
                          top: 66,
                          child: _buildBanner(
                            icon: Icons.location_off_rounded,
                            color: const Color(0xFFFFF4D6),
                            borderColor: FoodRouteColors.ratingNotBad,
                            text:
                                'Konum kapalı. Arama varsayılan olarak Fakülte B Kapısı kampüs koordinatlarından yapılıyor.',
                            onDismiss: mapVm.dismissGpsWarning,
                          ),
                        )
                      else if (searchVm.noticeMessage != null)
                        Positioned(
                          left: 12,
                          right: 12,
                          top: 66,
                          child: _buildBanner(
                            icon: Icons.cloud_off_rounded,
                            color: FoodRouteColors.cardSurface,
                            borderColor: FoodRouteColors.divider,
                            text: searchVm.noticeMessage!,
                          ),
                        ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (_showLegend) ...[
                              _buildRatingLegendCard(),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildMapMiniButton(
                                  icon: Icons.palette_outlined,
                                  tooltip: 'Puan Renkleri',
                                  onTap: () {
                                    setState(() {
                                      _showLegend = !_showLegend;
                                    });
                                  },
                                ),
                                if (activeVenue != null) ...[
                                  const SizedBox(width: 8),
                                  _buildMapMiniButton(
                                    icon: Icons.open_in_full_rounded,
                                    tooltip: 'Tam Ekran Rota',
                                    onTap: () {
                                      searchVm.markVisited(activeVenue.id);
                                      context.push(
                                        '/route?venueId=${activeVenue.id}',
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Alt Kısım: Makarina / Seçili Mekan Önizleme Kartı
                Expanded(
                  flex: 6,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: FoodRouteColors.cardSurface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                      boxShadow: FoodRouteColors.softShadow,
                    ),
                    child: searchVm.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: FoodRouteColors.accent,
                            ),
                          )
                        : activeVenue == null
                            ? _buildEmptyState()
                            : _buildVenueCard(
                                venue: activeVenue,
                                results: results,
                                searchVm: searchVm,
                                mapVm: mapVm,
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

  Widget _buildFloatingSearchBar({
    required int filterCount,
    required bool gpsEnabled,
    required VoidCallback onToggleGps,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(227, 229, 231, 0.94),
        borderRadius: BorderRadius.circular(24),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Ana Sayfa',
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: FoodRouteColors.textPrimary,
              size: 21,
            ),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              style: const TextStyle(
                color: FoodRouteColors.textPrimary,
                fontSize: 14,
              ),
              decoration: const InputDecoration(
                hintText: 'Search',
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          IconButton(
            tooltip: gpsEnabled ? 'GPS Açık (Kapat)' : 'GPS Kapalı (Aç)',
            icon: Icon(
              gpsEnabled ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
              color: gpsEnabled
                  ? FoodRouteColors.checkGreen
                  : FoodRouteColors.ratingNotBad,
              size: 20,
            ),
            onPressed: onToggleGps,
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Filtrele',
                icon: const Icon(
                  Icons.tune_rounded,
                  color: FoodRouteColors.textPrimary,
                  size: 21,
                ),
                onPressed: () => context.push('/filter'),
              ),
              if (filterCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: const BoxDecoration(
                      color: FoodRouteColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$filterCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBanner({
    required IconData icon,
    required Color color,
    required Color borderColor,
    required String text,
    VoidCallback? onDismiss,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: FoodRouteColors.pressedShadow,
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: FoodRouteColors.textPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: FoodRouteColors.textPrimary,
              ),
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: FoodRouteColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapMiniButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(227, 229, 231, 0.95),
        shape: BoxShape.circle,
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        icon: Icon(icon, size: 19, color: FoodRouteColors.textPrimary),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildRatingLegendCard() {
    Widget row(Color color, String label) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: FoodRouteColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: FoodRouteColors.pressedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(FoodRouteColors.ratingBest, '4.0 – 5.0  En iyi'),
          row(FoodRouteColors.ratingGood, '3.0 – <4.0  İyi'),
          row(FoodRouteColors.ratingNotBad, '2.0 – <3.0  Orta'),
          row(FoodRouteColors.ratingWorst, '1.0 – <2.0  Düşük'),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 48,
            color: FoodRouteColors.textSecondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Sonuç bulunamadı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: FoodRouteColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Seçtiğiniz filtrelere uyan bir mekan yok. Kriterleri esnetip tekrar deneyebilirsiniz.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: FoodRouteColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _resetFilters,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Filtreleri Sıfırla'),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueCard({
    required Venue venue,
    required List<Venue> results,
    required VenueSearchViewModel searchVm,
    required MapNavigationViewModel mapVm,
  }) {
    final isFav = searchVm.isFavorite(venue.id);
    final bandColor = FoodRouteColors.ratingColor(venue.ratingBand);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: FoodRouteColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Üst Bilgi Satırı: Görsel kutusu + İsim/Puan + Büyük yıldız butonu
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF4A3728),
                      bandColor,
                    ],
                  ),
                  boxShadow: FoodRouteColors.pressedShadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.restaurant_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      venue.priceLevel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: FoodRouteColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${venue.subtitle} • ${FoodRouteLabels.cuisineLabel(venue.cuisineType)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: FoodRouteColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ..._buildStars(venue.rating),
                        const SizedBox(width: 6),
                        Text(
                          '${venue.rating.toStringAsFixed(1)} (${venue.reviewCount})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: FoodRouteColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${venue.distanceMeters} m / Yürüyerek ${venue.walkMinutes} dk.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: FoodRouteColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => searchVm.toggleFavorite(venue.id),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: bandColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isFav ? Colors.white : const Color.fromRGBO(255, 255, 255, 0.5),
                      width: 2.5,
                    ),
                    boxShadow: FoodRouteColors.softShadow,
                  ),
                  child: Icon(
                    isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),

          // Diğer sonuçlar arasında hızlı geçiş çubuğu
          if (results.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final item = results[index];
                  final selected = item.id == venue.id;
                  return ChoiceChip(
                    label: Text(
                      '${item.name} (${item.rating.toStringAsFixed(1)})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : FoodRouteColors.textPrimary,
                      ),
                    ),
                    selected: selected,
                    selectedColor: FoodRouteColors.accent,
                    backgroundColor: FoodRouteColors.pillSurface,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) {
                      searchVm.markVisited(item.id);
                      mapVm.selectVenue(item);
                    },
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 14),
          const Divider(color: FoodRouteColors.divider, height: 1),
          const SizedBox(height: 12),

          // 2 Sütunlu Özellik Kontrol Listesi (PNG 4 düzeni)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildFeatureRow(venue.shopType, true),
                    _buildFeatureRow(
                      venue.isOpenNow ? 'Şimdi Açık' : 'Kapalı',
                      venue.isOpenNow,
                    ),
                    _buildFeatureRow(
                      'Öğrenci İndirimi',
                      venue.hasAmenity('student_discount'),
                    ),
                    _buildFeatureRow('Wifi', venue.hasAmenity('wifi')),
                    _buildFeatureRow('Priz', venue.hasAmenity('power_outlet')),
                    _buildFeatureRow(
                      'Dış Mekan',
                      venue.hasAmenity('outdoor'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    _buildFeatureRow(
                      'Vejetaryen',
                      venue.hasDietary('vegetarian'),
                    ),
                    _buildFeatureRow('Vegan', venue.hasDietary('vegan')),
                    _buildFeatureRow(
                      'Gluten',
                      venue.hasDietary('gluten_free'),
                    ),
                    _buildFeatureRow('Halal', venue.hasDietary('halal')),
                    _buildFeatureRow('Otopark', venue.hasAmenity('parking')),
                    _buildFeatureRow(
                      'Paket Servis',
                      venue.hasAmenity('takeaway'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Rota Göster Butonu
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: FoodRouteColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {
              searchVm.markVisited(venue.id);
              context.push('/route?venueId=${venue.id}');
            },
            icon: const Icon(Icons.directions_walk_rounded, size: 20),
            label: Text(
              'Rota Göster (${venue.walkMinutes} dk. • ${venue.distanceMeters} m)',
            ),
          ),

          const SizedBox(height: 14),

          // fl_chart: Puan Dağılım Grafiği
          _buildRatingDistributionChart(venue, bandColor),
        ],
      ),
    );
  }

  List<Widget> _buildStars(double rating) {
    return List<Widget>.generate(5, (index) {
      final threshold = index + 1;
      IconData icon;
      if (rating >= threshold) {
        icon = Icons.star_rounded;
      } else if (rating >= threshold - 0.5) {
        icon = Icons.star_half_rounded;
      } else {
        icon = Icons.star_outline_rounded;
      }
      return Icon(icon, size: 15, color: FoodRouteColors.starGold);
    });
  }

  Widget _buildFeatureRow(String label, bool available) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: FoodRouteColors.textPrimary,
              ),
            ),
          ),
          Icon(
            available ? Icons.check_rounded : Icons.close_rounded,
            size: 18,
            color: available
                ? FoodRouteColors.checkGreen
                : FoodRouteColors.crossRed,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingDistributionChart(Venue venue, Color barColor) {
    final values = venue.ratingDistribution.length == 5
        ? venue.ratingDistribution
        : const [2.0, 4.0, 10.0, 24.0, 60.0];

    double maxVal = 10;
    for (final v in values) {
      if (v > maxVal) maxVal = v;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: FoodRouteColors.pillSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Puan Dağılımı',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: FoodRouteColors.textPrimary,
                ),
              ),
              Text(
                'Uygunluk: %${venue.suitabilityScore.round()}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: FoodRouteColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 88,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal + 10,
                barTouchData: BarTouchData(enabled: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${idx + 1}★',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: FoodRouteColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List<BarChartGroupData>.generate(5, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: values[i],
                        color: barColor,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
