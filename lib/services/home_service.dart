import 'package:frontend/app.dart';
import 'package:dio/dio.dart';

class HomeService {
  final Dio dio;
  CancelToken? _cancelToken;

  HomeService({required this.dio});

  void _resetCancelToken() {
    if (_cancelToken == null || _cancelToken!.isCancelled) {
      _cancelToken = CancelToken();
    }
  }

  void cancelRequests() {
    _cancelToken?.cancel("Request cancelled by service disposal");
    _cancelToken = null;
  }

  /// Get random tracks for radio with pagination
  Future<List<dynamic>> getRadioTracks({int limit = 20, int offset = 0}) async {
    _resetCancelToken();
    final response = await dio.get(
      '${ApiConfig.baseUrl}/tracks/radio',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    return _listFromResponse(response.data, 'radio tracks');
  }

  /// Get all genres
  Future<List<dynamic>> getGenres() async {
    _resetCancelToken();
    final response = await dio.get(
      '${ApiConfig.baseUrl}/genres',
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    return _listFromResponse(response.data, 'genres');
  }

  /// Get tracks by genre (for radio stations) with pagination
  Future<List<dynamic>> getGenreTracks(int genreId, {int limit = 10, int offset = 0}) async {
    _resetCancelToken();
    final response = await dio.get(
      '${ApiConfig.baseUrl}/genres/$genreId/tracks',
      queryParameters: {
        'limit': limit,
        'offset': offset,
        'random': offset == 0 ? 'true' : 'false',
      },
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    return _listFromResponse(response.data, 'genre tracks');
  }

  /// Get new released tracks
  Future<List<dynamic>> getNewReleaseTracks({int limit = 10}) async {
    _resetCancelToken();
    final response = await dio.get(
      '${ApiConfig.baseUrl}/tracks/new-releases',
      queryParameters: {'limit': limit},
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    return _listFromResponse(response.data, 'new release tracks');
  }

  /// Get new released albums
  Future<List<dynamic>> getNewReleaseAlbums({int limit = 10}) async {
    _resetCancelToken();
    final response = await dio.get(
      '${ApiConfig.baseUrl}/albums/new-releases',
      queryParameters: {'limit': limit},
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    return _listFromResponse(response.data, 'new release albums');
  }

  /// Get tracks by artist/user with pagination
  Future<List<dynamic>> getArtistTracks(dynamic userId, {int limit = 10, int offset = 0}) async {
    if (userId == null) return [];
    _resetCancelToken();

    final response = await dio.get(
      '${ApiConfig.baseUrl}/users/$userId',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
      cancelToken: _cancelToken,
      options: Options(
        headers: {'ngrok-skip-browser-warning': 'true'},
      ),
    );
    final data = response.data;
    if (data is Map && data['tracks'] is List) {
      return data['tracks'] as List<dynamic>;
    }
    return _listFromResponse(data, 'artist tracks');
  }

  List<dynamic> _listFromResponse(dynamic data, String resource) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) {
      return data['data'] as List<dynamic>;
    }
    throw FormatException('Unexpected API response while loading $resource.');
  }
}
