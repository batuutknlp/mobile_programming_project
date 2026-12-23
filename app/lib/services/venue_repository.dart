import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/search_parameters_dto.dart';
import '../models/venue.dart';
import 'api_client.dart';

class VenueRepositoryResult {
  final List<Venue> venues;
  final bool fromCache;
  final String? notice;

  const VenueRepositoryResult({
    required this.venues,
    required this.fromCache,
    this.notice,
  });
}

class VenueRepository {
  static const String cacheBoxName = 'foodroute_cache';
  static const String _venuesCacheKey = 'cached_venues_v1';

  final APIClient _apiClient;
  final List<Venue> _seedVenues;

  VenueRepository({
    APIClient? apiClient,
    List<Venue>? seedVenues,
  })  : _apiClient = apiClient ?? APIClient(),
        _seedVenues = seedVenues ?? defaultSeedVenues;

  /// Uzak API varsa ondan ceker, yoksa/hata olursa onbellek veya yerel veriden filtreler.
  Future<VenueRepositoryResult> searchVenues(SearchParametersDTO params) async {
    if (_apiClient.hasRemoteConfig) {
      try {
        final remote = await _apiClient.searchVenues(params);
        await _saveToCache(remote);
        return VenueRepositoryResult(
          venues: remote,
          fromCache: false,
        );
      } on ApiException catch (e) {
        final cached = await _loadCachedOrSeed();
        return VenueRepositoryResult(
          venues: applyFiltersAndSort(cached, params),
          fromCache: true,
          notice: e.message,
        );
      }
    }

    final localSource = await _loadCachedOrSeed();
    return VenueRepositoryResult(
      venues: applyFiltersAndSort(localSource, params),
      fromCache: true,
    );
  }

  /// Tum mekanlari getirir (Ana Sayfa kartlari ve harita pinleri icin).
  Future<List<Venue>> getAllVenues() async {
    return _loadCachedOrSeed();
  }

  /// Kimlige gore tek bir mekani getirir.
  Future<Venue?> getVenueById(String id) async {
    final venues = await _loadCachedOrSeed();
    for (final venue in venues) {
      if (venue.id == id) {
        return venue;
      }
    }
    return null;
  }

