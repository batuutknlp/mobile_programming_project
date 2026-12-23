class SearchParametersDTO {
  // 1. Location & map (2)
  final int radius;
  final String? bbox;

  // 2. Text & content search (2)
  final String query;
  final String searchTarget;

  // 3. Category, food & cuisine (3)
  final String? shopType;
  final List<String> cuisineTypes;
  final List<String> dietaryOptions;

  // 4. Ratings & popularity (4)
  final double minRating;
  final int minReviewCount;
  final bool isTopSearch;
  final bool isTopComment;

  // 5. Business status & features (3)
  final bool isOpenNow;
  final String? priceLevel;
  final List<String> amenities;

  // 6. Sorting & pagination (4)
  final String sortBy;
  final String sortOrder;
  final int page;
  final int limit;

  // Filtre ekranındaki 4. slider (yerel uygunluk eşiği)
  final double minSuitability;

  const SearchParametersDTO({
    this.radius = 1500,
    this.bbox,
    this.query = '',
    this.searchTarget = 'all',
    this.shopType,
    this.cuisineTypes = const [],
    this.dietaryOptions = const [],
    this.minRating = 0.0,
    this.minReviewCount = 0,
    this.isTopSearch = false,
    this.isTopComment = false,
    this.isOpenNow = false,
    this.priceLevel,
    this.amenities = const [],
    this.sortBy = 'smart_score',
    this.sortOrder = 'desc',
    this.page = 1,
    this.limit = 20,
    this.minSuitability = 0.0,
  });

  SearchParametersDTO copyWith({
    int? radius,
    String? bbox,
    bool clearBbox = false,
    String? query,
    String? searchTarget,
    String? shopType,
    bool clearShopType = false,
    List<String>? cuisineTypes,
    List<String>? dietaryOptions,
    double? minRating,
    int? minReviewCount,
    bool? isTopSearch,
    bool? isTopComment,
    bool? isOpenNow,
    String? priceLevel,
    bool clearPriceLevel = false,
    List<String>? amenities,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? limit,
    double? minSuitability,
  }) {
    return SearchParametersDTO(
      radius: radius ?? this.radius,
      bbox: clearBbox ? null : (bbox ?? this.bbox),
      query: query ?? this.query,
      searchTarget: searchTarget ?? this.searchTarget,
      shopType: clearShopType ? null : (shopType ?? this.shopType),
      cuisineTypes: cuisineTypes ?? this.cuisineTypes,
      dietaryOptions: dietaryOptions ?? this.dietaryOptions,
      minRating: minRating ?? this.minRating,
      minReviewCount: minReviewCount ?? this.minReviewCount,
      isTopSearch: isTopSearch ?? this.isTopSearch,
      isTopComment: isTopComment ?? this.isTopComment,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      priceLevel: clearPriceLevel ? null : (priceLevel ?? this.priceLevel),
      amenities: amenities ?? this.amenities,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      minSuitability: minSuitability ?? this.minSuitability,
    );
  }

  /// REST API için 18 sorgu parametresi (Uri.https ile uyumlu)
  Map<String, String> toQueryParameters() {
    return {
      'radius': '$radius',
      if (bbox != null && bbox!.isNotEmpty) 'bbox': bbox!,
      if (query.trim().isNotEmpty) 'query': query.trim(),
      'search_target': searchTarget,
      if (shopType != null && shopType!.isNotEmpty) 'shop_type': shopType!,
      if (cuisineTypes.isNotEmpty) 'cuisine_types': cuisineTypes.join(','),
      if (dietaryOptions.isNotEmpty)
        'dietary_options': dietaryOptions.join(','),
      'min_rating': minRating.toStringAsFixed(1),
      'min_review_count': '$minReviewCount',
      'is_top_search': '$isTopSearch',
      'is_top_comment': '$isTopComment',
      'is_open_now': '$isOpenNow',
      if (priceLevel != null && priceLevel!.isNotEmpty)
        'price_level': priceLevel!,
      if (amenities.isNotEmpty) 'amenities': amenities.join(','),
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'page': '$page',
      'limit': '$limit',
    };
  }
}
