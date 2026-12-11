import 'package:frontend/app.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class UploadController extends ChangeNotifier {
  final Dio dio;
  bool _isUploading = false;
  double? _uploadProgress;
  List<Map<String, dynamic>> _genres = [];
  bool _loadingGenres = false;
  
  // Validation errors
  String? _titleError;
  String? _genreError;
  String? _artistError;
  String? _uploadError;
  CancelToken? _cancelToken;
  CancelToken? _tracksCancelToken;
  CancelToken? _albumsCancelToken;

  List<Map<String, dynamic>> _myTracks = [];
  bool _loadingTracks = false;
  bool _hasLoadedMyTracks = false;
  String? _tracksError;

  List<Map<String, dynamic>> _myAlbums = [];
  bool _loadingAlbums = false;
  bool _hasLoadedMyAlbums = false;
  String? _albumsError;
  
  Map<String, dynamic>? _currentAlbum;
  bool _loadingCurrentAlbum = false;

  UploadController({required this.dio});

  bool get isUploading => _isUploading;
  double? get uploadProgress => _uploadProgress;
  List<Map<String, dynamic>> get genres => _genres;
  bool get loadingGenres => _loadingGenres;
  String? get titleError => _titleError;
  String? get genreError => _genreError;
  String? get artistError => _artistError;
  String? get uploadError => _uploadError;
  List<Map<String, dynamic>> get myTracks => _myTracks;
  bool get loadingTracks => _loadingTracks;
  bool get hasLoadedMyTracks => _hasLoadedMyTracks;
  String? get tracksError => _tracksError;
  List<Map<String, dynamic>> get myAlbums => _myAlbums;
  bool get loadingAlbums => _loadingAlbums;
  bool get hasLoadedMyAlbums => _hasLoadedMyAlbums;
  String? get albumsError => _albumsError;
  Map<String, dynamic>? get currentAlbum => _currentAlbum;
  bool get loadingCurrentAlbum => _loadingCurrentAlbum;

  List<Map<String, dynamic>> _parseCollection(dynamic responseData, String name) {
    final dynamic items = responseData is List
        ? responseData
        : responseData is Map
            ? responseData['data']
            : null;
    if (items is! List) {
      throw FormatException('Unexpected $name API response.');
    }

    return items.map((item) {
      if (item is! Map) {
        throw FormatException('Unexpected item in $name API response.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  void resetValidation() {
    _titleError = null;
    _genreError = null;
    _artistError = null;
    _uploadError = null;
    notifyListeners();
  }

  void cancelUpload() {
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("User cancelled upload");
    }
    _isUploading = false;
    _uploadProgress = null;
    notifyListeners();
  }

  void cancelAllRequests() {
    _cancelToken?.cancel("Logout");
    _tracksCancelToken?.cancel("Logout");
    _albumsCancelToken?.cancel("Logout");
    _tracksCancelToken = null;
    _albumsCancelToken = null;
    _loadingTracks = false;
    _loadingAlbums = false;
    _isUploading = false;
    _uploadProgress = null;
  }

  void clearAll() {
    cancelAllRequests();
    _myTracks = [];
    _myAlbums = [];
    _hasLoadedMyTracks = false;
    _hasLoadedMyAlbums = false;
    _tracksError = null;
    _albumsError = null;
    _isUploading = false;
    _uploadProgress = null;
    _titleError = null;
    _genreError = null;
    _artistError = null;
    _uploadError = null;
    notifyListeners();
  }

  Future<void> fetchMyTracks(String token) async {
    _tracksCancelToken?.cancel();
    final requestToken = CancelToken();
    _tracksCancelToken = requestToken;
    _loadingTracks = true;
    _tracksError = null;
    notifyListeners();

    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/tracks',
        cancelToken: requestToken,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

      if (response.statusCode == 200) {
        _myTracks = _parseCollection(response.data, 'tracks');

        // Sort by latest first
        _myTracks.sort((a, b) {
          final aDate = a['created_at'] != null ? DateTime.tryParse(a['created_at'].toString()) : null;
          final bDate = b['created_at'] != null ? DateTime.tryParse(b['created_at'].toString()) : null;
          if (aDate == null || bDate == null) return 0;
          return bDate.compareTo(aDate);
        });
      } else {
        throw Exception('Tracks request failed with HTTP ${response.statusCode}.');
      }
    } catch (e) {
      if (!identical(_tracksCancelToken, requestToken)) return;
      Logger.error('Error fetching tracks: $e');
      _tracksError = 'Unable to load tracks. Please try again.';
    } finally {
      if (identical(_tracksCancelToken, requestToken)) {
        _hasLoadedMyTracks = true;
        _loadingTracks = false;
        _tracksCancelToken = null;
        notifyListeners();
      }
    }
  }

  Future<void> fetchMyAlbums(String token) async {
    _albumsCancelToken?.cancel();
    final requestToken = CancelToken();
    _albumsCancelToken = requestToken;
    _loadingAlbums = true;
    _albumsError = null;
    notifyListeners();

    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/albums',
        cancelToken: requestToken,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

      if (response.statusCode == 200) {
        _myAlbums = _parseCollection(response.data, 'albums');
      } else {
        throw Exception('Albums request failed with HTTP ${response.statusCode}.');
      }
    } catch (e) {
      if (!identical(_albumsCancelToken, requestToken)) return;
      Logger.error('Error fetching albums: $e');
      _albumsError = 'Unable to load albums. Please try again.';
    } finally {
      if (identical(_albumsCancelToken, requestToken)) {
        _hasLoadedMyAlbums = true;
        _loadingAlbums = false;
        _albumsCancelToken = null;
        notifyListeners();
      }
    }
  }

  Future<void> fetchAlbumDetails(dynamic albumId, String token) async {
    _loadingCurrentAlbum = true;
    _currentAlbum = null;
    notifyListeners();

    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/albums/$albumId',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );
      if (response.statusCode == 200) {
        _currentAlbum = response.data;
      }
    } catch (e) {
      Logger.error('Error fetching album details: $e');
    } finally {
      _loadingCurrentAlbum = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> fetchAlbumTracks(dynamic albumId, {int limit = 10, int offset = 0, String? token}) async {
    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/albums/$albumId/tracks',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      if (response.statusCode == 200) {
        final dynamic rawData = response.data;
        final List<dynamic> data = rawData is List ? rawData : (rawData is Map ? rawData['data'] ?? [] : []);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      Logger.error('Error fetching album tracks: $e');
      return [];
    }
  }

  Future<bool> deleteTrack(dynamic trackId, String token) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/tracks/$trackId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );
      if (response.statusCode == 200) {
        _myTracks.removeWhere((track) => track['id'].toString() == trackId.toString());
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('Error deleting track: $e');
      return false;
    }
  }

  Future<bool> deleteAlbum(dynamic albumId, String token) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/albums/$albumId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );
      if (response.statusCode == 200) {
        _myAlbums.removeWhere((album) => album['id'].toString() == albumId.toString());
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('Error deleting album: $e');
      return false;
    }
  }

  bool validateForm(String title, int? genreId, {String? artistName}) {
    bool isValid = true;
    
    if (title.trim().isEmpty) {
      _titleError = 'Title is required';
      isValid = false;
    } else if (title.trim().length > 30) {
      _titleError = 'Title must be less than 30 characters';
      isValid = false;
    } else {
      _titleError = null;
    }

    _genreError = null; // Genre is not required

    _artistError = null; // Artist name is not required

    notifyListeners();
    return isValid;
  }

  Future<void> fetchGenres() async {
    if (_genres.isNotEmpty) return;
    
    _loadingGenres = true;
    notifyListeners();

    try {
      final response = await dio.get(
        '${ApiConfig.baseUrl}/genres',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true',
          },
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      if (response.statusCode == 200) {
        final dynamic rawData = response.data;
        final List<dynamic> data = rawData is List ? rawData : (rawData is Map ? rawData['data'] ?? [] : []);
        _genres = data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      Logger.error('Error fetching genres: $e');
    } finally {
      _loadingGenres = false;
      notifyListeners();
    }
  }

  Future<bool> updateTrackAlbum(dynamic trackId, dynamic albumId, String token) async {
    try {
      final response = await dio.post(
        '${ApiConfig.baseUrl}/tracks/$trackId',
        data: {
          '_method': 'PUT',
          'album_id': albumId?.toString() ?? "",
          'album': "", // Clear the legacy album name field as well
          'status': 'published', // Ensure it stays published
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Update local state by refreshing tracks
        await fetchMyTracks(token);
        return true;
      }
      Logger.error("Failed to update track album: ${response.statusCode} - ${response.data}");
      return false;
    } catch (e) {
      Logger.error('Error updating track album: $e');
      return false;
    }
  }

  String? _sanitizeArtist(String artist) {
    final trimmed = artist.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.toLowerCase() == 'unknown artist') return null;
    return trimmed;
  }

  String _extractUploadError(dynamic data, {String fallback = 'Upload failed. Please try again.'}) {
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) return message;

      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first != null) return first.toString();
      }
    }

    if (data is String && data.trim().isNotEmpty) return data;
    return fallback;
  }

  Future<bool> uploadTrack({
    required String title,
    required String artistName,
    int? albumId,
    String? albumName,
    required int? genreId,
    required PlatformFile? audioFile,
    required PlatformFile? coverImage,
    required String token,
    Map<String, dynamic>? existingTrack,
  }) async {
    final isEditing = existingTrack != null;

    if (!validateForm(title, genreId)) return false;
    if (!isEditing && audioFile == null) return false;

    // Check file size limit (50MB)
    if (audioFile != null && audioFile.size > 50 * 1024 * 1024) {
      _uploadError = "File size exceeds 50MB limit";
      notifyListeners();
      return false;
    }

    _isUploading = true;
    _uploadProgress = 0.0;
    _uploadError = null;
    _cancelToken = CancelToken();
    notifyListeners();

    try {
      // Prepare Audio file
      MultipartFile? audioMultipart;
      if (audioFile != null) {
        if (audioFile.path != null) {
          audioMultipart = await MultipartFile.fromFile(audioFile.path!, filename: audioFile.name);
        } else {
          audioMultipart = MultipartFile.fromBytes(audioFile.bytes!, filename: audioFile.name);
        }
      }

      // Prepare Cover Image
      MultipartFile? coverMultipart;
      if (coverImage != null) {
        if (coverImage.path != null) {
          coverMultipart = await MultipartFile.fromFile(coverImage.path!, filename: coverImage.name);
        } else {
          coverMultipart = MultipartFile.fromBytes(coverImage.bytes!, filename: coverImage.name);
        }
      }

      final Map<String, dynamic> formMap = {
        'title': title.trim(),
        'artist_name': _sanitizeArtist(artistName),
        'status': 'published', // Default to published
      };

      if (genreId != null) formMap['genre_id'] = genreId.toString();
      
      if (albumId != null) formMap['album_id'] = albumId.toString();
      if (albumName != null) formMap['album'] = albumName;
      
      if (audioMultipart != null) formMap['file'] = audioMultipart;
      if (coverMultipart != null) formMap['cover_image'] = coverMultipart;
      if (isEditing) formMap['_method'] = 'PUT';

      final formData = FormData.fromMap(formMap);
      final url = isEditing 
          ? '${ApiConfig.baseUrl}/tracks/${existingTrack['id']}' 
          : '${ApiConfig.baseUrl}/tracks/upload';

      final response = await dio.post(
        url,
        data: formData,
        cancelToken: _cancelToken,
        options: Options(
          validateStatus: (status) => true,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'multipart/form-data',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            _uploadProgress = sent / total;
            notifyListeners();
          }
        },
      );

      final responseData = response.data;
      
      // A response is successful if statusCode is 20x AND 
      // (it has success: true OR the body itself is the object (isEditing case fallback))
      bool uploadConfirmed = false;
      if (responseData is Map) {
        if (responseData['success'] == true) {
          uploadConfirmed = true;
        } else if (isEditing && responseData.containsKey('id')) {
          // If we're editing and we got a track object back directly, count as success
          uploadConfirmed = true;
        }
      }

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          uploadConfirmed) {
        Logger.success("UPLOAD SUCCESSFUL");
        return true;
      } else {
        _uploadError = _extractUploadError(
          response.data,
          fallback:
              'Upload did not return a saved track. Please check the API URL and backend logs.',
        );
        Logger.error("UPLOAD FAILED: ${response.statusCode} - ${response.data}");
        return false;
      }
    } catch (e) {
      if (e is DioException) {
        if (CancelToken.isCancel(e)) {
          Logger.info("UPLOAD CANCELLED BY USER");
        } else {
          _uploadError = _extractUploadError(e.response?.data, fallback: e.message ?? 'Upload failed. Please try again.');
          Logger.error("UPLOAD ERROR: ${e.response?.statusCode} - ${e.response?.data ?? e.message}");
        }
      } else {
        _uploadError = e.toString();
        Logger.error("UPLOAD ERROR: $e");
      }
      return false;
    } finally {
      _isUploading = false;
      _uploadProgress = null;
      _cancelToken = null;
      notifyListeners();
    }
  }

  Future<bool> uploadAlbum({
    required String title,
    required String artistName,
    required int? genreId,
    required PlatformFile? coverImage,
    required List<int> trackIds,
    required String token,
    Map<String, dynamic>? existingAlbum,
  }) async {
    final isEditing = existingAlbum != null;

    if (!validateForm(title, genreId)) return false;

    // Check file size limit (50MB)
    if (coverImage != null && coverImage.size > 50 * 1024 * 1024) {
      _uploadError = "File size exceeds 50MB limit";
      notifyListeners();
      return false;
    }

    _isUploading = true;
    _uploadProgress = 0.0;
    _uploadError = null;
    _cancelToken = CancelToken();
    notifyListeners();

    try {
      // Prepare Cover Image
      MultipartFile? coverMultipart;
      if (coverImage != null) {
        if (coverImage.path != null) {
          coverMultipart = await MultipartFile.fromFile(coverImage.path!, filename: coverImage.name);
        } else {
          coverMultipart = MultipartFile.fromBytes(coverImage.bytes!, filename: coverImage.name);
        }
      }

      final Map<String, dynamic> formMap = {
        'title': title.trim(),
        'artist_name': _sanitizeArtist(artistName),
        'status': 'published', // Default to published
      };

      if (genreId != null) formMap['genre_id'] = genreId;

      // Handle track_ids for Laravel (sending as track_ids[])
      if (trackIds.isNotEmpty) {
        for (int i = 0; i < trackIds.length; i++) {
          formMap['track_ids[$i]'] = trackIds[i];
        }
      } else {
        formMap['track_ids'] = []; // Or maybe the backend allows null/empty
      }
      
      if (coverMultipart != null) formMap['cover_image'] = coverMultipart;
      if (isEditing) formMap['_method'] = 'PUT';

      final formData = FormData.fromMap(formMap, ListFormat.multiCompatible);
      
      // Ensure the URL doesn't have double slashes and is correctly formatted
      final cleanBaseUrl = ApiConfig.baseUrl.endsWith('/') 
          ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1) 
          : ApiConfig.baseUrl;
          
      final url = isEditing 
          ? '$cleanBaseUrl/albums/${existingAlbum['id']}' 
          : '$cleanBaseUrl/albums';

      Logger.api("SENDING ALBUM TO: $url");

      final response = await dio.post(
        url,
        data: formData,
        cancelToken: _cancelToken,
        options: Options(
          validateStatus: (status) => true, // Capture all status codes for debugging
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'multipart/form-data',
            'Authorization': 'Bearer $token',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            _uploadProgress = sent / total;
            notifyListeners();
          }
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        Logger.success("ALBUM UPLOAD SUCCESSFUL");
        return true;
      } else {
        _uploadError = _extractUploadError(response.data, fallback: 'Album upload failed. Please try again.');
        Logger.error("ALBUM UPLOAD FAILED: ${response.statusCode}");
        Logger.error("SERVER RESPONSE: ${response.data}");
        return false;
      }
    } catch (e) {
      if (e is DioException) {
        if (CancelToken.isCancel(e)) {
          Logger.info("ALBUM UPLOAD CANCELLED BY USER");
        } else {
          _uploadError = _extractUploadError(e.response?.data, fallback: e.message ?? 'Album upload failed. Please try again.');
          Logger.error("ALBUM UPLOAD ERROR: ${e.response?.statusCode} - ${e.response?.data ?? e.message}");
        }
      } else {
        _uploadError = e.toString();
        Logger.error("ALBUM UPLOAD ERROR: $e");
      }
      return false;
    } finally {
      _isUploading = false;
      _uploadProgress = null;
      _cancelToken = null;
      notifyListeners();
    }
  }
}
