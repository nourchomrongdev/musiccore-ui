import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:audio_service/audio_service.dart';
import 'package:frontend/app.dart';

enum PlaybackRepeatMode { off, all, one }

class PlaybackController extends ChangeNotifier {
  static const String _lastTrackKey = 'last_track';
  static const String _recentTracksKey = 'recent_tracks';
  static const String _favoritesKey = 'favorite_track_ids';

  final MyAudioHandler _audioHandler;
  
  StreamSubscription? _stateSubscription;
  StreamSubscription? _autoPlayStateSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _mediaItemSubscription;
  Timer? _sleepTimer;
  Timer? _sleepCountdownTimer;

  Map<String, dynamic>? _currentTrack;
  List<Map<String, dynamic>> _recentTracks = [];
  Set<String> _favoriteTrackIds = {};
  bool _isPlaying = false;
  bool _isBuffering = false;
  bool _hasSource = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  // Playlist & Queue
  List<Map<String, dynamic>> _playlist = [];
  List<int> _shuffledIndices = [];
  int _currentTrackIndex = -1;
  bool _autoPlayEnabled = true;

  // Shuffle & Repeat
  bool _isShuffleEnabled = false;
  PlaybackRepeatMode _repeatMode = PlaybackRepeatMode.off;

  // Sleep Timer
  Duration? _sleepTimerDuration;
  DateTime? _sleepTimerEndTime;

  PlaybackController(this._audioHandler) {
    _loadLastTrack();
    _loadRecentTracks();
    _loadFavorites();
    _listenToAudioHandler();
    _setupAutoPlayListener();
  }

  void _listenToAudioHandler() {
    _stateSubscription = _audioHandler.playbackState.listen((state) {
      _isPlaying = state.playing;
      _position = state.updatePosition;
      _isBuffering = state.processingState == AudioProcessingState.buffering || 
                     state.processingState == AudioProcessingState.loading;
      notifyListeners();
    });

    _mediaItemSubscription = _audioHandler.mediaItem.listen((item) {
      _duration = item?.duration ?? Duration.zero;
      notifyListeners();
    });

    _positionSubscription = _audioHandler.player.onPositionChanged.listen((pos) {
      _position = pos;
      notifyListeners();
    });
  }

  void _setupAutoPlayListener() {
    _autoPlayStateSubscription = _audioHandler.playbackState.listen((state) {
      if (!state.playing && _isPlaying && state.processingState == AudioProcessingState.idle) {
        _handleTrackFinished();
      }
    });
  }

  Future<void> _handleTrackFinished() async {
    if (_repeatMode == PlaybackRepeatMode.one && _currentTrack != null) {
      await seek(Duration.zero);
      await playTrack(_currentTrack!);
      return;
    }

    if (_playlist.isEmpty) return;

    if (_isShuffleEnabled) {
      final random = Random();
      int nextIndex = random.nextInt(_playlist.length);
      if (nextIndex == _currentTrackIndex && _playlist.length > 1) {
        nextIndex = (nextIndex + 1) % _playlist.length;
      }
      _currentTrackIndex = nextIndex;
      await playTrack(_playlist[_currentTrackIndex]);
      return;
    }

    if (_currentTrackIndex < _playlist.length - 1) {
      _currentTrackIndex++;
      await playTrack(_playlist[_currentTrackIndex]);
    } else if (_repeatMode == PlaybackRepeatMode.all) {
      _currentTrackIndex = 0;
      await playTrack(_playlist[0]);
    }
  }

