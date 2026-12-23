import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/search_parameters_dto.dart';
import '../models/venue.dart';
import '../services/venue_repository.dart';

class VenueSearchViewModel extends ChangeNotifier {
  static const String _keyRecentSearches = 'fr_recent_searches';
  static const String _keyFavoriteIds = 'fr_favorite_ids';
  static const String _keyRecentVisitedIds = 'fr_recent_visited_ids';

  final VenueRepository _repository;

  List<Venue> _allVenues = const [];
  List<Venue> _results = const [];
  bool _isLoading = false;
  bool _isFromCache = true;
  String? _errorMessage;
  String? _noticeMessage;
  bool _initialized = false;

  List<String> _recentSearches = ['Makarina', 'Pide', 'Kahve'];
  Set<String> _favoriteIds = {'makarina', 'anadolu_pide'};
  List<String> _recentVisitedIds = ['makarina', 'kahve_dunyasi'];

  VenueSearchViewModel({VenueRepository? repository})
      : _repository = repository ?? VenueRepository();

  List<Venue> get allVenues => _allVenues;
  List<Venue> get results => _results;
  bool get isLoading => _isLoading;
  bool get isFromCache => _isFromCache;
  String? get errorMessage => _errorMessage;
  String? get noticeMessage => _noticeMessage;
  bool get initialized => _initialized;

  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<String> get recentVisitedIds => List.unmodifiable(_recentVisitedIds);

  List<Venue> get favoriteVenues {
    final list = <Venue>[];
    for (final v in _allVenues) {
      if (_favoriteIds.contains(v.id)) list.add(v);
    }
    return list;
  }

  List<Venue> get recentVisitedVenues {
    final list = <Venue>[];
    for (final id in _recentVisitedIds) {
      final found = findById(id);
      if (found != null) list.add(found);
    }
    return list;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _isLoading = true;
    notifyListeners();

    await _loadPrefs();
    _allVenues = await _repository.getAllVenues();
    final initial = await _repository.searchVenues(const SearchParametersDTO());
    _results = initial.venues;
    _isFromCache = initial.fromCache;
    _noticeMessage = initial.notice;
    _isLoading = false;
    _initialized = true;
    notifyListeners();
  }

  Future<void> search(SearchParametersDTO params) async {
    _isLoading = true;
    _errorMessage = null;
    _noticeMessage = null;
    notifyListeners();

    try {
      if (params.query.trim().isNotEmpty) {
        await addRecentSearch(params.query.trim());
      }
      final res = await _repository.searchVenues(params);
      _results = res.venues;
      _isFromCache = res.fromCache;
      _noticeMessage = res.notice;
      if (_allVenues.isEmpty) {
        _allVenues = await _repository.getAllVenues();
      }
    } catch (_) {
      _errorMessage = 'Arama sırasında beklenmeyen bir hata oluştu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Venue? findById(String id) {
    for (final v in _allVenues) {
      if (v.id == id) return v;
    }
    for (final v in _results) {
      if (v.id == id) return v;
    }
    return null;
  }

  bool isFavorite(String venueId) => _favoriteIds.contains(venueId);

  Future<void> toggleFavorite(String venueId) async {
    if (_favoriteIds.contains(venueId)) {
      _favoriteIds.remove(venueId);
    } else {
      _favoriteIds.add(venueId);
    }
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> addRecentSearch(String query) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == cleaned.toLowerCase(),
    );
    _recentSearches.insert(0, cleaned);
    if (_recentSearches.length > 6) {
      _recentSearches = _recentSearches.sublist(0, 6);
    }
    notifyListeners();
    await _saveRecentSearches();
  }

  Future<void> removeRecentSearch(String query) async {
    _recentSearches.remove(query);
    notifyListeners();
    await _saveRecentSearches();
  }

  Future<void> markVisited(String venueId) async {
    _recentVisitedIds.remove(venueId);
    _recentVisitedIds.insert(0, venueId);
    if (_recentVisitedIds.length > 6) {
      _recentVisitedIds = _recentVisitedIds.sublist(0, 6);
    }
    notifyListeners();
    await _saveRecentVisited();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedSearches = prefs.getStringList(_keyRecentSearches);
      if (savedSearches != null) {
        _recentSearches = List<String>.from(savedSearches);
      }
      final savedFavs = prefs.getStringList(_keyFavoriteIds);
      if (savedFavs != null) {
        _favoriteIds = Set<String>.from(savedFavs);
      }
      final savedVisited = prefs.getStringList(_keyRecentVisitedIds);
      if (savedVisited != null) {
        _recentVisitedIds = List<String>.from(savedVisited);
      }
    } catch (_) {
      // Ilk acilista veya testte varsayilan degerler kullanilir.
    }
  }

  Future<void> _saveRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyRecentSearches, _recentSearches);
    } catch (_) {}
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyFavoriteIds, _favoriteIds.toList());
    } catch (_) {}
  }

  Future<void> _saveRecentVisited() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyRecentVisitedIds, _recentVisitedIds);
    } catch (_) {}
  }
}