  Future<List<Venue>> _loadCachedOrSeed() async {
    try {
      if (Hive.isBoxOpen(cacheBoxName)) {
        final box = Hive.box<String>(cacheBoxName);
        final raw = box.get(_venuesCacheKey);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List<dynamic>) {
            final parsed = <Venue>[];
            for (final item in decoded) {
              if (item is Map<String, dynamic>) {
                parsed.add(Venue.fromJson(item));
              }
            }
            if (parsed.isNotEmpty) {
              return parsed;
            }
          }
        }
        await _saveToCache(_seedVenues);
      }
    } catch (_) {
      // Onbellek okunamazsa yerel baslangic verisi ile devam edilir.
    }
    return List<Venue>.from(_seedVenues);
  }

  Future<void> _saveToCache(List<Venue> venues) async {
    try {
      if (Hive.isBoxOpen(cacheBoxName)) {
        final box = Hive.box<String>(cacheBoxName);
        final encoded = jsonEncode(venues.map((v) => v.toJson()).toList());
        await box.put(_venuesCacheKey, encoded);
      }
    } catch (_) {
      // Onbellek yazma hatasi uygulama akisini kesmez.
    }
  }

  /// 18 backend parametresi ve suitability esigine gore filtreleme, siralama ve sayfalama.
  List<Venue> applyFiltersAndSort(
    List<Venue> source,
    SearchParametersDTO p,
  ) {
    final normalizedQuery = _normalize(p.query);
    final bboxValues = _parseBbox(p.bbox);
    final filtered = <Venue>[];

    for (final venue in source) {
      // 1. Konum ve harita (radius, bbox)
      if (venue.distanceMeters > p.radius) continue;
      if (bboxValues != null) {
        final inBox = venue.mapX >= bboxValues[0] &&
            venue.mapY >= bboxValues[1] &&
            venue.mapX <= bboxValues[2] &&
            venue.mapY <= bboxValues[3];
        if (!inBox) continue;
      }

      // 2. Metin ve icerik arama (query, search_target)
      if (normalizedQuery.isNotEmpty) {
        final matchesText = _matchesSearch(venue, normalizedQuery, p.searchTarget);
        if (!matchesText) continue;
      }

      // 3. Kategori, mutfak ve diyet (shop_type, cuisine_types, dietary_options)
      if (p.shopType != null &&
          p.shopType!.isNotEmpty &&
          p.shopType != 'Tümü' &&
          _normalize(venue.shopType) != _normalize(p.shopType!)) {
        continue;
      }
      if (p.cuisineTypes.isNotEmpty &&
          !p.cuisineTypes.contains(venue.cuisineType)) {
        continue;
      }
      if (p.dietaryOptions.isNotEmpty &&
          !p.dietaryOptions.every(venue.hasDietary)) {
        continue;
      }

      // 4. Puan ve populerlik (min_rating, min_review_count, is_top_search, is_top_comment)
      if (venue.rating < p.minRating) continue;
      if (venue.reviewCount < p.minReviewCount) continue;
      if (p.isTopSearch && !venue.isTopSearch) continue;
      if (p.isTopComment && !venue.isTopComment) continue;

      // 5. Isletme durumu ve ozellikler (is_open_now, price_level, amenities)
      if (p.isOpenNow && !venue.isOpenNow) continue;
      if (p.priceLevel != null &&
          p.priceLevel!.isNotEmpty &&
          p.priceLevel != 'Tümü' &&
          _normalize(venue.priceLevel) != _normalize(p.priceLevel!)) {
        continue;
      }
      if (p.amenities.isNotEmpty && !p.amenities.every(venue.hasAmenity)) {
        continue;
      }

      // Filtre ekranindaki 4. slider (Min Suitability)
      if (venue.suitabilityScore < p.minSuitability) continue;

      filtered.add(venue);
    }

    // 6. Siralama (sort_by, sort_order)
    filtered.sort((a, b) {
      int cmp;
      switch (p.sortBy) {
        case 'distance':
          cmp = a.distanceMeters.compareTo(b.distanceMeters);
          break;
        case 'rating':
          cmp = a.rating.compareTo(b.rating);
          break;
        case 'search_count':
          cmp = a.searchCount.compareTo(b.searchCount);
          break;
        case 'review_count':
          cmp = a.reviewCount.compareTo(b.reviewCount);
          break;
        case 'smart_score':
        default:
          cmp = a.smartScore.compareTo(b.smartScore);
          break;
      }
      return p.sortOrder == 'asc' ? cmp : -cmp;
    });

    // Sayfalama (page, limit)
    final safePage = p.page < 1 ? 1 : p.page;
    final safeLimit = p.limit < 1 ? 20 : p.limit;
    final start = (safePage - 1) * safeLimit;
    if (start >= filtered.length) {
      return const [];
    }
    final end = (start + safeLimit) > filtered.length
        ? filtered.length
        : (start + safeLimit);
    return filtered.sublist(start, end);
  }

  bool _matchesSearch(Venue venue, String normalizedQuery, String target) {
    final name = _normalize(venue.name);
    final cuisine = _normalize(venue.cuisineType.replaceAll('_', ' '));
    final category = _normalize(venue.shopType);
    final subtitle = _normalize(venue.subtitle);
    final address = _normalize(venue.address);

    switch (target) {
      case 'name':
        return name.contains(normalizedQuery);
      case 'cuisine':
        return cuisine.contains(normalizedQuery) ||
            subtitle.contains(normalizedQuery);
      case 'category':
        return category.contains(normalizedQuery);
      case 'all':
      default:
        return name.contains(normalizedQuery) ||
            cuisine.contains(normalizedQuery) ||
            category.contains(normalizedQuery) ||
            subtitle.contains(normalizedQuery) ||
            address.contains(normalizedQuery);
    }
  }

  List<double>? _parseBbox(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.split(',');
    if (parts.length != 4) return null;
    final values = <double>[];
    for (final part in parts) {
      final parsed = double.tryParse(part.trim());
      if (parsed == null) return null;
      values.add(parsed);
    }
    return values;
  }

  String _normalize(String text) {
    return text
        .trim()
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');
  }

  /// YTU Davutpasa cevresi ornek mekanlar (4 puan rengi bandi + 6 mutfak turu).
  static const List<Venue> defaultSeedVenues = [
    Venue(
      id: 'makarina',
      name: 'Makarina',
      subtitle: 'İtalyan - Taze Makarna',
      shopType: 'Restoran',
      cuisineType: 'italyan',
      priceLevel: 'Öğrenci',
      rating: 4.6,
      reviewCount: 420,
      searchCount: 980,
      distanceMeters: 600,
      walkMinutes: 9,
      isOpenNow: true,
      isTopSearch: true,
      isTopComment: true,
      dietaryOptions: ['halal', 'vegetarian', 'vegan'],
      amenities: ['student_discount', 'wifi', 'outdoor', 'takeaway'],
      suitabilityScore: 92,
      mapX: 0.24,
      mapY: 0.30,
      address: 'Fakülte B Kapısı Çıkışı, Davutpaşa',
      imageUrl: '',
      ratingDistribution: [2, 3, 7, 22, 66],
    ),
    Venue(
      id: 'anadolu_pide',
      name: 'Anadolu Pide',
      subtitle: 'Taş Fırın Pide & Lahmacun',
      shopType: 'Restoran',
      cuisineType: 'pide',
      priceLevel: 'Öğrenci',
      rating: 4.2,
      reviewCount: 315,
      searchCount: 740,
      distanceMeters: 450,
      walkMinutes: 6,
      isOpenNow: true,
      isTopSearch: true,
      isTopComment: false,
      dietaryOptions: ['halal', 'vegetarian'],
      amenities: ['student_discount', 'takeaway', 'outdoor'],
      suitabilityScore: 86,
      mapX: 0.68,
      mapY: 0.26,
      address: 'Davutpaşa Cad. No:18, Esenler',
      imageUrl: '',
      ratingDistribution: [4, 5, 11, 28, 52],
    ),
    Venue(
      id: 'kahve_dunyasi',
      name: 'Kahve Dünyası',
      subtitle: 'Kahve & Çalışma Alanı',
      shopType: 'Kafe',
      cuisineType: 'ev_yemegi',
      priceLevel: 'Orta',
      rating: 4.3,
      reviewCount: 540,
      searchCount: 890,
      distanceMeters: 320,
      walkMinutes: 4,
      isOpenNow: true,
      isTopSearch: true,
      isTopComment: true,
      dietaryOptions: ['halal', 'vegetarian', 'gluten_free'],
      amenities: ['wifi', 'power_outlet', 'outdoor', 'parking', 'takeaway'],
      suitabilityScore: 95,
      mapX: 0.56,
      mapY: 0.44,
      address: 'YTÜ Kampüs Meydanı, Davutpaşa',
      imageUrl: '',
      ratingDistribution: [3, 4, 10, 26, 57],
    ),
    Venue(
      id: 'davutpasa_ev',
      name: 'Davutpaşa Ev Yemekleri',
      subtitle: 'Günlük Sulu Yemek & Çorba',
      shopType: 'Lokanta',
      cuisineType: 'ev_yemegi',
      priceLevel: 'Öğrenci',
      rating: 3.8,
      reviewCount: 210,
      searchCount: 510,
      distanceMeters: 520,
      walkMinutes: 7,
      isOpenNow: true,
      isTopSearch: false,
      isTopComment: true,
      dietaryOptions: ['halal', 'vegetarian', 'vegan', 'gluten_free'],
      amenities: ['student_discount', 'takeaway'],
      suitabilityScore: 82,
      mapX: 0.38,
      mapY: 0.52,
      address: 'Orta Bahçe Yanı, Davutpaşa',
      imageUrl: '',
      ratingDistribution: [5, 8, 19, 34, 34],
    ),
    Venue(
      id: 'kampus_burger',
      name: 'Kampüs Burger',
      subtitle: 'Smash Burger & Patates',
      shopType: 'Fast Food',
      cuisineType: 'burger',
      priceLevel: 'Orta',
      rating: 3.4,
      reviewCount: 185,
      searchCount: 620,
      distanceMeters: 780,
      walkMinutes: 11,
      isOpenNow: true,
      isTopSearch: false,
      isTopComment: false,
      dietaryOptions: ['halal'],
      amenities: ['wifi', 'power_outlet', 'takeaway', 'parking'],
      suitabilityScore: 74,
      mapX: 0.78,
      mapY: 0.58,
      address: 'Çifte Havuzlar Sok. No:9, Davutpaşa',
      imageUrl: '',
      ratingDistribution: [8, 12, 24, 31, 25],
    ),
    Venue(
      id: 'usta_lahmacun',
      name: 'Usta Lahmacun',
      subtitle: 'Çıtır Lahmacun & Ayran',
      shopType: 'Lokanta',
      cuisineType: 'lahmacun',
      priceLevel: 'Öğrenci',
      rating: 2.7,
      reviewCount: 95,
      searchCount: 280,
      distanceMeters: 920,
      walkMinutes: 12,
      isOpenNow: true,
      isTopSearch: false,
      isTopComment: false,
      dietaryOptions: ['halal'],
      amenities: ['student_discount', 'takeaway'],
      suitabilityScore: 60,
      mapX: 0.22,
      mapY: 0.70,
      address: 'Metris Yolu No:41, Esenler',
      imageUrl: '',
      ratingDistribution: [18, 22, 30, 18, 12],
    ),
    Venue(
      id: 'meydan_doner',
      name: 'Meydan Döner',
      subtitle: 'Yaprak Döner & Dürüm',
      shopType: 'Fast Food',
      cuisineType: 'döner',
      priceLevel: 'Öğrenci',
      rating: 2.4,
      reviewCount: 140,
      searchCount: 410,
      distanceMeters: 1100,
      walkMinutes: 15,
      isOpenNow: false,
      isTopSearch: false,
      isTopComment: false,
      dietaryOptions: ['halal'],
      amenities: ['takeaway', 'outdoor'],
      suitabilityScore: 54,
      mapX: 0.64,
      mapY: 0.74,
      address: 'Davutpaşa Metro Çıkışı, Güngören',
      imageUrl: '',
      ratingDistribution: [24, 28, 26, 14, 8],
    ),
    Venue(
      id: 'eski_bufe',
      name: 'Eski Büfe',
      subtitle: 'Tost & Hızlı Atıştırmalık',
      shopType: 'Fast Food',
      cuisineType: 'burger',
      priceLevel: 'Yüksek',
      rating: 1.7,
      reviewCount: 42,
      searchCount: 110,
      distanceMeters: 1350,
      walkMinutes: 18,
      isOpenNow: false,
      isTopSearch: false,
      isTopComment: false,
      dietaryOptions: ['halal'],
      amenities: ['takeaway'],
      suitabilityScore: 35,
      mapX: 0.44,
      mapY: 0.80,
      address: 'Eski Kavşak No:3, Davutpaşa',
      imageUrl: '',
      ratingDistribution: [52, 26, 14, 5, 3],
    ),
  ];
}
