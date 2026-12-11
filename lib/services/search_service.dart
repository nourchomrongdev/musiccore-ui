import 'package:frontend/app.dart';
import 'package:dio/dio.dart';

class SearchService {
  final Dio dio;

  SearchService({required this.dio});

  /// Search for tracks, albums, and artists
  Future<Map<String, List<dynamic>>> search(String query) async {
    final response = await dio.get(
      '${ApiConfig.baseUrl}/search',
      queryParameters: {'query': query},
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );

    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Unexpected search API response.');
    }

    return {
      'tracks': _asList(data['tracks'], 'tracks'),
      'albums': _asList(data['albums'], 'albums'),
      'artists': _asList(data['artists'], 'artists'),
    };
  }

  /// Get trending or suggested searches
  Future<List<String>> getTrendingSearches() async {
    final response = await dio.get(
      '${ApiConfig.baseUrl}/search/trending',
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );

    if (response.data is! List) {
      throw const FormatException('Unexpected trending search API response.');
    }
    return List<String>.from(response.data as List);
  }

  List<dynamic> _asList(dynamic value, String resource) {
    if (value == null) return [];
    if (value is List) return List<dynamic>.from(value);
    throw FormatException('Unexpected $resource in search API response.');
  }
}
