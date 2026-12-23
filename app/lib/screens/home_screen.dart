import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/venue.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/filter_viewmodel.dart';
import '../viewmodels/venue_search_viewmodel.dart';
import '../widgets/campus_map_canvas.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final filterVm = context.read<FilterViewModel>();
    _searchController = TextEditingController(text: filterVm.applied.query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch([String? overrideQuery]) {
    final text = (overrideQuery ?? _searchController.text).trim();
    _searchController.text = text;
    FocusScope.of(context).unfocus();

    final params = context.read<FilterViewModel>().applyQuickQuery(text);
    context.read<VenueSearchViewModel>().search(params);
    context.push('/map');
  }

  Future<void> _logout() async {
    await context.read<AuthViewModel>().logout();
    if (!mounted) return;
    context.go('/login');
  }

  void _showRecentSearchesSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FoodRouteColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Consumer<VenueSearchViewModel>(
            builder: (_, searchVm, __) {
              final items = searchVm.recentSearches;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: FoodRouteColors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Geçmiş Aramalar',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: FoodRouteColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Henüz arama geçmişiniz yok.',
                          style: TextStyle(color: FoodRouteColors.textSecondary),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: FoodRouteColors.divider),
                          itemBuilder: (_, index) {
                            final q = items[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.history,
                                color: FoodRouteColors.textSecondary,
                              ),
                              title: Text(
                                q,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: FoodRouteColors.textPrimary,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: FoodRouteColors.textSecondary,
                                ),
                                onPressed: () =>
                                    searchVm.removeRecentSearch(q),
                              ),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                _runSearch(q);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showVenuesSheet({
    required String title,
    required bool favoritesMode,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FoodRouteColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Consumer<VenueSearchViewModel>(
            builder: (_, searchVm, __) {
              final venues = favoritesMode
                  ? searchVm.favoriteVenues
                  : searchVm.recentVisitedVenues;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: FoodRouteColors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: FoodRouteColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (venues.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          favoritesMode
                              ? 'Henüz favori mekan eklemediniz.'
                              : 'Henüz ziyaret ettiğiniz bir mekan yok.',
                          style: const TextStyle(
                            color: FoodRouteColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: venues.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: FoodRouteColors.divider),
                          itemBuilder: (_, index) {
                            final Venue v = venues[index];
                            final isFav = searchVm.isFavorite(v.id);
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor:
                                    FoodRouteColors.ratingColor(v.ratingBand),
                                child: Text(
                                  v.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              title: Text(
                                v.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: FoodRouteColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                '${v.subtitle} • ${v.distanceMeters} m / ${v.walkMinutes} dk.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: FoodRouteColors.textSecondary,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  isFav
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: isFav
                                      ? FoodRouteColors.starGold
                                      : FoodRouteColors.textSecondary,
                                ),
                                onPressed: () => searchVm.toggleFavorite(v.id),
                              ),
                                                         onTap: () async {
                             final navigator = Navigator.of(sheetContext);
                             final router = GoRouter.of(context);
                             final filterVm =
                                 context.read<FilterViewModel>();
                             navigator.pop();
                             final inCurrentResults = searchVm.results
                                 .any((item) => item.id == v.id);
                             if (!inCurrentResults) {
                               final defaults = filterVm.resetAll();
                               _searchController.clear();
                               await searchVm.search(defaults);
                             }
                             await searchVm.markVisited(v.id);
                             router.push('/map?venueId=${v.id}');
                           },

                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterVm = context.watch<FilterViewModel>();
    final searchVm = context.watch<VenueSearchViewModel>();
    final filterCount = filterVm.activeFilterCount;

    return Scaffold(
      backgroundColor: FoodRouteColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearchBar(filterCount),
                  const SizedBox(height: 30),
                  _buildPreviewCard(
                    title: 'Geçmiş Aramalar',
                    count: searchVm.recentSearches.length,
                    onTap: _showRecentSearchesSheet,
                  ),
                  const SizedBox(height: 22),
                  _buildPreviewCard(
                    title: 'Favori Mekanlarım',
                    count: searchVm.favoriteVenues.length,
                    onTap: () => _showVenuesSheet(
                      title: 'Favori Mekanlarım',
                      favoritesMode: true,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildPreviewCard(
                    title: 'Son Ziyaret Ettiklerim',
                    count: searchVm.recentVisitedVenues.length,
                    onTap: () => _showVenuesSheet(
                      title: 'Son Ziyaret Ettiklerim',
                      favoritesMode: false,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        color: FoodRouteColors.cardSurface,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: FoodRouteColors.softShadow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _logout,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: Text(
                              'ÇIKIŞ',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: FoodRouteColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(int filterCount) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.search_rounded,
              color: FoodRouteColors.textSecondary,
              size: 22,
            ),
            onPressed: () => _runSearch(),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _runSearch,
              style: const TextStyle(
                color: FoodRouteColors.textPrimary,
                fontSize: 14.5,
              ),
              decoration: const InputDecoration(
                hintText: 'Search',
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Filtrele',
                icon: const Icon(
                  Icons.tune_rounded,
                  color: FoodRouteColors.textPrimary,
                  size: 22,
                ),
                onPressed: () => context.push('/filter'),
              ),
              if (filterCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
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
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Sesli Arama',
            icon: const Icon(
              Icons.mic_none_rounded,
              color: FoodRouteColors.textSecondary,
              size: 21,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Sesli arama demo modunda kapalı. Yazarak arama yapabilirsiniz.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard({
    required String title,
    required int count,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CampusMapCanvas(
                compact: true,
                showPins: false,
                showRoute: false,
                showLabels: false,
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.fromRGBO(255, 255, 255, 0.05),
                      Color.fromRGBO(255, 255, 255, 0.65),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 14,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: FoodRouteColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: FoodRouteColors.textPrimary,
                        shadows: [
                          Shadow(
                            color: Colors.white,
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