  Future<void> _loadLastTrack() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trackJson = prefs.getString(_lastTrackKey);
      if (trackJson != null) {
        _currentTrack = json.decode(trackJson);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading last track: $e');
    }
  }

  Future<void> _saveLastTrack() async {
    if (_currentTrack == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastTrackKey, json.encode(_currentTrack));
    } catch (e) {
      debugPrint('Error saving last track: $e');
    }
  }

  Future<void> _loadRecentTracks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentJson = prefs.getString(_recentTracksKey);
      if (recentJson != null) {
        final List<dynamic> list = json.decode(recentJson);
        _recentTracks = list.cast<Map<String, dynamic>>();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading recent tracks: $e');
    }
  }

  Future<void> _saveRecentTracks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentTracksKey, json.encode(_recentTracks));
    } catch (e) {
      debugPrint('Error saving recent tracks: $e');
    }
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_favoritesKey);
      if (list != null) {
        _favoriteTrackIds = list.toSet();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteTrackIds.toList());
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  void _addToRecent(Map<String, dynamic> track) {
    _recentTracks.removeWhere((t) => t['id'] == track['id']);
    _recentTracks.insert(0, track);
    
    if (_recentTracks.length > 10) {
      _recentTracks = _recentTracks.sublist(0, 10);
    }
    
    _saveRecentTracks();
    notifyListeners();
  }

  // Getters
  Map<String, dynamic>? get currentTrack => _currentTrack;
  List<Map<String, dynamic>> get recentTracks => _recentTracks;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get hasTrack => _currentTrack != null;
  bool get autoPlayEnabled => _autoPlayEnabled;
  List<Map<String, dynamic>> get playlist => _playlist;
  int get currentTrackIndex => _currentTrackIndex;
  bool get isShuffleEnabled => _isShuffleEnabled;
  PlaybackRepeatMode get repeatMode => _repeatMode;

  String get title => _currentTrack?['title'] ?? 'No track playing';
  String get artist => getArtistDisplay(_currentTrack?['artist_name'], _currentTrack?['user'] ?? _currentTrack?['username']);
  String? get coverUrl => _currentTrack?['cover_url'] as String?;

  bool isFavorite(dynamic trackId) {
    if (trackId == null) return false;
    return _favoriteTrackIds.contains(trackId.toString());
  }

  void toggleFavorite(Map<String, dynamic> track) {
    final id = track['id']?.toString();
    if (id == null) return;

    if (_favoriteTrackIds.contains(id)) {
      _favoriteTrackIds.remove(id);
    } else {
      _favoriteTrackIds.add(id);
    }
    _saveFavorites();
    notifyListeners();
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    notifyListeners();
  }

  void toggleRepeatMode() {
    if (_repeatMode == PlaybackRepeatMode.off) {
      _repeatMode = PlaybackRepeatMode.all;
    } else if (_repeatMode == PlaybackRepeatMode.all) {
      _repeatMode = PlaybackRepeatMode.one;
    } else {
      _repeatMode = PlaybackRepeatMode.off;
    }
    notifyListeners();
  }

  // Sleep Timer
  Duration? get sleepTimerDuration => _sleepTimerDuration;
  
  String? get sleepTimerRemainingFormatted {
    if (_sleepTimerEndTime == null) return null;
    final remaining = _sleepTimerEndTime!.difference(DateTime.now());
    if (remaining.isNegative) return null;
    final mins = remaining.inMinutes;
    final secs = remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepCountdownTimer?.cancel();

    _sleepTimerDuration = duration;

    if (duration == null) {
      _sleepTimerEndTime = null;
      notifyListeners();
      return;
    }

    _sleepTimerEndTime = DateTime.now().add(duration);
    
    _sleepTimer = Timer(duration, () {
      pause();
      _sleepTimerDuration = null;
      _sleepTimerEndTime = null;
      _sleepCountdownTimer?.cancel();
      notifyListeners();
    });

    _sleepCountdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sleepTimerEndTime == null || DateTime.now().isAfter(_sleepTimerEndTime!)) {
        _sleepCountdownTimer?.cancel();
      }
      notifyListeners();
    });

    notifyListeners();
  }

  Future<void> setPlaylistAndPlay(List<Map<String, dynamic>> newPlaylist, {int startIndex = 0}) async {
    if (newPlaylist.isEmpty) return;
    _playlist = newPlaylist;
    _currentTrackIndex = startIndex;
    await playTrack(_playlist[startIndex]);
  }

  Future<void> playNext() async {
    if (_playlist.isEmpty) return;
    
    if (_isShuffleEnabled) {
      final random = Random();
      _currentTrackIndex = random.nextInt(_playlist.length);
    } else {
      if (_currentTrackIndex >= _playlist.length - 1) {
        if (_repeatMode == PlaybackRepeatMode.all) {
          _currentTrackIndex = 0;
        } else {
          return;
        }
      } else {
        _currentTrackIndex++;
      }
    }
    await playTrack(_playlist[_currentTrackIndex]);
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty) return;
    
    // If playing for more than 3 seconds, restart current track
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    if (_currentTrackIndex <= 0) {
      if (_repeatMode == PlaybackRepeatMode.all) {
        _currentTrackIndex = _playlist.length - 1;
      } else {
        await seek(Duration.zero);
        return;
      }
    } else {
      _currentTrackIndex--;
    }
    await playTrack(_playlist[_currentTrackIndex]);
  }

  void setAutoPlay(bool enabled) {
    _autoPlayEnabled = enabled;
    notifyListeners();
  }

  Future<void> playTrack(Map<String, dynamic> track) async {
    final url = _audioUrlFromTrack(track);
    if (url == null || url.isEmpty) return;

    final isNewTrack = _currentTrack == null || _currentTrack!['id'] != track['id'];
    
    if (!isNewTrack && _isPlaying) {
      return;
    }

    if (_playlist.isNotEmpty) {
      final index = _playlist.indexWhere((t) => t['id'] == track['id']);
      if (index != -1) {
        _currentTrackIndex = index;
      }
    }

    _currentTrack = track;
    _saveLastTrack();
    _addToRecent(track);
    
    if (isNewTrack) {
      _position = Duration.zero;
      _duration = Duration.zero;
      _hasSource = false;
    }
    _isBuffering = true;
    notifyListeners();

    try {
      if (isNewTrack || !_hasSource) {
        final fullCoverUrl = getFullImageUrl(coverUrl);

        final mediaItem = MediaItem(
          id: track['id'].toString(),
          album: track['album'] ?? 'Studio Uploads',
          title: track['title'] ?? 'Untitled',
          artist: artist,
          duration: _duration,
          artUri: fullCoverUrl != null ? Uri.parse(fullCoverUrl) : null,
        );

        await _audioHandler.playFromUrl(url, mediaItem);
        _hasSource = true;
      } else {
        await _audioHandler.play();
      }
    } catch (error) {
      debugPrint('Playback error: $error');
      _isBuffering = false;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    if (_currentTrack == null) return;
    await _audioHandler.pause();
  }

  Future<void> togglePlayPause() async {
    if (_currentTrack == null) return;
    if (_isPlaying) {
      await _audioHandler.pause();
    } else {
      if (_hasSource) {
        await _audioHandler.play();
      } else {
        await playTrack(_currentTrack!);
      }
    }
  }

  Future<void> stop() async {
    await _audioHandler.stop();
  }

  Future<void> clearTrack() async {
    await stop();
    _currentTrack = null;
    _hasSource = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastTrackKey);
  }

  Future<void> clearAll() async {
    await clearTrack();
    _recentTracks = [];
    _playlist = [];
    _currentTrackIndex = -1;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentTracksKey);
  }

  Future<void> seek(Duration position) async {
    if (_currentTrack == null) return;
    await _audioHandler.seek(position);
  }

  String? _audioUrlFromTrack(Map<String, dynamic> track) {
    final url = track['audio_url'] as String?
        ?? track['file_url'] as String?
        ?? track['audio_path'] as String?
        ?? track['audio_file']?.toString()
        ?? track['audio'] as String?;

    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;

    final normalizedUrl = url.startsWith('/') ? url : '/$url';
    return '${ApiConfig.serverUrl}$normalizedUrl';
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _sleepCountdownTimer?.cancel();
    _stateSubscription?.cancel();
    _autoPlayStateSubscription?.cancel();
    _mediaItemSubscription?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }
}
