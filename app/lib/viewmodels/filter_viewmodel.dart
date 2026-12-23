import 'package:flutter/foundation.dart';

import '../models/search_parameters_dto.dart';

class FilterViewModel extends ChangeNotifier {
  SearchParametersDTO _applied = const SearchParametersDTO();
  SearchParametersDTO _draft = const SearchParametersDTO();

  SearchParametersDTO get applied => _applied;
  SearchParametersDTO get draft => _draft;

  int get activeFilterCount {
    int count = 0;
    if (_applied.query.trim().isNotEmpty) count++;
    if (_applied.shopType != null && _applied.shopType!.isNotEmpty) count++;
    if (_applied.priceLevel != null && _applied.priceLevel!.isNotEmpty) count++;
    count += _applied.cuisineTypes.length;
    count += _applied.dietaryOptions.length;
    count += _applied.amenities.length;
    if (_applied.radius < 1500) count++;
    if (_applied.minRating > 0.0) count++;
    if (_applied.minReviewCount > 0) count++;
    if (_applied.minSuitability > 0.0) count++;
    if (_applied.isOpenNow) count++;
    if (_applied.isTopSearch) count++;
    if (_applied.isTopComment) count++;
    return count;
  }

  /// Filtre ekrani acildiginda mevcut onayli filtreleri taslaga kopyalar.
  void syncDraftFromApplied({bool notify = false}) {
    _draft = _applied;
    if (notify) notifyListeners();
  }

  void setQuery(String value) {
    _draft = _draft.copyWith(query: value, page: 1);
    notifyListeners();
  }

  void setSearchTarget(String value) {
    _draft = _draft.copyWith(searchTarget: value, page: 1);
    notifyListeners();
  }

  void setSortBy(String value) {
    _draft = _draft.copyWith(sortBy: value, page: 1);
    notifyListeners();
  }

  void toggleSortOrder() {
    final next = _draft.sortOrder == 'desc' ? 'asc' : 'desc';
    _draft = _draft.copyWith(sortOrder: next, page: 1);
    notifyListeners();
  }

  void setShopType(String? value) {
    if (value == null || value.isEmpty || value == 'Tümü') {
      _draft = _draft.copyWith(clearShopType: true, page: 1);
    } else {
      _draft = _draft.copyWith(shopType: value, page: 1);
    }
    notifyListeners();
  }

  void setPriceLevel(String? value) {
    if (value == null || value.isEmpty || value == 'Tümü') {
      _draft = _draft.copyWith(clearPriceLevel: true, page: 1);
    } else {
      _draft = _draft.copyWith(priceLevel: value, page: 1);
    }
    notifyListeners();
  }

  void setSingleCuisine(String? cuisine) {
    if (cuisine == null || cuisine.isEmpty || cuisine == 'Tümü') {
      _draft = _draft.copyWith(cuisineTypes: const [], page: 1);
    } else {
      _draft = _draft.copyWith(cuisineTypes: [cuisine], page: 1);
    }
    notifyListeners();
  }

  void toggleCuisine(String cuisine) {
    final updated = List<String>.from(_draft.cuisineTypes);
    if (updated.contains(cuisine)) {
      updated.remove(cuisine);
    } else {
      updated.add(cuisine);
    }
    _draft = _draft.copyWith(cuisineTypes: updated, page: 1);
    notifyListeners();
  }

  void toggleDietary(String key) {
    final updated = List<String>.from(_draft.dietaryOptions);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }
    _draft = _draft.copyWith(dietaryOptions: updated, page: 1);
    notifyListeners();
  }

  void toggleAmenity(String key) {
    final updated = List<String>.from(_draft.amenities);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }
    _draft = _draft.copyWith(amenities: updated, page: 1);
    notifyListeners();
  }

  void setRadius(int value) {
    _draft = _draft.copyWith(radius: value, page: 1);
    notifyListeners();
  }

  void setMinRating(double value) {
    _draft = _draft.copyWith(minRating: value, page: 1);
    notifyListeners();
  }

  void setMinReviewCount(int value) {
    _draft = _draft.copyWith(minReviewCount: value, page: 1);
    notifyListeners();
  }

  void setMinSuitability(double value) {
    _draft = _draft.copyWith(minSuitability: value, page: 1);
    notifyListeners();
  }

  void setIsOpenNow(bool value) {
    _draft = _draft.copyWith(isOpenNow: value, page: 1);
    notifyListeners();
  }

  void setIsTopSearch(bool value) {
    _draft = _draft.copyWith(isTopSearch: value, page: 1);
    notifyListeners();
  }

  void setIsTopComment(bool value) {
    _draft = _draft.copyWith(isTopComment: value, page: 1);
    notifyListeners();
  }

  /// Onay (✓) butonuna basildiginda taslagi kalici uygular.
  SearchParametersDTO commitDraft() {
    _applied = _draft.copyWith(page: 1);
    notifyListeners();
    return _applied;
  }

  /// X butonuna basildiginda yapilan degisiklikleri iptal eder.
  void discardDraft() {
    _draft = _applied;
    notifyListeners();
  }

  /// Ana sayfa arama cubugundan dogrudan metin aramasi yapar.
  SearchParametersDTO applyQuickQuery(String query) {
    final trimmed = query.trim();
    _applied = _applied.copyWith(query: trimmed, page: 1);
    _draft = _applied;
    notifyListeners();
    return _applied;
  }

  /// Tum filtreleri varsayilana dondurur.
  SearchParametersDTO resetAll() {
    _applied = const SearchParametersDTO();
    _draft = _applied;
    notifyListeners();
    return _applied;
  }
}
