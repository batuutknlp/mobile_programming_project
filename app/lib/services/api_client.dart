import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/search_parameters_dto.dart';
import '../models/venue.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class APIClient {
  final http.Client _client;
  final String _baseHost;
  final String _apiKey;

  APIClient({
    http.Client? client,
    String? baseHost,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _baseHost =
            baseHost ?? const String.fromEnvironment('API_BASE_HOST'),
        _apiKey = apiKey ?? const String.fromEnvironment('PLACES_API_KEY');

  bool get hasRemoteConfig => _baseHost.isNotEmpty;

  /// 18 parametreli HTTPS REST istegi URL'ini guvenli bicimde uretir.
  Uri buildSearchUri(SearchParametersDTO params) {
    final host = _baseHost.isNotEmpty ? _baseHost : 'api.foodroute.app';
    return Uri.https(host, '/v1/venues/search', params.toQueryParameters());
  }

  /// Uzak API tanimliysa gercek GET istegi atar (8 sn timeout).
  Future<List<Venue>> searchVenues(SearchParametersDTO params) async {
    if (!hasRemoteConfig) {
      throw const ApiException(
        'Uzak API tanimli degil, yerel veri kullanilacak.',
      );
    }

    final uri = buildSearchUri(params);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (_apiKey.isNotEmpty) 'Authorization': 'Bearer $_apiKey',
    };

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _friendlyStatusMessage(response.statusCode),
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      final List<dynamic> rawList;
      if (decoded is List<dynamic>) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic> && decoded['venues'] is List) {
        rawList = decoded['venues'] as List<dynamic>;
      } else {
        throw const FormatException('Beklenmeyen JSON bicimi.');
      }

         final venues = <Venue>[];
   for (final item in rawList) {
     if (item is Map<String, dynamic>) {
       venues.add(Venue.fromJson(item));
     }
   }
   return venues;

    } on TimeoutException {
      throw const ApiException(
        'Baglanti zaman asimina ugradi. Internetinizi kontrol edin.',
      );
    } on FormatException {
      throw const ApiException(
        'Sunucudan gecersiz veri geldi. Lutfen tekrar deneyin.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Sunucuya ulasilamadi. Onbellek verisi gosteriliyor.',
      );
    }
  }

  String _friendlyStatusMessage(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      return 'Yetki hatasi. API anahtarini veya oturumu kontrol edin.';
    }
    if (statusCode == 404) {
      return 'Aranan mekanlar bulunamadi.';
    }
    if (statusCode == 429) {
      return 'Cok fazla istek gonderildi. Lutfen biraz bekleyin.';
    }
    if (statusCode >= 500) {
      return 'Sunucu tarafinda bir sorun olustu.';
    }
    return 'Istek basarisiz oldu (Kod: $statusCode).';
  }
}
