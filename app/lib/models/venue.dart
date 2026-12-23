enum RatingBand { worst, notBad, good, best }

class Venue {
  final String id;
  final String name;
  final String subtitle;
  final String shopType;
  final String cuisineType;
  final String priceLevel;
  final double rating;
  final int reviewCount;
  final int searchCount;
  final int distanceMeters;
  final int walkMinutes;
  final bool isOpenNow;
  final bool isTopSearch;
  final bool isTopComment;
  final List<String> dietaryOptions;
  final List<String> amenities;
  final double suitabilityScore;
  final double mapX; // 0.0 - 1.0 harita içi yatay konum
  final double mapY; // 0.0 - 1.0 harita içi dikey konum
  final String address;
  final String imageUrl;
  final List<double> ratingDistribution; // 1★..5★ yüzdeleri (fl_chart)

  const Venue({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.shopType,
    required this.cuisineType,
    required this.priceLevel,
    required this.rating,
    required this.reviewCount,
    required this.searchCount,
    required this.distanceMeters,
    required this.walkMinutes,
    required this.isOpenNow,
    required this.isTopSearch,
    required this.isTopComment,
    required this.dietaryOptions,
    required this.amenities,
    required this.suitabilityScore,
    required this.mapX,
    required this.mapY,
    required this.address,
    required this.imageUrl,
    required this.ratingDistribution,
  });

  bool hasDietary(String key) => dietaryOptions.contains(key);
  bool hasAmenity(String key) => amenities.contains(key);

  /// 1.0-<2.0: Koyu kırmızı | 2.0-<3.0: Sarı | 3.0-<4.0: Yeşil | 4.0-5.0: Parlak yeşil
  RatingBand get ratingBand {
    if (rating >= 4.0) return RatingBand.best;
    if (rating >= 3.0) return RatingBand.good;
    if (rating >= 2.0) return RatingBand.notBad;
    return RatingBand.worst;
  }

  /// Puan, mesafe ve yorum sayısından türetilen akıllı sıralama skoru
  double get smartScore {
    final proximityBonus = (1500 - distanceMeters).clamp(0, 1500) / 1500;
    final popularityBonus = (reviewCount.clamp(0, 1000)) / 1000;
    return (rating / 5.0) * 60 +
        proximityBonus * 25 +
        popularityBonus * 10 +
        (suitabilityScore / 100) * 5;
  }

  factory Venue.fromJson(Map<String, dynamic> j) {
    return Venue(
      id: j['id'] as String? ?? '',
      name: j['name'] as String? ?? 'Bilinmeyen Mekan',
      subtitle: j['subtitle'] as String? ?? '',
      shopType: j['shop_type'] as String? ?? 'Restoran',
      cuisineType: j['cuisine_type'] as String? ?? 'ev_yemegi',
      priceLevel: j['price_level'] as String? ?? 'Orta',
      rating: (j['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (j['review_count'] as num?)?.toInt() ?? 0,
      searchCount: (j['search_count'] as num?)?.toInt() ?? 0,
      distanceMeters: (j['distance_meters'] as num?)?.toInt() ?? 0,
      walkMinutes: (j['walk_minutes'] as num?)?.toInt() ?? 0,
      isOpenNow: j['is_open_now'] as bool? ?? true,
      isTopSearch: j['is_top_search'] as bool? ?? false,
      isTopComment: j['is_top_comment'] as bool? ?? false,
      dietaryOptions: (j['dietary_options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      amenities: (j['amenities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      suitabilityScore: (j['suitability_score'] as num?)?.toDouble() ?? 70.0,
      mapX: (j['map_x'] as num?)?.toDouble() ?? 0.5,
      mapY: (j['map_y'] as num?)?.toDouble() ?? 0.5,
      address: j['address'] as String? ?? 'YTÜ Davutpaşa Çevresi',
      imageUrl: j['image_url'] as String? ?? '',
      ratingDistribution: (j['rating_distribution'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [2, 4, 10, 24, 60],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'shop_type': shopType,
        'cuisine_type': cuisineType,
        'price_level': priceLevel,
        'rating': rating,
        'review_count': reviewCount,
        'search_count': searchCount,
        'distance_meters': distanceMeters,
        'walk_minutes': walkMinutes,
        'is_open_now': isOpenNow,
        'is_top_search': isTopSearch,
        'is_top_comment': isTopComment,
        'dietary_options': dietaryOptions,
        'amenities': amenities,
        'suitability_score': suitabilityScore,
        'map_x': mapX,
        'map_y': mapY,
        'address': address,
        'image_url': imageUrl,
        'rating_distribution': ratingDistribution,
      };
}
