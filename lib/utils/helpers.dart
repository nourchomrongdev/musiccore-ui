import 'package:frontend/app.dart';

String getArtistDisplay(dynamic artistName, dynamic userData) {
  // 1. If artist_name is explicitly set and not a placeholder, use it.
  if (artistName != null) {
    final normalizedArtist = artistName.toString().trim();
    if (normalizedArtist.isNotEmpty && normalizedArtist.toLowerCase() != 'unknown artist') {
      return normalizedArtist;
    }
  }

  // 2. Try to extract username from userData.
  String? username;
  if (userData is String) {
    username = userData;
  } else if (userData is Map) {
    username = userData['username']?.toString() ??
        userData['name']?.toString() ??
        userData['user_name']?.toString();
  }

  if (username != null && username.trim().isNotEmpty) {
    return username.trim();
  }

  return 'Unknown Artist';
}

String? getFullImageUrl(String? url) {
  if (url == null || url.trim().isEmpty) return null;

  final trimmedUrl = url.trim();
  final baseUrl = ApiConfig.serverUrl;
  final supabaseBaseUrl = ApiConfig.supabasePublicUrl;

  String storagePath = trimmedUrl;

  if (trimmedUrl.startsWith('http://') || trimmedUrl.startsWith('https://')) {
    final parsedUrl = Uri.tryParse(trimmedUrl);

    if (parsedUrl == null) return null;

    if (parsedUrl.path.startsWith('/storage/v1/object/public/')) {
      return trimmedUrl;
    }

    final serverUri = Uri.tryParse(baseUrl);
    final isOwnServer = serverUri != null &&
        parsedUrl.scheme == serverUri.scheme &&
        parsedUrl.host == serverUri.host &&
        parsedUrl.port == serverUri.port;

    if (!isOwnServer || !parsedUrl.path.startsWith('/storage/')) {
      return trimmedUrl;
    }

    storagePath = parsedUrl.path.substring('/storage/'.length);
  }

  if (storagePath.startsWith('/storage/')) {
    storagePath = storagePath.substring('/storage/'.length);
  } else if (storagePath.startsWith('storage/')) {
    storagePath = storagePath.substring('storage/'.length);
  }

  const imageFolders = [
    'profile_images/',
    'covers/',
    'album_covers/',
    'track_covers/',
  ];

  if (imageFolders.any(storagePath.startsWith)) {
    return '$supabaseBaseUrl/storage/v1/object/public/images/$storagePath';
  }

  final normalizedUrl = storagePath.startsWith('/') ? storagePath : '/$storagePath';
  return '$baseUrl$normalizedUrl';
}
