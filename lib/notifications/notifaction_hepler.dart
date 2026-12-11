import 'package:frontend/app.dart';

class PlaybackNotificationHelper {
  // Helper to show the "Now Playing" notification
  static void showNowPlaying(BuildContext context, Map<String, dynamic> track) {
    final title = track['title'] ?? 'Unknown Track';
    final artist = getArtistDisplay(track['artist_name'], null);
    
    TopNotification.show(
      context,
      "Now Playing: $title • $artist",
      success: true,
    );
  }
}
