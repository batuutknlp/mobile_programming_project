import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../viewmodels/filter_viewmodel.dart';
import '../viewmodels/venue_search_viewmodel.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final filterVm = context.read<FilterViewModel>();
    filterVm.syncDraftFromApplied();
    _searchController = TextEditingController(text: filterVm.draft.query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _cancelAndClose() {
    context.read<FilterViewModel>().discardDraft();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _applyAndOpenMap() {
    FocusScope.of(context).unfocus();
    final filterVm = context.read<FilterViewModel>();
    filterVm.setQuery(_searchController.text);
    final committed = filterVm.commitDraft();
    context.read<VenueSearchViewModel>().search(committed);
    context.pushReplacement('/map');
  }

  void _resetFilters() {
    context.read<FilterViewModel>().resetAll();
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final filterVm = context.watch<FilterViewModel>();
    final draft = filterVm.draft;

    final selectedSort = FoodRouteLabels.sortBy.containsKey(draft.sortBy)
        ? draft.sortBy
        : 'smart_score';

    final selectedCuisine = draft.cuisineTypes.isNotEmpty &&
            FoodRouteLabels.cuisineTypes.containsKey(draft.cuisineTypes.first)
        ? draft.cuisineTypes.first
        : 'Tümü';

    final selectedPrice = draft.priceLevel != null &&
            FoodRouteLabels.priceLevels.contains(draft.priceLevel)
        ? draft.priceLevel!
        : 'Tümü';

    final selectedShop = draft.shopType != null &&
            FoodRouteLabels.shopTypes.contains(draft.shopType)
        ? draft.shopType!
        : 'Tümü';

    const targetLabels = {
      'all': 'Tümü',
      'name': 'İsim',
      'cuisine': 'Mutfak',
      'category': 'Kategori',
    };

    return Scaffold(
      backgroundColor: FoodRouteColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: FoodRouteColors.cardSurface,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: FoodRouteColors.softShadow,
                          ),
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.search_rounded,
                                  color: FoodRouteColors.textSecondary,
                                  size: 21,
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: filterVm.setQuery,
                                  style: const TextStyle(
                                    color: FoodRouteColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search',
                                    filled: false,
                                    border: InputBorder.none,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 11),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.mic_none_rounded,
                                  color: FoodRouteColors.textSecondary,
                                  size: 20,
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Sesli arama demo modunda kapalı.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: FoodRouteColors.cardSurface,
                          shape: BoxShape.circle,
                          boxShadow: FoodRouteColors.softShadow,
                        ),
                        child: IconButton(
                          tooltip: 'İptal ve Kapat',
                          icon: const Icon(
                            Icons.close_rounded,
                            color: FoodRouteColors.textPrimary,
                            size: 22,
                          ),
                          onPressed: _cancelAndClose,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownPill(
                          label: 'Sort By',
                          value: selectedSort,
                          items: FoodRouteLabels.sortBy.entries
                              .map(
                                (e) => DropdownMenuItem<String>(
                                  value: e.key,
                                  child: Text(
                                    e.value,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) filterVm.setSortBy(val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownPill(
                          label: 'Cuisine Type',
                          value: selectedCuisine,
                          items: FoodRouteLabels.cuisineTypes.entries
                              .map(
                                (e) => DropdownMenuItem<String>(
                                  value: e.key,
                                  child: Text(
                                    e.value,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) => filterVm.setSingleCuisine(val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownPill(
                          label: 'Price Level',
                          value: selectedPrice,
                          items: FoodRouteLabels.priceLevels
                              .map(
                                (level) => DropdownMenuItem<String>(
                                  value: level,
                                  child: Text(
                                    level,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) => filterVm.setPriceLevel(val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownPill(
                          label: 'Shop Type',
                          value: selectedShop,
                          items: FoodRouteLabels.shopTypes
                              .map(
                                (shop) => DropdownMenuItem<String>(
                                  value: shop,
                                  child: Text(
                                    shop,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) => filterVm.setShopType(val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  // Diyet secenekleri (2 sutun - PNG duzeni)
                  Row(
                    children: [
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.dietaryOptions['halal']!,
                          checked: draft.dietaryOptions.contains('halal'),
                          onChanged: () => filterVm.toggleDietary('halal'),
                        ),
                      ),
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.dietaryOptions['vegetarian']!,
                          checked: draft.dietaryOptions.contains('vegetarian'),
                          onChanged: () => filterVm.toggleDietary('vegetarian'),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.dietaryOptions['gluten_free']!,
                          checked: draft.dietaryOptions.contains('gluten_free'),
                          onChanged: () =>
                              filterVm.toggleDietary('gluten_free'),
                        ),
                      ),
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.dietaryOptions['vegan']!,
                          checked: draft.dietaryOptions.contains('vegan'),
                          onChanged: () => filterVm.toggleDietary('vegan'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Olanaklar (2 sutun - PNG duzeni)
                  Row(
                    children: [
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['outdoor']!,
                          checked: draft.amenities.contains('outdoor'),
                          onChanged: () => filterVm.toggleAmenity('outdoor'),
                        ),
                      ),
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['student_discount']!,
                          checked: draft.amenities.contains('student_discount'),
                          onChanged: () =>
                              filterVm.toggleAmenity('student_discount'),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['wifi']!,
                          checked: draft.amenities.contains('wifi'),
                          onChanged: () => filterVm.toggleAmenity('wifi'),
                        ),
                      ),
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['power_outlet']!,
                          checked: draft.amenities.contains('power_outlet'),
                          onChanged: () =>
                              filterVm.toggleAmenity('power_outlet'),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['parking']!,
                          checked: draft.amenities.contains('parking'),
                          onChanged: () => filterVm.toggleAmenity('parking'),
                        ),
                      ),
                      Expanded(
                        child: _buildCheckItem(
                          label: FoodRouteLabels.amenities['takeaway']!,
                          checked: draft.amenities.contains('takeaway'),
                          onChanged: () => filterVm.toggleAmenity('takeaway'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Kalan backend parametreleri icin sade chipler
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _buildMiniToggleChip(
                        label: 'Şimdi Açık',
                        selected: draft.isOpenNow,
                        onTap: () => filterVm.setIsOpenNow(!draft.isOpenNow),
                      ),
                      _buildMiniToggleChip(
                        label: 'Çok Aranan',
                        selected: draft.isTopSearch,
                        onTap: () =>
                            filterVm.setIsTopSearch(!draft.isTopSearch),
                      ),
                      _buildMiniToggleChip(
                        label: 'Çok Yorumlanan',
                        selected: draft.isTopComment,
                        onTap: () =>
                            filterVm.setIsTopComment(!draft.isTopComment),
                      ),
                      _buildMiniToggleChip(
                        label: draft.sortOrder == 'desc'
                            ? 'Sıra: Azalan ↓'
                            : 'Sıra: Artan ↑',
                        selected: false,
                        onTap: filterVm.toggleSortOrder,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'Arama Hedefi:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FoodRouteColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: targetLabels.entries.map((entry) {
                            final active = draft.searchTarget == entry.key;
                            return _buildMiniToggleChip(
                              label: entry.value,
                              selected: active,
                              onTap: () => filterVm.setSearchTarget(entry.key),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // 4 Slider (PNG sirasi)
                  _buildSliderRow(
                    label: 'Max Radius',
                    valueText: '${draft.radius} m',
                    value: draft.radius.toDouble().clamp(300.0, 1500.0),
                    min: 300,
                    max: 1500,
                    divisions: 24,
                    onChanged: (v) => filterVm.setRadius(v.round()),
                  ),
                  _buildSliderRow(
                    label: 'Min Rating',
                    valueText: draft.minRating.toStringAsFixed(1),
                    value: draft.minRating.clamp(0.0, 5.0),
                    min: 0,
                    max: 5,
                    divisions: 10,
                    onChanged: filterVm.setMinRating,
                  ),
                  _buildSliderRow(
                    label: 'Min Review Count',
                    valueText: '${draft.minReviewCount}',
                    value: draft.minReviewCount.toDouble().clamp(0.0, 500.0),
                    min: 0,
                    max: 500,
                    divisions: 20,
                    onChanged: (v) => filterVm.setMinReviewCount(v.round()),
                  ),
                  _buildSliderRow(
                    label: 'Min Suitability',
                    valueText: '${draft.minSuitability.round()}%',
                    value: draft.minSuitability.clamp(0.0, 100.0),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: filterVm.setMinSuitability,
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: FoodRouteColors.cardSurface,
                        shape: BoxShape.circle,
                        boxShadow: FoodRouteColors.softShadow,
                      ),
                      child: IconButton(
                        tooltip: 'Filtreleri Uygula',
                        icon: const Icon(
                          Icons.check_rounded,
                          color: FoodRouteColors.textPrimary,
                          size: 40,
                        ),
                        onPressed: _applyAndOpenMap,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _resetFilters,
                      child: const Text(
                        'Filtreleri Sıfırla',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: FoodRouteColors.textSecondary,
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

  Widget _buildDropdownPill({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: FoodRouteColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: FoodRouteColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: FoodRouteColors.textSecondary,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: FoodRouteColors.cardSurface,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: FoodRouteColors.textPrimary,
              ),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: FoodRouteColors.textPrimary,
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem({
    required String label,
    required bool checked,
    required VoidCallback onChanged,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onChanged,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Checkbox(
                value: checked,
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: FoodRouteColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniToggleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? FoodRouteColors.accent
              : FoodRouteColors.cardSurface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: FoodRouteColors.pressedShadow,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : FoodRouteColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: FoodRouteColors.textPrimary,
                ),
              ),
              Text(
                valueText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: FoodRouteColors.textSecondary,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
