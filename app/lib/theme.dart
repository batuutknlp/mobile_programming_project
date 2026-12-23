import 'package:flutter/material.dart';

import 'models/venue.dart';

class FoodRouteColors {
  // FoodRoute PNG tasarimindaki yumusak gri zemin ve kabartmali kart paleti
  static const Color background = Color(0xFFC8CACD);
  static const Color cardSurface = Color(0xFFE3E5E7);
  static const Color inputSurface = Color(0xFFDADCDF);
  static const Color pillSurface = Color(0xFFECEEEF);
  static const Color divider = Color(0xFFB4B7BC);

  static const Color textPrimary = Color(0xFF1A1D21);
  static const Color textSecondary = Color(0xFF4A4F55);
  static const Color textHint = Color(0xFF6B7178);

  // Rota ve rozet renkleri
  static const Color routeDots = Color(0xFF3122C6);
  static const Color routeBadge = Color(0xFF1B3CC9);
  static const Color accent = Color(0xFF1B3CC9);

  // 4 puan bandi (Mobile App Design Justification s.3)
  static const Color ratingWorst = Color(0xFF8B1E24); // 1.0 - <2.0
  static const Color ratingNotBad = Color(0xFFD6A419); // 2.0 - <3.0
  static const Color ratingGood = Color(0xFF3B9462); // 3.0 - <4.0
  static const Color ratingBest = Color(0xFF16C84C); // 4.0 - 5.0

  static const Color checkGreen = Color(0xFF149E3D);
  static const Color crossRed = Color(0xFFC92828);
  static const Color starGold = Color(0xFFE6A700);

  // Harita arka plan renkleri
  static const Color mapLand = Color(0xFFECEEF0);
  static const Color mapBlock = Color(0xFFDFE3E6);
  static const Color mapPark = Color(0xFFD2E6D7);
  static const Color mapRoad = Color(0xFFFFFFFF);
  static const Color mapRoadMajor = Color(0xFFF6F7F8);

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.14),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.55),
      blurRadius: 6,
      offset: Offset(-2, -2),
    ),
  ];

  static const List<BoxShadow> pressedShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.10),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static Color ratingColor(RatingBand band) {
    switch (band) {
      case RatingBand.best:
        return ratingBest;
      case RatingBand.good:
        return ratingGood;
      case RatingBand.notBad:
        return ratingNotBad;
      case RatingBand.worst:
        return ratingWorst;
    }
  }

  static String ratingLabel(RatingBand band) {
    switch (band) {
      case RatingBand.best:
        return 'Harika';
      case RatingBand.good:
        return 'İyi';
      case RatingBand.notBad:
        return 'Orta';
      case RatingBand.worst:
        return 'Düşük';
    }
  }
}

class FoodRouteLabels {
  static const Map<String, String> sortBy = {
    'smart_score': 'Akıllı Skor',
    'rating': 'Puan',
    'distance': 'Mesafe',
    'review_count': 'Yorum Sayısı',
    'search_count': 'Arama Sayısı',
  };

  static const Map<String, String> cuisineTypes = {
    'Tümü': 'Tümü',
    'ev_yemegi': 'Ev Yemeği',
    'pide': 'Pide',
    'lahmacun': 'Lahmacun',
    'burger': 'Burger',
    'döner': 'Döner',
    'italyan': 'İtalyan',
  };

  static const List<String> priceLevels = [
    'Tümü',
    'Öğrenci',
    'Orta',
    'Yüksek',
  ];

  static const List<String> shopTypes = [
    'Tümü',
    'Restoran',
    'Kafe',
    'Lokanta',
    'Fast Food',
  ];

  static const Map<String, String> dietaryOptions = {
    'halal': 'Halal',
    'gluten_free': 'Gluten',
    'vegetarian': 'Vejetaryen',
    'vegan': 'Vegan',
  };

  static const Map<String, String> amenities = {
    'outdoor': 'Dış Mekan',
    'wifi': 'Wifi',
    'parking': 'Otopark',
    'student_discount': 'Öğrenci İndirimi',
    'power_outlet': 'Priz',
    'takeaway': 'Paket Servis',
  };

  static String cuisineLabel(String key) {
    return cuisineTypes[key] ?? key;
  }
}

class FoodRouteTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: FoodRouteColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: FoodRouteColors.accent,
        surface: FoodRouteColors.cardSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: FoodRouteColors.background,
        foregroundColor: FoodRouteColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: FoodRouteColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: FoodRouteColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: FoodRouteColors.textPrimary,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: FoodRouteColors.textSecondary,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FoodRouteColors.cardSurface,
          foregroundColor: FoodRouteColors.textPrimary,
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(
          color: FoodRouteColors.textPrimary,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: FoodRouteColors.textPrimary,
        inactiveTrackColor: FoodRouteColors.pillSurface,
        thumbColor: FoodRouteColors.pillSurface,
        trackHeight: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FoodRouteColors.inputSurface,
        hintStyle: const TextStyle(color: FoodRouteColors.textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
